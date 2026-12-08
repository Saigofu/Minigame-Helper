local MinigameSettings = require("scripts/settings/minigame/minigame_settings")
local ViewSettings = require("scripts/ui/views/scanner_display_view/scanner_display_view_drill_settings")

local RING = "content/ui/materials/backgrounds/scanner/scanner_drill_circle_empty"
local RING_SCALE = 1.45
local DIRECTIONS = 72
local MAX_AIM_ERROR = math.pi / 3
local MOVE_TIMEOUT = 0.8
local CONFIRM_TIMEOUT = 1.5
local SEARCH_MARGIN = 0.05

return function(minigames, pacing, color)
	local function selected_by(targets, x, y, selected, aim)
		local best, best_points = nil, math.huge

		for i = 1, #targets do
			if i ~= selected then
				local dx, dy = targets[i].x - x, targets[i].y - y
				local angle = math.abs(math.atan2(dy, dx) - aim)

				if angle > math.pi then
					angle = 2 * math.pi - angle
				end

				local points = math.sqrt(dx * dx + dy * dy) + angle * MinigameSettings.drill_move_distance_power

				if points < best_points and angle < MAX_AIM_ERROR then
					best, best_points = i, points
				end
			end
		end

		return best
	end

	local function reachable(targets, x, y, selected)
		local results = {}
		local step = 2 * math.pi / DIRECTIONS

		for i = 1, DIRECTIONS do
			results[i] = selected_by(targets, x, y, selected, -math.pi + (i - 0.5) * step) or false
		end

		local aims, widths = {}, {}

		for first = 1, DIRECTIONS do
			local target = results[first]

			if target and results[(first - 2) % DIRECTIONS + 1] ~= target then
				local width = 1

				while width < DIRECTIONS and results[(first + width - 1) % DIRECTIONS + 1] == target do
					width = width + 1
				end

				if width > (widths[target] or 0) then
					local aim = -math.pi + (first - 1 + width / 2) * step

					widths[target] = width
					aims[target] = aim > math.pi and aim - 2 * math.pi or aim
				end
			end
		end

		return aims
	end

	local function first_aim(targets, x, y, selected, goal)
		local queue = { { x = x, y = y, selected = selected } }
		local visited = {}
		local head = 1

		while queue[head] do
			local node = queue[head]
			local aims = reachable(targets, node.x, node.y, node.selected)

			head = head + 1

			for i = 1, #targets do
				if aims[i] and not visited[i] then
					visited[i] = true

					local aim = node.aim or aims[i]

					if i == goal then
						return aim
					end

					queue[#queue + 1] = { x = targets[i].x, y = targets[i].y, selected = i, aim = aim }
				end
			end
		end
	end

	minigames.add({
		id = "drill",
		class = "MinigameDrill",
		view = "MinigameDrillView",
		presses = true,
		moves = true,
		drive = function(minigame, input, session, t, frame)
			if minigame:state() ~= MinigameSettings.game_states.gameplay or minigame:is_completed() then
				return
			end

			local stage = minigame:current_stage()
			local cursor = minigame:cursor_position()
			local targets = stage and minigame:targets()[stage]
			local goal = stage and minigame:correct_targets()[stage]

			if not cursor or not targets or not goal then
				return
			end

			local selected = minigame:selected_index()
			local key = stage .. ":" .. (selected or 0)

			if pacing.settled(session, key, t) and not pacing.waiting(session, key, t) then
				if selected == goal then
					if minigame:is_searching() and minigame:search_percentage(t - SEARCH_MARGIN) >= 1 then
						pacing.press(session, frame)
						pacing.expect(session, key, t, CONFIRM_TIMEOUT)
					end
				else
					local aim = first_aim(targets, cursor.x, cursor.y, selected, goal)

					if aim then
						session.move_x, session.move_y = math.cos(aim), -math.sin(aim)
						session.move_key = key
						pacing.press_move(session, frame)
						pacing.expect(session, key, t, MOVE_TIMEOUT)
					end
				end
			end

			pacing.hold_press(input, session, frame)
			pacing.hold_move(input, session, key, frame)
		end,
		overlay = function(view, minigame, ui_renderer)
			if minigame:state() ~= MinigameSettings.game_states.gameplay then
				return
			end

			local stage = minigame:current_stage()
			local goal = minigame:correct_targets()[stage]
			local target = goal and minigame:targets()[stage][goal]

			if not target then
				return
			end

			local width = ViewSettings.target_widget_size[1] * RING_SCALE
			local height = ViewSettings.target_widget_size[2] * RING_SCALE
			local widget = minigames.widget(view, "drill_ring", RING, width, height)
			local x = ViewSettings.board_starting_offset_x + target.x * ViewSettings.board_width - width / 2
			local y = ViewSettings.board_starting_offset_y + target.y * ViewSettings.board_height - height / 2

			minigames.draw(widget, x, y, color(), ui_renderer)
		end,
	})
end
