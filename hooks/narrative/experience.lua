-- Original Update 2 applies the day bonus additively to contract XP
-- after level/difficulty/failure adjustments, not as a flat 20% Pro bonus.
-- The modern XP manager computes bonus_days but does not add it to total.
-- Adapt the old bonus to the current mission XP and difficulty economy.
local u2_get_xp = ExperienceManager.get_xp_by_params
local u2_preview = ExperienceManager.get_contract_xp_by_stars
local preview_accumulator

function ExperienceManager:get_xp_by_params(params)
	local total, parts = u2_get_xp(self, params)
	if type(parts) ~= "table" or type(total) ~= "number" then
		return total, parts
	end

	local xp = tweak_data.experience_manager
	local days = params.professional and xp.pro_day_multiplier or xp.day_multiplier
	local day = math.max(1, math.floor(params.current_stage or 1))
	local multiplier = days and (days[day] or days[#days]) or 1
	local base = (parts.base or 0) + (parts.bonus_failed or 0) + (parts.in_custody or 0)
	local contract = base + (parts.bonus_risk or 0)
	local old_displayed = parts.bonus_days or 0
	local bonus = math.round(contract * (multiplier - 1))
	parts.bonus_days = bonus
	total = total + bonus
	parts.total = total
	if Application:production_build() then
		parts.rounding_error = (parts.rounding_error or 0) + old_displayed
	end

	-- The native broker totals its own base/risk subtotals, ignoring bonus_days.
	-- Split the restored bonus consistently into the preview's two XP columns.
	if preview_accumulator then
		local risk_bonus = contract ~= 0 and math.round(bonus * (parts.bonus_risk or 0) / contract) or 0
		preview_accumulator.base = preview_accumulator.base + bonus - risk_bonus
		preview_accumulator.risk = preview_accumulator.risk + risk_bonus
	end

	return total, parts
end

function ExperienceManager:get_contract_xp_by_stars(...)
	local previous = preview_accumulator
	local current = {base = 0, risk = 0}
	preview_accumulator = current
	local ok, total, parts = pcall(u2_preview, self, ...)
	preview_accumulator = previous
	if not ok then
		error(total, 0)
	end
	if type(parts) == "table" and type(total) == "number" then
		parts[1] = (parts[1] or 0) + current.base
		parts[2] = (parts[2] or 0) + current.risk
		total = total + current.base + current.risk
	end
	return total, parts
end

-- Present actual modern mission XP in the legacy two-column contract UI.
function ExperienceManager:u2_contract_preview_xp(job_id, narrative, job_stars, difficulty_stars, stage_count)
	local visuals = narrative.contract_visuals or {}
	local xp_min = visuals.min_mission_xp
	if type(xp_min) == "table" then
		xp_min = xp_min[difficulty_stars + 1] or xp_min[1]
	end
	local _, parts = self:get_contract_xp_by_stars(job_id, job_stars, difficulty_stars, narrative.professional, stage_count, {
		mission_xp = tonumber(xp_min) or 0,
		ignore_heat = true
	})
	parts = parts or {}
	return (parts[1] or 0) + (parts[3] or 0) + (parts[5] or 0),
		(parts[2] or 0) + (parts[4] or 0) + (parts[6] or 0)
end

