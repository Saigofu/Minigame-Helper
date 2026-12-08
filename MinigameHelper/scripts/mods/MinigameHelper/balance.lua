local MinigameSettings = require("scripts/settings/minigame/minigame_settings")
local ViewSettings = require("scripts/ui/views/scanner_display_view/scanner_display_view_balance_settings")

local SAMPLE_WINDOW = 0.1
local PREDICTION = 0.12
local POSITION_GAIN = 9
local SPEED_GAIN = 4.5
local ARROW_THRESHOLD = 0.2
local ARROW_RADIUS = 135

return function(minigames, color, arrow)
	local function speed(session, position, t)
		local samples = session.samples or {}

		session.samples = samples
		samples[#samples + 1] = { t = t, x = position.x, y = position.y }

		while #samples > 2 and t - samples[2].t >= SAMPLE_WINDOW do
			table.remove(samples, 1)
		end

		local oldest = samples[1]
		local elapsed = t - oldest.t

		if elapsed <= 0 then
			return 0, 0
		end

		return (position.x - oldest.x) / elapsed, (position.y - oldest.y) / elapsed
	end

	local function correction(position, velocity)
		local predicted = position + velocity * PREDICTION
		local push = -(predicted * POSITION_GAIN + velocity * SPEED_GAIN) / MinigameSettings.balance_move_ratio

		return math.clamp(push, -1, 1)
	end

	minigames.add({
		id = "balance",
		class = "MinigameBalance",
		view = "MinigameBalanceView",
		moves = true,
		drive = function(minigame, input, session, t)
			local position = minigame:position()
			local speed_x, speed_y = speed(session, position, t)

			minigames.move(input, correction(position.x, speed_x), -correction(position.y, speed_y))
		end,
		overlay = function(view, minigame, ui_renderer)
			local position = minigame:position()
			local center_x = ViewSettings.center_offset_x
			local center_y = ViewSettings.center_offset_y

			if math.abs(position.x) > ARROW_THRESHOLD then
				local side = position.x > 0 and -1 or 1

				arrow(view, "balance_x", center_x + side * ARROW_RADIUS, center_y, side, 0, color(), ui_renderer)
			end

			if math.abs(position.y) > ARROW_THRESHOLD then
				local side = position.y > 0 and -1 or 1

				arrow(view, "balance_y", center_x, center_y + side * ARROW_RADIUS, 0, side, color(), ui_renderer)
			end
		end,
	})
end
