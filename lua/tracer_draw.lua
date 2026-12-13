-- Draws the melee hit tracers every frame (only while any exist).

if not GameSetup or GameSetup._infinite_melee_tracer_installed then
	return
end
GameSetup._infinite_melee_tracer_installed = true

local orig_update = GameSetup.update

function GameSetup:update(t, dt, ...)
	local ret = orig_update(self, t, dt, ...)

	local imr = InfiniteMeleeRange
	local tracers = imr and imr.tracers
	if tracers and #tracers > 0 then
		local now = TimerManager:game():time()

		for i = #tracers, 1, -1 do
			if tracers[i].expires <= now then
				table.remove(tracers, i)
			end
		end

		if #tracers > 0 then
			local line_brush = Draw:brush(Color.green:with_alpha(0.9))
			local dot_brush = Draw:brush(Color.red:with_alpha(0.9))
			for _, tr in ipairs(tracers) do
				line_brush:line(tr.from, tr.to)
				dot_brush:sphere(tr.to, 15)
			end
		end
	end

	return ret
end
