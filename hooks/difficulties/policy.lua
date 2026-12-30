-- Update 2 selectable difficulties. Keep native difficulty definitions intact.
-- To enable Death Wish as a later bonus, add rank 7 to enabled_ranks (or
-- append it conditionally to this shared policy table). Rank 6 stays disabled
-- unless explicitly added. All menu, Crime.NET and matchmaking guards use
-- this same list; IDs are never renumbered.
-- Publish the cache as a global side effect; Diesel does not reliably return
-- values from dofile. Publish only after all methods are installed.
if _G.OriginalPackUpdate2DifficultyPolicy then
	return _G.OriginalPackUpdate2DifficultyPolicy
end
local Policy = {enabled_ranks = {2, 3, 4, 5}}
local names = {easy = 1, normal = 2, hard = 3, overkill = 4, overkill_145 = 5, easy_wish = 6, overkill_290 = 7, sm_wish = 8}

function Policy.allowed(value)
	local index = names[value] or tonumber(value)
	for _, rank in ipairs(Policy.enabled_ranks) do
		if index == rank then return true end
	end
	return false
end

function Policy.selection(value, minimum)
	local index = names[value] or tonumber(value) or 2
	local best, lowest
	for _, rank in ipairs(Policy.enabled_ranks) do
		if not minimum or rank >= minimum then
			if not lowest or rank < lowest then lowest = rank end
			if rank <= index and (not best or rank > best) then best = rank end
		end
	end
	return best or lowest or Policy.enabled_ranks[1]
end

function Policy.normalize(data)
	if not data or data.server then return end
	local index = Policy.selection(data.difficulty_id or data.difficulty, data.professional and 3 or nil)
	data.difficulty_id = index
	data.difficulty = tweak_data:index_to_difficulty(index)
	data.one_down = false
end

function Policy.valid_filter(value)
	return Policy.allowed(value) or tonumber(value) == -1 or tonumber(value) == 0
end

-- Matchmaking's own check also calls NarrativeTweakData:is_job_locked.
-- That engine API is used for actual native/VR lock checks as well, so
-- bypass only the added U2 hosting level gate while testing a remote lobby.
function Policy.check_remote_lobby(fn, ...)
	local narrative = tweak_data and tweak_data.narrative
	if narrative and narrative.u2_with_remote_lobby_check then
		return narrative:u2_with_remote_lobby_check(fn, ...)
	end
	return fn(...)
end

_G.OriginalPackUpdate2DifficultyPolicy = Policy
return Policy
