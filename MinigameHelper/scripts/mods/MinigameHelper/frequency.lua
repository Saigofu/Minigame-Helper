local MinigameSettings = require("scripts/settings/minigame/minigame_settings")

local MARGIN = MinigameSettings.frequency_success_margin
local STEER_DEADZONE = MARGIN * 0.3
local SUBMIT_WINDOW = MARGIN * 0.5
local ARROW_WINDOW = MARGIN * 0.7
local SLOWDOWN_X = 0.25
local SLOWDOWN_Y = 0.35
local MIN_PUSH = 0.15
local CONFIRM_TIMEOUT = 1.5
local ARROW_X = 420
local ARROW_UP_Y = -215
local ARROW_DOWN_Y = 205

return function(minigames, pacing, color, arrow)
	local function push(difference, slowdown)
		local distance = math.abs(difference)

		if distance <= STEER_DEADZONE then
			return 0
		end

		local strength = math.clamp(distance / slowdown, MIN_PUSH, 1)

		return difference > 0 and strength or -strength
	end

	local function offsets(minigame)
		local frequency = minigame:frequency()
		local target = minigame:target_frequency()

		if not frequency or not target or target.x == 0 then
			return nil
		end

		return target.x - frequency.x, target.y - frequency.y, target
	end

	minigames.add({
		id = "frequency",
		class = "MinigameFrequency",
		view = "MinigameFrequencyView",
		presses = true,
		moves = true,
		drive = function(minigame, input, session, t, frame)
			if minigame:state() ~= MinigameSettings.game_states.gameplay or minigame:is_completed() then
				return
			end

			local x, y, target = offsets(minigame)

			if not x then
				return
			end

			local key = minigame:current_stage() .. ":" .. target.x .. ":" .. target.y

			if not pacing.waiting(session, key, t) then
				if math.abs(x) > SUBMIT_WINDOW or math.abs(y) > SUBMIT_WINDOW then
					session.key = nil
					minigames.move(input, push(x, SLOWDOWN_X), push(y, SLOWDOWN_Y))
				elseif pacing.settled(session, key, t) then
					pacing.press(session, frame)
					pacing.expect(session, key, t, CONFIRM_TIMEOUT)
				end
			end

			pacing.hold_press(input, session, frame)
		end,
		overlay = function(view, minigame, ui_renderer)
			local x, y = offsets(minigame)

			if not x then
				return
			end

			if math.abs(x) > ARROW_WINDOW then
				local side = x > 0 and 1 or -1

				arrow(view, "frequency_x", side * ARROW_X, 0, side, 0, color(), ui_renderer)
			end

			if math.abs(y) > ARROW_WINDOW then
				local up = y > 0

				arrow(view, "frequency_y", 0, up and ARROW_UP_Y or ARROW_DOWN_Y, 0, up and -1 or 1, color(), ui_renderer)
			end
		end,
	})
end
