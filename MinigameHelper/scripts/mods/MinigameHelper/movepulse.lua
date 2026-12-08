local MOVE_FRAMES = 3

return function(minigames, pacing)
	function pacing.press_move(session, frame)
		session.move_until = frame + MOVE_FRAMES
	end

	function pacing.hold_move(input, session, key, frame)
		if session.move_key == key and session.move_until and frame < session.move_until then
			minigames.move(input, session.move_x, session.move_y)
		end
	end
end
