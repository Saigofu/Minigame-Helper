local MinigameSettings = require("scripts/settings/minigame/minigame_settings")
local ViewSettings = require("scripts/ui/views/scanner_display_view/scanner_display_view_decode_search_settings")

local HIGHLIGHT = "content/ui/materials/backgrounds/scanner/scanner_decode_symbol_highlight"
local MOVE_TIMEOUT = 0.8
local CONFIRM_TIMEOUT = 1.5

return function(minigames, pacing, color)
	local function matches(minigame, target, x, y)
		local symbols = minigame:get_symbols_for_target(x, y)

		for i = 1, #target do
			if symbols[i] ~= target[i] then
				return false
			end
		end

		return true
	end

	local function find_match(minigame)
		local target = minigame:current_decode_target()
		local cursor = minigame:cursor_position()

		if not target or not cursor or #minigame:symbols() == 0 then
			return nil
		end

		local best_x, best_y
		local best_distance = math.huge

		for y = 1, MinigameSettings.decode_search_board_height - MinigameSettings.decode_search_cursor_height + 1 do
			for x = 1, MinigameSettings.decode_search_board_width - MinigameSettings.decode_search_cursor_width + 1 do
				local distance = math.max(math.abs(x - cursor.x), math.abs(y - cursor.y))

				if distance < best_distance and matches(minigame, target, x, y) then
					best_x, best_y, best_distance = x, y, distance
				end
			end
		end

		return best_x, best_y
	end

	local function sign(value)
		return value > 0 and 1 or value < 0 and -1 or 0
	end

	minigames.add({
		id = "search",
		class = "MinigameDecodeSearch",
		view = "MinigameDecodeSearchView",
		presses = true,
		moves = true,
		drive = function(minigame, input, session, t, frame)
			if minigame:state() ~= MinigameSettings.game_states.gameplay or minigame:is_completed() then
				return
			end

			local x, y = find_match(minigame)

			if not x then
				return
			end

			local cursor = minigame:cursor_position()
			local key = minigame:current_stage() .. ":" .. cursor.x .. ":" .. cursor.y

			if pacing.settled(session, key, t) and not pacing.waiting(session, key, t) then
				if cursor.x == x and cursor.y == y then
					pacing.press(session, frame)
					pacing.expect(session, key, t, CONFIRM_TIMEOUT)
				else
					session.move_x, session.move_y = sign(x - cursor.x), -sign(y - cursor.y)
					session.move_key = key
					pacing.press_move(session, frame)
					pacing.expect(session, key, t, MOVE_TIMEOUT)
				end
			end

			pacing.hold_press(input, session, frame)
			pacing.hold_move(input, session, key, frame)
		end,
		overlay = function(view, minigame, ui_renderer)
			if minigame:state() ~= MinigameSettings.game_states.gameplay then
				return
			end

			local x, y = find_match(minigame)

			if not x then
				return
			end

			local size = ViewSettings.symbol_widget_size
			local spacing = ViewSettings.symbol_spacing

			for row = 0, MinigameSettings.decode_search_cursor_height - 1 do
				for column = 0, MinigameSettings.decode_search_cursor_width - 1 do
					local key = "search_" .. row .. "_" .. column
					local widget = minigames.widget(view, key, HIGHLIGHT, size[1], size[2])
					local left = ViewSettings.symbol_starting_offset_x + (size[1] + spacing) * (x + column - 1)
					local top = ViewSettings.symbol_starting_offset_y + (size[2] + spacing) * (y + row - 1)

					minigames.draw(widget, left, top, color(), ui_renderer)
				end
			end
		end,
	})
end
