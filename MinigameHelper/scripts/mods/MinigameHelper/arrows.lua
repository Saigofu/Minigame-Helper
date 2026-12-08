local SQUARE = "content/ui/materials/backgrounds/default_square"
local SLICES = 6
local SLICE_DEPTH = 8
local SLICE_SPAN = 11

return function(minigames)
	return function(view, key, x, y, direction_x, direction_y, color, ui_renderer)
		local horizontal = direction_x ~= 0
		local direction = horizontal and direction_x or direction_y

		for i = 1, SLICES do
			local span = (SLICES - i + 1) * SLICE_SPAN
			local width = horizontal and SLICE_DEPTH or span
			local height = horizontal and span or SLICE_DEPTH
			local step = (i - (SLICES + 1) / 2) * SLICE_DEPTH * direction
			local widget = minigames.widget(view, key .. i, SQUARE, width, height)
			local left = x - width / 2 + (horizontal and step or 0)
			local top = y - height / 2 + (horizontal and 0 or step)

			minigames.draw(widget, left, top, color, ui_renderer)
		end
	end
end
