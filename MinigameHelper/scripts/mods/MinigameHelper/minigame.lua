local UIWidget = require("scripts/managers/ui/ui_widget")

local WARMUP_TIME = 0.5
local STALE_FRAMES = 3

return function(core)
	local mod = core.mod
	local minigames = {}
	local features = {}
	local current, session, seen_frame

	mod:hook_safe("PlayerCharacterStateMinigame", "_update_input", function(self, t, fixed_frame)
		if self._player ~= core.local_player() then
			return
		end

		if self._minigame ~= current or not seen_frame or fixed_frame - seen_frame > STALE_FRAMES then
			current, session = self._minigame, {}
		end

		seen_frame = fixed_frame
	end)

	mod:hook_safe("PlayerCharacterStateMinigame", "on_exit", function(self)
		if self._player == core.local_player() then
			current, session = nil, nil
		end
	end)

	function minigames.move(input, x, y)
		input.set("move_right", math.max(x, 0))
		input.set("move_left", math.max(-x, 0))
		input.set("move_forward", math.max(y, 0))
		input.set("move_backward", math.max(-y, 0))
	end

	core.add_driver(function(input, t, frame)
		if not current or math.abs(frame - seen_frame) > STALE_FRAMES then
			return
		end

		local feature = features[current.__class_name]

		if not feature or not core.option(feature.id, "auto") then
			return
		end

		session.opened = session.opened or t

		if feature.moves then
			minigames.move(input, 0, 0)
		end

		if feature.presses then
			input.set("action_one_hold", false)
			input.set("interact_hold", false)
		end

		if t - session.opened >= WARMUP_TIME then
			feature.drive(current, input, session, t, frame)
		end
	end)

	function minigames.widget(view, key, material, width, height)
		local widgets = view._helper_widgets or {}

		view._helper_widgets = widgets

		local widget = widgets[key]

		if not widget then
			local definition = UIWidget.create_definition({
				{
					pass_type = "texture",
					style_id = "image",
					value = material,
					style = {
						hdr = true,
						color = { 255, 255, 255, 255 },
					},
				},
			}, "center_pivot", nil, { width, height })

			widget = UIWidget.init(key, definition)
			widgets[key] = widget
		end

		return widget
	end

	function minigames.draw(widget, x, y, color, ui_renderer)
		widget.offset[1] = x
		widget.offset[2] = y
		widget.offset[3] = 8
		widget.style.image.color = color
		UIWidget.draw(widget, ui_renderer)
	end

	function minigames.add(feature)
		features[feature.class] = feature
		core.add_auto_setting(feature.id .. "_auto")

		mod:hook_safe(feature.view, "draw_widgets", function(view, dt, t, input_service, ui_renderer)
			if not core.option(feature.id, "highlight") then
				return
			end

			local minigame = view._minigame_extension:minigame()

			if minigame:current_stage() and not minigame:is_completed() then
				feature.overlay(view, minigame, ui_renderer)
			end
		end)
	end

	return minigames
end
