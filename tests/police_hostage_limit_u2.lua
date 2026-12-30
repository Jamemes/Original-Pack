-- Exercise the native surrender gate and team-wide police-only count.
GroupAIStateBase = {}
function GroupAIStateBase:police_hostage_count()
    return self._police_hostage_headcount
end
function GroupAIStateBase:on_hostage_state(state, key, police)
    if state then
        assert(not self._hostage_keys[key])
        self._hostage_keys[key] = police and "police" or "civilian"
    else
        assert(self._hostage_keys[key])
        self._hostage_keys[key] = nil
    end
    self._hostage_headcount = self._hostage_headcount + (state and 1 or -1)
    if police then self._police_hostage_headcount = self._police_hostage_headcount + (state and 1 or -1) end
end
-- Former 250.1 behavior: 4 base slots plus one per Domination upgrade,
-- and converted cops consumed slots. Use a mock matching that predicate.
function GroupAIStateBase:has_room_for_police_hostage()
    return 4 + self._players_with_skill > self._police_hostage_headcount + #self._converted_police
end
local state = setmetatable({
    _hostage_headcount=0, _police_hostage_headcount=0, _hostage_keys={},
    _players_with_skill=4, _converted_police={}
}, {__index=GroupAIStateBase})
dofile("hooks/stealth_u2/police_hostage_limit.lua")
-- This is the native CopLogicIdle.on_intimidated eligibility branch;
-- the native logic enters intimidated and accounts for the police hostage.
local function attempt_police_hostage(key, skilled)
    if state:has_room_for_police_hostage() and skilled then
        state:on_hostage_state(true,key,true)
        return true
    end
    return false
end
assert(state:has_room_for_police_hostage())
for i=1,8 do state:on_hostage_state(true,i,false) end
assert(state:has_room_for_police_hostage()) -- civilians don't consume slot
assert(not attempt_police_hostage(20,false)) -- skill eligibility unchanged
assert(attempt_police_hostage(21,true))
assert(not state:has_room_for_police_hostage())
assert(not attempt_police_hostage(22,true)) -- other player's request
assert(state._police_hostage_headcount==1 and state._hostage_headcount==9)
state._players_with_skill=0
assert(not state:has_room_for_police_hostage())
state:on_hostage_state(false,21,true) -- death, escape, trade or conversion
state._converted_police={21}
assert(state:has_room_for_police_hostage()) -- Joker isn't a police hostage
assert(attempt_police_hostage(23,true))
assert(not attempt_police_hostage(24,true))
state:on_hostage_state(false,23,true)
assert(state:has_room_for_police_hostage())
local f=assert(io.open("hooks/team_ai/init_groupaistatebase.lua","r"))
assert(f:read("*a"):find('hooks/stealth_u2/police_hostage_limit.lua',1,true));f:close()
print("PASS: single team-wide police hostage; civilians, skill checks, conversions and released slots preserved")
