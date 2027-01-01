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
	return tonumber(value) == -1 or tonumber(value) == 0
end

-- Only the native Crime.NET/filter entry points see "Any". The saved UserManager
-- setting is never replaced, even while resetting the other lobby filters.
local filter_name = "crimenet_filter_difficulty"
local unpack_values = table.unpack or unpack
local function pack(...) return {n=select("#",...),...} end

function Policy.with_unfiltered_user(fn,...)
    local user = managers and managers.user
    if not user then return fn(...) end
    local old_get,old_set = user.get_setting,user.set_setting
    local raw_get,raw_set = rawget(user,"get_setting"),rawget(user,"set_setting")
    if old_get then
        user.get_setting = function(self,key,...)
            if key == filter_name then return -1 end
            return old_get(self,key,...)
        end
    end
    if old_set then
        user.set_setting = function(self,key,...)
            if key == filter_name then return end
            return old_set(self,key,...)
        end
    end
    local result = pack(pcall(fn,...))
    user.get_setting,user.set_setting = raw_get,raw_set
    if not result[1] then error(result[2],0) end
    return unpack_values(result,2,result.n)
end

local function unfiltered_map(filters)
    local copy = {}
    for k,v in pairs(filters or {}) do
        if k ~= "difficulty" then copy[k] = v end
    end
    copy.difficulty = {key="difficulty",value=-1,comparision_type="equal"}
    return copy
end

function Policy.clear_runtime_filter(matchmake)
    if not matchmake then return end
    -- Native lobby browser skips -1; its separate callback filter skips 0.
    matchmake._difficulty_filter = 0
    local filters = matchmake._lobby_filters
    if filters and (not filters.difficulty or filters.difficulty.value ~= -1) then
        matchmake._lobby_filters = unfiltered_map(filters)
    end
end

function Policy.install_unfiltered_matchmaking(class)
    if not class or rawget(class,"_op_u2_unfiltered_installed") then return end
    class._op_u2_unfiltered_installed = true
    local add = class.add_lobby_filter
    if add then function class:add_lobby_filter(key,value,...)
        return add(self,key,key=="difficulty" and -1 or value,...)
    end end
    local set_filters = class.set_lobby_filters
    if set_filters then function class:set_lobby_filters(filters,...)
        return set_filters(self,unfiltered_map(filters),...)
    end end
    local get_filters = class.lobby_filters
    if get_filters then function class:lobby_filters(...)
        Policy.clear_runtime_filter(self)
        return get_filters(self,...)
    end end
    local get = class.get_lobby_filter
    if get then function class:get_lobby_filter(key,...)
        if key=="difficulty" then return -1 end
        return get(self,key,...)
    end end
    local set_difficulty = class.set_difficulty_filter
    if set_difficulty then function class:set_difficulty_filter(value,...)
        return set_difficulty(self,0,...)
    end end
    local get_difficulty = class.difficulty_filter
    if get_difficulty then function class:difficulty_filter(...) return 0 end end
    for _,name in ipairs({"load_user_filters","reset_filters"}) do
        local native = class[name]
        if native then class[name] = function(self,...)
            local result = pack(Policy.with_unfiltered_user(native,self,...))
            Policy.clear_runtime_filter(self)
            return unpack_values(result,1,result.n)
        end end
    end
    local load_globals = class._load_globals
    if load_globals then function class:_load_globals(...)
        local result = pack(load_globals(self,...))
        Policy.clear_runtime_filter(self)
        return unpack_values(result,1,result.n)
    end end
    local search = class.search_lobby
    if search then function class:search_lobby(...)
        Policy.clear_runtime_filter(self)
        return search(self,...)
    end end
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
