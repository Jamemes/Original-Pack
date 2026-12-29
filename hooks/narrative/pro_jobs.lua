-- Active professional contracts from Update 2's original _jobs_index.
-- Keep existing 250.1 job indices/asset definitions; append only missing variants.
local existing_pro = {
	ukrainian_job_prof = 30,
	branchbank_prof = 40,
	branchbank_gold_prof = 30,
	welcome_to_the_jungle_wrapper_prof = 70,
	welcome_to_the_jungle_prof = 70,
	welcome_to_the_jungle_night_prof = 70
}
local new_pro = {
	{ id = "framing_frame_prof", source = "framing_frame", jc = 60, base_jc = 40 },
	{ id = "watchdogs_prof", source = "watchdogs", metadata = "watchdogs_wrapper", jc = 60, base_jc = 40 },
	{ id = "alex_prof", source = "alex", jc = 70, base_jc = 50 },
	{ id = "firestarter_prof", source = "firestarter", jc = 70, base_jc = 50 }
}

local function mark(job, jc)
	job.jc = jc
	job.professional = true
	job.region = "professional"
end

local function scale_rewards(job, ratio)
	-- The original star-based payouts increased with the professional JC.
	-- Modern payouts use per-difficulty arrays, so adapt the original ratio.
	for _, field in ipairs({"payout", "contract_cost"}) do
		local values = job[field]
		if type(values) == "table" then
			for i, amount in ipairs(values) do
				if type(amount) == "number" then
					values[i] = math.floor(amount * ratio + 0.5)
				end
			end
		end
	end
end

local function restore_pro_jobs(self)
	for id, jc in pairs(existing_pro) do
		if self.jobs[id] then
			mark(self.jobs[id], jc)
		end
	end

	local indexed = {}
	for _, id in ipairs(self._jobs_index or {}) do
		indexed[id] = true
	end

	for _, spec in ipairs(new_pro) do
		local source = self.jobs[spec.source]
		local job = self.jobs[spec.id]
		if not job and source then
			job = deep_clone(source)
			local metadata = spec.metadata and self.jobs[spec.metadata]
			if metadata then
				for key, value in pairs(metadata) do
					if job[key] == nil then
						job[key] = type(value) == "table" and deep_clone(value) or value
					end
				end
			end

			-- Watchdogs was one day/night chain in U2. Clone the playable
			-- modern daytime child, not its one-row random wrapper.
			job.wrapped_to_job = nil
			job.variation = nil
			job.job_wrapper = nil
			job.variation_wrapper = nil
			mark(job, spec.jc)
			scale_rewards(job, spec.jc / spec.base_jc)
			self.jobs[spec.id] = job
		elseif job then
			mark(job, spec.jc)
		end

		if job and not indexed[spec.id] then
			table.insert(self._jobs_index, spec.id)
			indexed[spec.id] = true
		end
	end
end

Hooks:PostHook(NarrativeTweakData, "init", "OriginalPack.Update2.ProJobs", restore_pro_jobs)
