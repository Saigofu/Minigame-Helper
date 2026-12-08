local MinigameSettings = require("scripts/settings/minigame/minigame_settings")
local ViewSettings = require("scripts/ui/views/scanner_display_view/scanner_display_view_decode_symbols_settings")

local HIGHLIGHT = "content/ui/materials/backgrounds/scanner/scanner_decode_symbol_highlight"
local AIM_TOLERANCE = 0.25
local CONFIRM_TIMEOUT = 1.5
local START_TIME_SLACK = 1

return function(core, minigames, pacing, color)
	local mod = core.mod

	local function on_center(minigame, t)
		local margin = minigame:sweep_duration() / (MinigameSettings.decode_symbols_items_per_stage - 1)
		local center = (minigame:current_decode_target() - 1) * margin

		return math.abs(minigame:_calculate_cursor_time(t) - center) <= margin * AIM_TOLERANCE
	end

	minigames.add({
		id = "symbols",
		class = "MinigameDecodeSymbols",
		view = "MinigameDecodeSymbolsView",
		presses = true,
		drive = function(minigame, input, session, t, frame)
			local stage = minigame:current_stage()
			local start_time = minigame:start_time()

			if not stage or minigame:is_completed() or not minigame:current_decode_target() then
				return
			end

			if not start_time or start_time < session.opened - START_TIME_SLACK then
				return
			end

			if pacing.settled(session, stage, t) and not pacing.waiting(session, stage, t) and on_center(minigame, t) then
				pacing.press(session, frame)
				pacing.expect(session, stage, t, CONFIRM_TIMEOUT)
			end

			pacing.hold_press(input, session, frame)
		end,
		overlay = function(view, minigame, ui_renderer)
			local targets = minigame._decode_targets
			local size = ViewSettings.decode_symbol_widget_size
			local spacing = ViewSettings.decode_symbol_spacing
			local stage = minigame:current_stage()
			local last = math.min(#targets, stage + mod:get("symbols_rows"))

			for row = stage + 1, last do
				local widget = minigames.widget(view, "symbols_" .. row, HIGHLIGHT, size[1], size[2])
				local x = ViewSettings.decode_symbol_starting_offset_x + (size[1] + spacing) * (targets[row] - 1)
				local y = ViewSettings.decode_symbol_starting_offset_y + (size[2] + spacing) * (row - 1)

				minigames.draw(widget, x, y, color(), ui_renderer)
			end
		end,
	})
end
