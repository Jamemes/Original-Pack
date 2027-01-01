-- Update 2 narrative progression (original Lua snapshot 2090684dc27796d60f023a2ddd7d9ef0c1bb120b).
-- The original star buckets gate job classes (JC) and difficulty rather than exact job IDs.
-- Preserve the modern catalog and every job/network index, assets, DLC data, payout tables and mission chain.
-- Original entries get their exact JC and region. The subsequent release-era/complexity tiers are an
-- explicit recreation choice for later jobs, not historical Update 2 metadata. They extend the gradual
-- unlock mechanic through level 90 while preserving the exact historical curve for original entries.
local old_jobs = {
	firestarter = {50, false},
	firestarter_prof = {70, "professional"},
	alex = {50, false},
	alex_prof = {70, "professional"},
	welcome_to_the_jungle = {50, false},
	welcome_to_the_jungle_prof = {70, "professional"},
	framing_frame = {40, false},
	framing_frame_prof = {60, "professional"},
	watchdogs = {40, "dock"},
	watchdogs_prof = {60, "professional"},
	nightclub = {30, "street"},
	nightclub_prof = {40, "professional"},
	ukrainian_job = {30, "street"},
	ukrainian_job_prof = {30, "professional"},
	jewelry_store = {10, "street"},
	jewelry_store_prof = {20, "professional"},
	four_stores = {10, "street"},
	four_stores_prof = {20, "professional"},
	mallcrasher = {20, "street"},
	mallcrasher_prof = {30, "professional"},
	branchbank = {40, "street"},
	branchbank_prof = {40, "professional"},
	branchbank_deposit = {30, "street"},
	branchbank_deposit_prof = {40, "professional"},
	branchbank_cash = {30, "street"},
	branchbank_cash_prof = {40, "professional"},
	branchbank_gold = {30, "street"},
	branchbank_gold_prof = {30, "professional"},
	election_day = {50, false},
	election_day_prof = {60, "professional"},
	safehouse = {5, false},
	escape_chain_test = {20, false},
	escape_chain_test_prof = {50, false},
}

-- Modern day/night/random wrapper aliases for historical contracts.
local aliases = {
	watchdogs_wrapper = "watchdogs",
	watchdogs_night = "watchdogs",
	watchdogs_wrapper_prof = "watchdogs_prof",
	watchdogs_night_prof = "watchdogs_prof",
	welcome_to_the_jungle_wrapper = "welcome_to_the_jungle",
	welcome_to_the_jungle_night = "welcome_to_the_jungle",
	welcome_to_the_jungle_wrapper_prof = "welcome_to_the_jungle_prof",
	welcome_to_the_jungle_night_prof = "welcome_to_the_jungle_prof",
}

local later_tiers = {
	[0] = {
		family = 20,
		gallery = 20,
		cane = 10,
		haunted = 10,
		brb = 10,
	},
	[10] = {
		arm_fac = 30,
		arm_par = 30,
		arm_hcm = 30,
		arm_und = 30,
		arm_cro = 30,
		kosugi = 30,
		roberts = 40,
		cage = 30,
		jolly = 30,
		dinner = 30,
		dah = 30,
	},
	[20] = {
		pines = 40,
		shoutout_raid = 30,
		hox_3 = 40,
		nail = 40,
		help = 40,
		moon = 40,
		flat = 40,
		pal = 40,
	},
	[30] = {
		big = 60,
		mia = 60,
		hox = 60,
		hox_xmas = 60,
		hox_wrapper = 60,
		mus = 50,
		red2 = 60,
		arena = 60,
		run = 50,
		glace = 50,
		rat = 60,
	},
	[40] = {
		arm_for = 70,
		kenaz = 70,
		crojob1 = 60,
		crojob_wrapper = 60,
		crojob2 = 60,
		crojob2_night = 60,
		pbr = 60,
		pbr2 = 60,
		rvd = 60,
		born = 60,
		mad = 50,
		dark = 50,
	},
	[50] = {
		peta = 50,
		man = 60,
		friend = 60,
		spa = 50,
		fish = 60,
		wwh = 50,
		hvh = 50,
		mex_cooking = 50,
		nmh = 60,
	},
	[60] = {
		tag = 60,
		tag_xmas = 60,
		tag_wrapper = 60,
		des = 60,
		sah = 60,
		mex = 60,
		bex = 60,
		pex = 70,
	},
	[70] = {
		vit = 70,
		bph = 70,
		fex = 60,
		fex_xmas = 60,
		fex_wrapper = 60,
		chas = 60,
		sand = 60,
		chca = 70,
		pent = 70,
	},
	[80] = {
		ranc = 70,
		trai = 70,
		corp = 80,
	},
	[90] = {
		deep = 80,
		auc = 80,
	},
}

-- Native special modes keep their own entry requirements; they are not ordinary CrimeNet contracts.
local special_contacts = {
	hoxton = true,
	skirmish = true,
	escape = true,
	wip = true,
	tests = true
}

local function apply_legacy_row(job, row)
	job.jc = row[1]
	job.region = row[2] or nil
	job._u2_unlock_level = 0
end

local function normalized_level(value)
	return math.max(0, math.floor(tonumber(value) or 0))
end

local function max_jc(stars)
	local max_jcs = {50, 70, 80, 90, 100, 100, 100, 100, 100, 100}
	return max_jcs[math.max(1, math.min(10, math.floor(stars)))]
