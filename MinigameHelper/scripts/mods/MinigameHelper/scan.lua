local REFRESH_INTERVAL = 0.5
local START_TIMEOUT = 0.5
local RETRY_COOLDOWN = 0.6

return function(core)
	local mod = core.mod
	local marked = {}
	local next_refresh = 0
	local session = {}

	local function component(unit, name)
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")

		return unit_data and unit_data:read_component(name)
	end

	local function player_unit()
		local player = core.local_player()
		local unit = player and player.player_unit

		return unit and Unit.alive(unit) and unit
	end

	local function holding_scanner(unit)
		local inventory = unit and component(unit, "inventory")

		return inventory and inventory.wielded_slot == "slot_device"
	end

	local function scannable(unit)
		return unit and Unit.alive(unit) and ScriptUnit.has_extension(unit, "mission_objective_zone_scannable_system")
	end

	local function release(unit)
		marked[unit] = nil

		local extension = scannable(unit)

		if extension then
			extension:set_scanning_outline(false)
			extension:set_scanning_highlight(false)
		end
	end

	local function release_all()
		for unit in pairs(marked) do
			release(unit)
		end
	end

	local function zone_units()
		local extensions = Managers.state and Managers.state.extension

		if not extensions or not extensions:has_system("mission_objective_zone_system") then
			return nil
		end

		local system = extensions:system("mission_objective_zone_system")

		return system:any_active_scanning_zone() and system:scannable_units()
	end

	local function refresh()
		local units = core.option("scan", "highlight") and zone_units()

		if units and mod:get("scan_when") == "equipped" and not holding_scanner(player_unit()) then
			units = nil
		end

		if not units then
			release_all()

			return
		end

		for unit in pairs(marked) do
			if not units[unit] then
				release(unit)
			end
		end

		for unit in pairs(units) do
			local extension = scannable(unit)

			if extension and extension:is_active() then
				marked[unit] = true
				extension:set_scanning_outline(true)

				if mod:get("scan_through_walls") then
					extension:set_scanning_highlight(true)
				end
			end
		end
	end

	mod:hook("MissionObjectiveZoneScannableExtension", "set_scanning_outline", function(func, self, active)
		return func(self, active or marked[self._unit] and self:is_active())
	end)

	mod:hook("MissionObjectiveZoneScannableExtension", "set_scanning_highlight", function(func, self, active)
		return func(self, active or marked[self._unit] and self:is_active() and mod:get("scan_through_walls"))
	end)

	mod:hook_safe("MissionObjectiveZoneScannableExtension", "set_active", function(self, active)
		if not active and marked[self._unit] then
			release(self._unit)
		end
	end)

	function mod.update(dt)
		next_refresh = next_refresh - dt

		if next_refresh <= 0 and mod:is_enabled() then
			next_refresh = REFRESH_INTERVAL
			refresh()
		end
	end

	function mod.on_setting_changed()
		release_all()
		next_refresh = 0
	end

	function mod.on_game_state_changed()
		marked = {}
		session = {}
	end

	mod.on_disabled = release_all
	mod.on_unload = release_all

	core.add_auto_setting("scan_auto")

	core.add_driver(function(input, t)
		if not core.option("scan", "auto") then
			session = {}

			return
		end

		local unit = player_unit()

		if not holding_scanner(unit) then
			session = {}

			return
		end

		local action = component(unit, "weapon_action").current_action_name

		if session.holding then
			session.confirming = session.confirming or action == "action_scan_confirm"

			local starting = not session.confirming and t < session.start_deadline

			if action == "action_scan_confirm" or starting then
				input.set("action_one_hold", true)
			else
				session = { retry_at = t + RETRY_COOLDOWN }
				input.set("action_one_hold", false)
			end

			return
		end

		local scanning = component(unit, "scanning")
		local target = action == "action_scan" and scanning.line_of_sight and scanning.scannable_unit
		local extension = target and scannable(target)

		if not extension or not extension:is_active() or session.retry_at and t < session.retry_at then
			session.target = nil

			return
		end

		if session.target ~= target then
			session.target, session.since = target, t
		elseif t - session.since >= mod:get("auto_delay") / 1000 then
			session.holding, session.confirming, session.start_deadline = true, false, t + START_TIMEOUT
			input.set("action_one_pressed", true)
			input.set("action_one_hold", true)
		end
	end)
end
