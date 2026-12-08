local PRESS_FRAMES = 3

return function(core)
	local pacing = {}

	function pacing.settled(session, key, t)
		if session.key ~= key then
			session.key, session.since = key, t
		end

		return t - session.since >= core.mod:get("auto_delay") / 1000
	end

	function pacing.waiting(session, key, t)
		return session.pending == key and t < session.pending_until
	end

	function pacing.expect(session, key, t, timeout)
		session.pending, session.pending_until = key, t + timeout
	end

	function pacing.press(session, frame)
		session.press_until = frame + PRESS_FRAMES
	end

	function pacing.hold_press(input, session, frame)
		if session.press_until and frame < session.press_until then
			input.set("action_one_hold", true)
		end
	end

	return pacing
end
