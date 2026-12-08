local COLORS = {
	orange = { 255, 165, 0 },
	white = { 255, 255, 255 },
	cyan = { 0, 220, 255 },
	magenta = { 255, 60, 220 },
	yellow = { 255, 235, 40 },
}

return function(core)
	return function()
		local rgb = COLORS[core.mod:get("highlight_color")]

		return { core.mod:get("highlight_opacity"), rgb[1], rgb[2], rgb[3] }
	end
end
