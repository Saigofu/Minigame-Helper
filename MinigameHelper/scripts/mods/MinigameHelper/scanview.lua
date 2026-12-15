local HUD_ELEMENTS = {
	crosshair = { "HudElementCrosshair" },
	stamina = { "HudElementStamina", "HudElementDodgeCounter" },
	abilities = { "HudElementPlayerAbilityHandler" },
	buffs = { "HudElementPlayerBuffs" },
}

return function(core)
	local mod = core.mod
	local hidden = {}
	local wanted = {}
	local dimmed = setmetatable({}, { __mode = "k" })

	local function holding_scanner()
		return core.holding_scanner(core.player_unit())
	end

	local function wanted_elements()
		for name in pairs(wanted) do
			wanted[name] = nil
		end

		if holding_scanner() then
			for option, classes in pairs(HUD_ELEMENTS) do
				if core.option("scanview", option) then
					for i = 1, #classes do
						wanted[classes[i]] = true
					end
				end
			end
		end

		return wanted
	end

	local function restore_hud()
		local hud = Managers.ui and Managers.ui:get_hud()

		if hud then
			hud._current_group_name = nil
		end

		hidden = {}
	end

	local function dim_subtitles(element)
		local settings = Managers.save:account_data().interface_settings
		local factor = mod:get("scanview_subtitle_opacity") * 0.01

		element:_set_text_opacity(255 * (settings.subtitle_text_opacity or 100) * 0.01 * factor)

		if settings.subtitle_background_opacity > 0 then
			element:_set_letterbox_opacity(255 * settings.subtitle_background_opacity * 0.01 * factor)
		end
	end

	local function restore_subtitles(element)
		element:_setup_text_opacity()
		element:_setup_letterbox()
	end

	mod:hook_safe("UIHud", "update", function(self)
		local wanted = wanted_elements()
		local refresh = false

		for name in pairs(hidden) do
			if not wanted[name] then
				hidden[name], refresh = nil, true
			end
		end

		for name in pairs(wanted) do
			local element = self._elements[name]

			if element and self._currently_visible_elements[name] then
				element:set_visible(false, self._ui_renderer, self._elements_hud_retained_mode_lookup[name])
				self._currently_visible_elements[name] = false
			end

			hidden[name] = true
		end

		if refresh then
			self._current_group_name = nil
		end
	end)

	mod:hook_safe("ConstantElementSubtitles", "update", function(self)
		if core.option("scanview", "subtitles") and holding_scanner() then
			dim_subtitles(self)

			dimmed[self] = true
		elseif dimmed[self] then
			restore_subtitles(self)

			dimmed[self] = nil
		end
	end)

	core.add_cleanup(function()
		restore_hud()

		for element in pairs(dimmed) do
			restore_subtitles(element)

			dimmed[element] = nil
		end
	end)
end