end

local function legacy_stars()
	local result = {}
	for stars = 1, 10 do
		local values = {}
		for jc = max_jc(stars), 10, -10 do
			values[#values + 1] = jc
		end
		result[stars] = {jcs = values}
	end
	return result
end

Hooks:PostHook(NarrativeTweakData, "init", "OriginalPackUpdate2NarrativeProgression", function(self)
	self.STARS = legacy_stars()
	-- There was no Infamy bypass in Update 2. Both paths use the same level-gated classes.
	self.INFAMY_STARS = legacy_stars()
	self.STARS_CURVES = {1.6, 1.5, 1.5, 1.5, 1.5, 1.5, 1.5, 1.4, 1.3, 1.2}
	self.JC_CHANCE = 0.01
	self.JC_PICKS = 35
	self.CONTRACT_COOLDOWN_TIME = 300

	for id, row in pairs(old_jobs) do
		local job = self.jobs[id]
		if job then
			apply_legacy_row(job, row)
		end
	end

	for id, old_id in pairs(aliases) do
		local job = self.jobs[id]
		if job then
			apply_legacy_row(job, old_jobs[old_id])
		end
	end

	-- Preserve historical time of day without removing modern job indices.
	local function canonical_chain(base, variant, first, second)
		local normal, alternate = self.jobs[base], self.jobs[variant]
		local chain = normal and normal.chain
		if alternate and chain and #chain == 2 and chain[1].level_id == first
			and chain[2].level_id == second then
			local restored = {}
			for i, stage in ipairs(chain) do
				local row = {}
				for k,v in pairs(stage) do row[k]=v end
				restored[i]=row
			end
			alternate.chain = restored
		end
	end
	canonical_chain("watchdogs","watchdogs_night","watchdogs_1","watchdogs_2")
	canonical_chain("welcome_to_the_jungle","welcome_to_the_jungle_night","welcome_to_the_jungle_1","welcome_to_the_jungle_2")
	canonical_chain("welcome_to_the_jungle_prof","welcome_to_the_jungle_night_prof","welcome_to_the_jungle_1","welcome_to_the_jungle_2")

	for level, tier in pairs(later_tiers) do
		for id, jc in pairs(tier) do
			local job = self.jobs[id]
			if job then
				job.jc = jc
				job._u2_unlock_level = level
			end
		end
	end
end)

function NarrativeTweakData:get_jcs_from_stars(stars, infamy)
	if type(stars) ~= "number" then
		return {}
	end
	stars = math.max(1, math.min(10, math.floor(stars)))
	return self.STARS[stars].jcs
end

-- Return the first real mission chain for any normal, random or variation wrapper.
-- Vanilla job_chain handles random wrappers but not variation-only wrappers with {{}} placeholders.
function NarrativeTweakData:u2_display_job_chain(job_id)
	local visited = {}
	local function find_chain(id)
		if not id or visited[id] or not self.jobs[id] then
			return {}
		end
		visited[id] = true
		local job = self.jobs[id]
		for _, member in ipairs(job.job_wrapper or {}) do
			local chain = find_chain(member)
			if #chain > 0 then return chain end
		end
		local chain = self:job_chain(id)
		for _, stage in ipairs(chain) do
			if type(stage) == "table" and (stage.level_id or #stage > 0) then
				return chain
			end
		end
		for _, variation in ipairs(job.variation_wrapper or {}) do
			local child_chain = find_chain(variation.id)
			if #child_chain > 0 then return child_chain end
		end
		return {}
	end
	return find_chain(job_id)
end

function NarrativeTweakData:u2_job_unlock_level(job_id)
	local job = self:job_data(job_id)
	if not job or special_contacts[job.contact] then
		return 0
	end
	local required_jc = math.min(100, (tonumber(job.jc) or 0) + (job.professional and 10 or 0))
	local level = normalized_level(job._u2_unlock_level)
	for stars = 1, 10 do
		if max_jc(stars) >= required_jc then
			return math.max(level, (stars - 1) * 10)
		end
	end
	return level
end

local old_is_job_locked = NarrativeTweakData.is_job_locked
function NarrativeTweakData:is_job_locked(job_id)
	if old_is_job_locked and old_is_job_locked(self, job_id) then
		return true
	end
	-- The U2 unlock is for choosing/hosting a contract, never for joining
	-- an existing host's lobby. The native lock above still applies (e.g. VR).
	if self._u2_remote_lobby_check then
		return false
	end
	local experience = managers and managers.experience
	if not experience or not experience.current_level then
		return false
	end
	return normalized_level(experience:current_level()) < self:u2_job_unlock_level(job_id)
end

-- Native is_server_ok is synchronous. Scope the hosting-only lock bypass
-- to its remote-lobby check; restore the flag even on errors/nested calls.
-- Preserve nil/trailing return values and native refusal error codes.
local function pack_results(...)
	return {n=select("#",...), ...}
end
function NarrativeTweakData:u2_with_remote_lobby_check(fn, ...)
	local previous = self._u2_remote_lobby_check
	self._u2_remote_lobby_check = true
	local result = pack_results(pcall(fn, ...))
	self._u2_remote_lobby_check = previous
	if not result[1] then error(result[2], 0) end
	return (unpack or table.unpack)(result, 2, result.n)
end

-- Restore active historical Pro Jobs after applying the original JC curve.
dofile(ModPath .. "hooks/narrative/pro_jobs.lua")
