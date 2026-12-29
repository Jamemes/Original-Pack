-- Legacy Update 2 contract experience (source 2090684dc27796d60f023a2ddd7d9ef0c1bb120b).
-- This replaces the previous partial day-bonus bridge. Calculations never award XP themselves:
-- the modern MissionEndState calls get_xp_dissected once and then the normal give_experience path.
-- No mission objectives, job-specific modern/static XP, flat Pro bonus, heat, stealth, Infamy,
-- Gage packages, limited-event multipliers or custody penalties contribute to the old contract award.

-- TweakData digests money/experience scalars after init and difficulty changes.
-- Decode individual values at the read boundary; do not mutate native tables.
local function numeric(value)
 if type(value) == "string" then return Application:digest_value(value, false) end
 return value
end

local function xp_tweak()
	return tweak_data.experience_manager
end

local function integer(value, default)
	return math.floor(tonumber(value) or default)
end

local function limited_index(value, count)
	return math.clamp(integer(value, 1), 1, count)
end

function ExperienceManager:get_stage_xp_by_stars(stars)
	local values = xp_tweak().stage_completion
	return numeric(values[limited_index(stars, #values)])
end

function ExperienceManager:get_job_xp_by_stars(stars)
	local values = xp_tweak().job_completion
	return numeric(values[limited_index(stars, #values)])
end

function ExperienceManager:get_contract_difficulty_multiplier(stars)
	stars = math.max(0, integer(stars, 0))
	if stars == 0 then
		return 0
	end
	local values = xp_tweak().difficulty_multiplier
	return numeric(values[limited_index(stars, #values)]) or 0
end

local function day_multiplier(professional, day)
	local xp = xp_tweak()
	local values = professional and xp.pro_day_multiplier or xp.day_multiplier
	return numeric(values[limited_index(day, #values)]) or 1
end

local function player_level(self, supplied_level)
	if type(supplied_level) == "number" then
		return math.max(0, supplied_level)
	end
	return self.current_level and math.max(0, tonumber(self:current_level()) or 0) or 0
end

-- Update 2's XP formula used ceil(level / 10), not the modern level_to_stars()
-- which also drives CrimeNet unlocking. Keep these separate so contract availability
-- is unaffected by the old XP penalty's exact level boundary.
local function player_stars(level)
	return math.max(math.ceil(level / 10), 1)
end

local function skill_multiplier()
	local pm = managers and managers.player
	if not pm then
		return 1
	end
	local upgrade = pm.upgrade_value and pm:upgrade_value("player", "xp_multiplier", 1) or 1
	local passive = pm.upgrade_value and pm:upgrade_value("player", "passive_xp_multiplier", 1) or 1
	local team = pm.team_upgrade_value and pm:team_upgrade_value("xp", "multiplier", 1) or 1
	return (tonumber(upgrade) or 1) * (tonumber(passive) or 1) * (tonumber(team) or 1)
end

-- The original MissionEndState ran a second correction over stage, final-job
-- and risk XP after the ExperienceManager calculation. Preserve its actual
-- awarded value, and share the same corrected stage/job values with contract previews.
local function adjusted_stage_and_job(self, job_stars, difficulty_stars, level_stars, stage_xp, job_xp)
	local xp = xp_tweak()
	local risk = self:get_contract_difficulty_multiplier(difficulty_stars)
	local total_stars = job_stars + difficulty_stars
	if level_stars <= total_stars + numeric(xp.level_limit.low_cap_level) then
		local multipliers = xp.level_limit.pc_difference_multipliers
		local gap = limited_index(total_stars - level_stars, #multipliers)
		local limit = numeric(multipliers[gap])
		local available_risk = math.max(difficulty_stars - gap, 0)
		local available_mul = self:get_contract_difficulty_multiplier(available_risk)
		local white_stars = level_stars - available_risk

		local low_stage = self:get_stage_xp_by_stars(white_stars) * (1 + available_mul)
		local full_stage = stage_xp * (1 + risk)
		if full_stage > 0 then
			local new_stage = low_stage + (full_stage - low_stage) * limit
			stage_xp = stage_xp * (new_stage / full_stage)
		end
		if job_xp > 0 then
			local low_job = self:get_job_xp_by_stars(white_stars) * (1 + available_mul)
			local full_job = job_xp * (1 + risk)
			local new_job = low_job + (full_job - low_job) * limit
			job_xp = job_xp * (new_job / full_job)
		end
	end
	return stage_xp, job_xp, (stage_xp + job_xp) * risk
end

function ExperienceManager:get_xp_by_params(params)
	params = params or {}
	local xp = xp_tweak()
	local js = math.max(1, integer(params.job_stars, 1))
	local risk_stars = math.max(0, integer(params.difficulty_stars or params.risk_stars, 0))
	local all_stars = js + risk_stars
	local level = player_level(self, params.player_level)
	local plr_stars = params.player_stars and math.max(1, integer(params.player_stars, 1)) or player_stars(level)
	local success = not not params.success
	local active = params.has_active_job
	if active == nil then
		active = params.job_id and true or false
	end
	local final = success and active and params.on_last_stage and true or false
	local stage_full = self:get_stage_xp_by_stars(js)
	local job_full = final and self:get_job_xp_by_stars(js) or 0
	local risk_full = math.round((stage_full + job_full) * self:get_contract_difficulty_multiplier(risk_stars))
	local full = stage_full + job_full + risk_full

	-- First correction in the old ExperienceManager: cap base/risk to the player,
	-- then recover a diminishing fraction of the difference at higher star gaps.
	local total_stars = math.min(all_stars, plr_stars)
	local available_risk = math.max(0, total_stars - js)
	local available_stars = math.min(js, total_stars)
	local contract = self:get_stage_xp_by_stars(available_stars)
	if final then
		contract = contract + self:get_job_xp_by_stars(available_stars)
	end
	local base_before_risk = contract
	contract = contract + math.round(contract * self:get_contract_difficulty_multiplier(available_risk))
	if all_stars > plr_stars then
		local limit = xp.level_limit
		if level <= numeric(limit.low_cap_level) then
			contract = math.round(math.min(contract + contract * numeric(limit.low_cap_multiplier), full))
		else
			local gap = all_stars - plr_stars
			local fraction = numeric(limit.pc_difference_multipliers[gap]) or 0
			contract = math.round(math.min(contract + (full - contract) * fraction, full))
		end
	end
	local before_failure = contract

	local failed = 0
	if not success then
		contract = math.round(contract * numeric(xp.stage_failed_multiplier))
		failed = contract - before_failure
	end
	local crew = 0
	if success then
		local humans = math.clamp(integer(params.num_winners, 1), 1, #xp.alive_humans_multiplier)
		crew = math.round(contract * (numeric(xp.alive_humans_multiplier[humans]) or 1) - contract)
	end
	local skills = math.round(contract * skill_multiplier() - contract)
	local days = math.round(contract * day_multiplier(params.professional, params.current_stage) - contract)

	-- Original MissionEndState used the same legacy star formula and final
	-- stage distinction. It corrected the core award after calculating the
	-- crew, skill, failure and day bonuses above. Fold that final correction
	-- into the explicit level penalty only once for the modern HUD.
	local adjusted_core = before_failure
	if active then
		local stage, job, risk = adjusted_stage_and_job(self, js, risk_stars, plr_stars, stage_full, job_full)
		adjusted_core = math.round(stage) + math.round(job) + math.round(risk)
	end
	local level_penalty = adjusted_core - full
	local total = math.round(math.max(0, adjusted_core + failed + crew + skills + days))
	local parts = {
		stage_xp = stage_full,
		job_xp = job_full,
		bonus_risk = risk_full,
		bonus_low_level = level_penalty,
		bonus_failed = failed,
		bonus_num_players = crew,
		bonus_skill = skills,
		bonus_days = days,
		-- Modern HUD expects these keys even though the old formula never used them.
		bonus_pro_job = 0,
		bonus_infamy = 0,
		bonus_extra = 0,
		in_custody = 0,
		heat_xp = 0,
		bonus_ghost = 0,
		bonus_gage_assignment = 0,
		bonus_mission_xp = 0,
		bonus_mutators = 0,
		base = base_before_risk,
		total = total,
		last_stage = final
	}
	parts.rounding_error = total - (stage_full + job_full + risk_full + level_penalty + failed + crew + skills + days)
	return total, parts
end

function ExperienceManager:get_xp_dissected(success, num_winners, personal_win)
	local job = managers and managers.job
	local active = job and job:has_active_job()
	local id = active and job:current_job_id()
	local data = id and tweak_data.narrative:job_data(id)
	local js = data and math.max(1, math.ceil((tonumber(data.jc) or 10) / 10)) or 1
	return self:get_xp_by_params({
		job_id = id,
		has_active_job = active and true or false,
		job_stars = js,
		difficulty_stars = active and job:current_difficulty_stars() or 0,
		current_stage = active and job:current_stage() or 1,
		professional = active and job:is_current_job_professional() or false,
		on_last_stage = active and job:on_last_stage() or false,
		success = success,
		num_winners = num_winners
	})
end

-- The current engine's ElementExperience directly calls mission_xp_award.
-- Keep the mission element alive (it still executes its linked outputs), but
-- discard only the modern objective XP pool, including any stale counters.
function ExperienceManager:mission_xp_clear()
	if self._global then
		self._global.mission_xp_current = nil
		self._global.mission_xp_total = nil
	end
end

function ExperienceManager:mission_xp_award(amount)
	self:mission_xp_clear()
end

function ExperienceManager:mission_xp_process(stage_success, stage_final)
	self:mission_xp_clear()
end

function ExperienceManager:mission_xp()
	return 0
end

-- Original pre-contract display estimated the corrected base and risk over
-- all days (final job payout only on the last day). It did not include future
-- crew/skill bonuses and used the player's current level for the full estimate.
local function preview(self, job_id, narrative, job_stars, difficulty_stars, stage_count, extra)
	local js = math.max(1, integer(job_stars, 1))
	local risk_stars = math.max(0, integer(difficulty_stars, 0))
	local days = integer(stage_count, 0)
	if days < 1 then
		local td = tweak_data.narrative
		local chain = td.u2_display_job_chain and td:u2_display_job_chain(job_id) or td:job_chain(job_id)
		days = math.max(1, #(chain or {}))
	end
	local level = player_level(self, extra and extra.debug_player_level)
	local stars = player_stars(level)
	local stage_xp = self:get_stage_xp_by_stars(js)
	local job_xp = self:get_job_xp_by_stars(js)
	stage_xp, job_xp = adjusted_stage_and_job(self, js, risk_stars, stars, stage_xp, job_xp)
	local sum_day_mul = 0
	for i = 1, days do
		sum_day_mul = sum_day_mul + day_multiplier(narrative and narrative.professional, i)
	end
	local base = stage_xp * sum_day_mul + job_xp * day_multiplier(narrative and narrative.professional, days)
	return math.round(base), math.round(base * self:get_contract_difficulty_multiplier(risk_stars))
end

function ExperienceManager:get_contract_xp_by_stars(job_id, job_stars, risk_stars, professional, job_days, extra_params)
	local job = tweak_data.narrative:job_data(job_id)
	if professional == nil then
		professional = job and job.professional
	end
	local base, risk = preview(self, job_id, {professional = professional}, job_stars, risk_stars, job_days, extra_params)
	return base + risk, {base, risk, 0, 0, 0, 0}
end

-- Kept for the existing legacy CrimeNet/contract-box callers.
function ExperienceManager:u2_contract_preview_xp(job_id, narrative, job_stars, difficulty_stars, stage_count)
	return preview(self, job_id, narrative, job_stars, difficulty_stars, stage_count)
end
