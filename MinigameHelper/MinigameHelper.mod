return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`MinigameHelper` requires the Darktide Mod Framework.")

		new_mod("MinigameHelper", {
			mod_script = "MinigameHelper/scripts/mods/MinigameHelper/MinigameHelper",
			mod_data = "MinigameHelper/scripts/mods/MinigameHelper/MinigameHelper_data",
			mod_localization = "MinigameHelper/scripts/mods/MinigameHelper/MinigameHelper_localization",
		})
	end,
	require = { "dmf" },
	version = "1.1.1",
	packages = {},
}
