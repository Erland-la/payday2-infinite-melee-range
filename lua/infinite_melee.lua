-- Infinite Melee Range + hit tracer
-- Wraps PlayerStandard:_calc_melee_hit_ray so the equipped melee weapon's
-- stats.range is temporarily huge only for the duration of the hit-ray calculation.
-- The returned ray is also recorded so tracer_draw.lua can draw a line to the hit point.

if not PlayerStandard then
	return
end

-- Shared state (also used by tracer_draw.lua)
InfiniteMeleeRange = InfiniteMeleeRange or {}
InfiniteMeleeRange.tracers = InfiniteMeleeRange.tracers or {}
InfiniteMeleeRange.settings = InfiniteMeleeRange.settings or {
	tracer_enabled = true,
	tracer_duration = 3, -- seconds
	max_tracers = 10
}

-- Guard against double-wrapping (hook loaded twice / mod reloaded)
if PlayerStandard._infinite_melee_range_installed then
	return
end

local orig_calc_melee_hit_ray = PlayerStandard._calc_melee_hit_ray

if type(orig_calc_melee_hit_ray) ~= "function" then
	log("[InfiniteMeleeRange] PlayerStandard:_calc_melee_hit_ray not found - mod inactive")
	return
end

PlayerStandard._infinite_melee_range_installed = true

-- Range in centimetres. 100000 cm = 1 km.
local INFINITE_RANGE = 100000

local function record_tracer(self, ray)
	local s = InfiniteMeleeRange.settings
	if not s.tracer_enabled or not ray then
		return
	end

	local hit_pos = ray.hit_position or ray.position
	if not hit_pos then
		return
	end

	local cam = self._unit and self._unit:camera()
	if not cam then
		return
	end

	-- start slightly below and to the right of the camera so the line is visible in first person
	local rot = cam:rotation()
	local from = cam:position() + rot:x() * 20 - rot:z() * 15

	local tracers = InfiniteMeleeRange.tracers
	table.insert(tracers, {
		from = from,
		to = hit_pos,
		expires = TimerManager:game():time() + s.tracer_duration
	})

	while #tracers > s.max_tracers do
		table.remove(tracers, 1)
	end
end

function PlayerStandard:_calc_melee_hit_ray(...)
	local melee_entry = managers.blackmarket and managers.blackmarket:equipped_melee_weapon()
	local melee_tweak = melee_entry and tweak_data.blackmarket.melee_weapons[melee_entry]
	local stats = melee_tweak and melee_tweak.stats

	if not stats then
		return orig_calc_melee_hit_ray(self, ...)
	end

	local original_range = stats.range
	stats.range = INFINITE_RANGE

	local ok, result = pcall(orig_calc_melee_hit_ray, self, ...)

	-- always restore, even if the original (or another mod's hook) errored
	stats.range = original_range

	if not ok then
		error(result, 0)
	end

	-- tracer must never break the hit logic
	pcall(record_tracer, self, result)

	return result
end

log("[InfiniteMeleeRange] loaded")
