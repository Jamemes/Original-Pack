-- Real mod hooks with the native host join and BlackMarket entry interfaces.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
function deep_clone(t) return t end
Hooks={PostHook=function()end}
CriminalsManager={MAX_NR_TEAM_AI=3,MAX_NR_CRIMINALS=4,
	_reserve_loadout_for=function()end,get_loadout_for=function()end}
function CriminalsManager:character_by_name(name) return self._characters_by_name[name] end
function CriminalsManager:is_character_as_AI_level_blocked() return false end
local old_to_new={russian="dallas",german="wolf",spanish="chains",american="hoxton"}
local new_to_old={dallas="russian",wolf="german",chains="spanish",hoxton="american"}
function CriminalsManager.convert_old_to_new_character_workname(name) return old_to_new[name] or name end
function CriminalsManager.convert_new_to_old_character_workname(name) return new_to_old[name] or name end
dofile("hooks/team_ai/criminalsmanager.lua")
local cm=setmetatable({_characters_by_name={}}, {__index=CriminalsManager})
for _,name in ipairs({"russian","german","spanish","american","ethan","jowi"}) do
	cm._characters_by_name[name]={name=name,taken=false,data={}}
end

BaseNetworkSession={}
function BaseNetworkSession:local_peer() return self._local_peer end
function BaseNetworkSession:all_peers() return self._peers_all end
HostNetworkSession=setmetatable({}, {__index=BaseNetworkSession})
local native_calls=0
local function peer(name)
	return {character=function() return name end}
end
function HostNetworkSession:add_peer(name,rpc,in_lobby,loading,synched,id,character,...)
	native_calls=native_calls+1
	assert(CriminalsManager.u2_is_original_character(character))
	assert(select(1,...)=="user_id")
	id=id or native_calls+1
	self._peers_all[id]=peer(character)
	return id,self._peers_all[id]
end
dofile("hooks/team_ai/basenetworksession.lua")
dofile("hooks/team_ai/hostnetworksession.lua")
local session=setmetatable({_peers_all={},_local_peer=peer("russian")},{__index=HostNetworkSession})
local market={preferred_henchmen=function() return {"ethan","russian","german","spanish","american"} end}
managers={criminals=cm,network={session=function() return session end},blackmarket=market}
-- Reproduce the report: Dallas already reserved, both later and occupied
-- preferences rejected. A free preferred original is still respected.
eq(session:check_peer_preferred_character("ethan russian german"),"german")
local id,p=session:add_peer("P2",nil,true,false,false,nil,"russian","user_id")
assert(id and p);assert(p:character()~="russian")
local chosen=p:character()
session._peers_all[1]=session._local_peer
-- Actual lobby picker and in-game drop-in share the same allocation entry.
local free=session:check_peer_preferred_character("ethan russian "..chosen)
assert(free and free~=chosen and free~="russian")
cm._characters_by_name[free].taken=true
cm._characters_by_name[free].data.ai=true
eq(session:check_peer_preferred_character(free),free) -- bot replacement remains legal
local id3,p3=session:add_peer("P3",nil,false,false,false,nil,free,"user_id")
assert(id3 and p3);eq(p3:character(),free)
local last=session:check_peer_preferred_character("")
assert(last and last~=free and last~=chosen and last~="russian")
local id4,p4=session:add_peer("P4",nil,true,false,false,nil,"ethan","user_id")
eq(p4:character(),last)
assert(session:check_peer_preferred_character("ethan")==nil)
assert(session:add_peer("Full",nil,true,false,false,nil,"ethan","user_id")==nil)
eq(native_calls,3)
-- Pending human peer reservations (without units) must not be picked by AI.
assert(cm:u2_free_ai_character()==nil)
session._peers_all[id4]=nil;eq(cm:u2_free_ai_character(),last)
-- Preserve native IDs and registry; only the eligible selection pool changes.
local arr=CriminalsManager.u2_original_character_names()
arr[1]="ethan"
eq(CriminalsManager.u2_original_character_names()[1],"russian")
assert(cm._characters_by_name.ethan)

BlackMarketManager={_verify_preferred_characters=function(self) assert(self._global._preferred_characters[1]);return "verified" end,
	verify_dlc_items=function(self) assert(CriminalsManager.u2_is_original_character(self._global._preferred_character));return "dlc" end,
	get_preferred_character=function(self,i) return self.forced or self._global._preferred_characters[i or 1] end,
	get_preferred_character_string=function(self) return table.concat(self._global._preferred_characters," ") end,
	get_preferred_characters_list=function(self) return self._global._preferred_characters end,
	num_preferred_characters=function(self) return #self._global._preferred_characters end,
	outfit_string=function(self)
		for id,d in pairs(self._global.characters) do if d.equipped then return id end end
	end,
	set_preferred_character=function(self,n,i) self._global._preferred_characters[i or 1]=n;self:_verify_preferred_characters();return true end,
	equip_character=function(self,n) self.native_equip=n;return true end,
	get_sorted_characters=function() return {"russian","ethan","german","spanish","american","jowi"} end
}
dofile("hooks/team_ai/blackmarket_characters.lua")
local g={_preferred_characters={"ethan","german","german","american"},_preferred_character="ethan",
	characters={dallas={},wolf={},chains={},hoxton={},ethan={equipped=true}},crafted_items={masks={untouched=true}}}
local bm=setmetatable({_global=g},{__index=BlackMarketManager})
eq(bm:verify_dlc_items(),"dlc")
eq(bm:get_preferred_character(),"german");eq(bm:get_preferred_character_string(),"german american")
eq(bm:num_preferred_characters(),2);eq(bm:outfit_string(),"wolf");eq(g.characters.ethan.equipped,false)
assert(g.crafted_items.masks.untouched)
eq(bm:set_preferred_character("ethan"),false)
eq(bm:equip_character("ethan"),false)
eq(bm:set_preferred_character("spanish"),true)
eq(bm:get_preferred_character(),"spanish")
eq(bm:outfit_string(),"chains")
eq(bm:equip_character("hoxton"),true);eq(bm.native_equip,"hoxton")
eq(table.concat(bm:get_sorted_characters()," "),"russian german spanish american")
g._preferred_characters={"ethan"};g._preferred_character="ethan"
eq(bm:get_preferred_character(),"russian")
eq(bm:outfit_string(),"dallas")
bm.forced="russian";eq(bm:get_preferred_character(),"russian")
print("PASS: original player allocation, occupied Dallas, all four peers, AI replacement, pending human reservations, preference migration, outfit and tutorial compatibility")
