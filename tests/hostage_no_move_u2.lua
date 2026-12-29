-- Run from repository root: lua tests/hostage_no_move_u2.lua
local here = arg and arg[0] or ""
local root = here:match("^(.*[/\\])tests[/\\]") or "./"
local calls={}
local function native(name)
    return function(self, ...)
        calls[name] = (calls[name] or 0) + 1
        return true
    end
end

local server=true
Network={is_server=function() return server end}
local base = {
    can_select=native("can_select"), can_interact=native("can_interact"),
    interact_start=native("interact_start"), interact=native("interact"),
    sync_interacted=native("sync_interacted"), _interact_blocked=function() return false end,
    set_tweak_data=function(self,id) self.tweak_data=id end,
    set_active=function(self,active,sync) self._active=active; self.synced=sync; return active end
}
IntimitateInteractionExt=setmetatable({}, {__index=base})
CivilianBrain={on_hostage_move_interaction=function(self,instigator,command)
    self.last=command
    if command=="move" then self.objective={type="follow"} end
    return true
end}
CopBrain={on_hostage_move_interaction=CivilianBrain.on_hostage_move_interaction}
UnitNetworkHandler={sync_interacted=native("rpc")}
for _,name in ipairs({"hostage_interactions","civilian_hostage_move","cop_hostage_move","hostage_network"}) do
    dofile(root.."hooks/stealth_u2/"..name..".lua")
end

local interaction=setmetatable({}, {__index=IntimitateInteractionExt})
interaction:set_tweak_data("intimidate")
assert(interaction:set_active(true,true))
assert(interaction:can_select() and interaction:can_interact() and interaction:interact_start() and interaction:interact() and interaction:sync_interacted())
assert(not interaction:_interact_blocked())
interaction:set_tweak_data("hostage_move")
assert(not interaction._active and interaction.synced==true)
assert(not interaction:set_active(true,true))
assert(not interaction:can_select() and not interaction:can_interact() and not interaction:interact_start() and not interaction:interact() and not interaction:sync_interacted())
assert(interaction:_interact_blocked())
assert(calls.interact==1 and calls.sync_interacted==1)
-- A client-side stale replicated ID/active state cannot re-enable the prompt.
server=false
interaction:set_tweak_data("hostage_stay")
assert(not interaction:set_active(true,false))
assert(not interaction._active and not interaction:interact() and not interaction:sync_interacted())
server=true
-- Normal hostage/trade/convert and other actions resume when their ID changes.
for _,id in ipairs({"hostage_trade","hostage_convert","intimidate","corpse_alarm_pager"}) do
    interaction:set_tweak_data(id); assert(interaction:set_active(true,true))
    assert(interaction:can_interact() and interaction:interact() and interaction:sync_interacted())
end
local civ=setmetatable({}, {__index=CivilianBrain})
local cop=setmetatable({}, {__index=CopBrain})
for _,brain in ipairs({civ,cop}) do
    assert(brain:on_hostage_move_interaction({}, "move")==false and not brain.objective)
    assert(brain:on_hostage_move_interaction(nil, "stay") and brain.last=="stay")
    assert(brain:on_hostage_move_interaction(nil, "release") and brain.last=="release")
end
UnitNetworkHandler:sync_interacted({},1,"hostage_move",1,{})
UnitNetworkHandler:sync_interacted({},1,"hostage_stay",1,{})
assert(not calls.rpc)
UnitNetworkHandler:sync_interacted({},1,"hostage_trade",1,{})
UnitNetworkHandler:sync_interacted({},1,"hostage_convert",1,{})
assert(calls.rpc==2)
print("Update 2 hostage movement guards: PASS")
