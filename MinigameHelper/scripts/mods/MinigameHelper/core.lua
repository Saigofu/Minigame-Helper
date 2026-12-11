return function(mod, hub_name)
	local core = { mod = mod }
	local drivers = {}
	local auto_settings = {}
	local cleanups = {}

	function core.local_player()
		return Managers.player and Managers.player:local_player_safe(1)
	end

	function core.player_unit()
		local player = core.local_player()
		local unit = player and player.player_unit

		return unit and Unit.alive(unit) and unit
	end

	function core.component(unit, name)
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")

		return unit_data and unit_data:read_component(name)
	end

	function core.holding_scanner(unit)
		local inventory = unit and core.component(unit, "inventory")

		return inventory and inventory.wielded_slot == "slot_device"
	end

	function core.active(id)
		if not mod:is_enabled() then
			return false
		end

		if not hub_name then
			return mod:get(id .. "_enabled")
		end

		local hub = get_mod(hub_name)

		return not (hub and hub:is_enabled() and hub:get(id .. "_enabled"))
	end

	function core.option(id, name)
		return core.active(id) and mod:get(id .. "_" .. name)
	end

	function core.add_cleanup(cleanup)
		cleanups[#cleanups + 1] = cleanup
	end

	function core.add_driver(driver)
		drivers[#drivers + 1] = driver
	end

	function core.add_auto_setting(setting_id)
		auto_settings[#auto_settings + 1] = setting_id
	end

	function mod.toggle_auto()
		local any_on = false

		for i = 1, #auto_settings do
			any_on = any_on or mod:get(auto_settings[i])
		end

		for i = 1, #auto_settings do
			mod:set(auto_settings[i], not any_on, true)
		end

		mod:echo(mod:localize(any_on and "message_auto_off" or "message_auto_on"))
	end

	local function run_cleanups()
		for i = 1, #cleanups do
			cleanups[i]()
		end
	end

	mod.on_disabled = run_cleanups
	mod.on_unload = run_cleanups

	local handler, buffer_index
	local input = {}

	function input.set(action, value)
		local network_type = handler._pack_unpack_action_to_network_type_index[action]

		if network_type then
			value = Network.pack_unpack(network_type, value)
		end

		handler._input_cache[handler._action_lookup[action]][buffer_index] = value
	end

	mod:hook_safe("HumanInputHandler", "_parse_input", function(self, input_cache, input_service, index)
		if self._player ~= core.local_player() or not self._frame or Managers.ui:using_input() then
			return
		end

		handler, buffer_index = self, index

		local t = self._frame * Managers.state.game_session.fixed_time_step

		for i = 1, #drivers do
			drivers[i](input, t, self._frame)
		end
	end)

	return core
end
