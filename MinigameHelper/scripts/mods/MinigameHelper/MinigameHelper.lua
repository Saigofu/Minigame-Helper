local mod = get_mod("MinigameHelper")
local path = "MinigameHelper/scripts/mods/MinigameHelper/"

local function import(file)
	return mod:io_dofile(path .. file)
end

local core = import("core")(mod)
local minigames = import("minigame")(core)
local pacing = import("pacing")(core)

import("movepulse")(minigames, pacing)

local color = import("color")(core)
local arrow = import("arrows")(minigames)

import("scan")(core)
import("symbols")(core, minigames, pacing, color)
import("search")(minigames, pacing, color)
import("drill")(minigames, pacing, color)
import("frequency")(minigames, pacing, color, arrow)
import("balance")(minigames, color, arrow)
import("scanview")(core)
