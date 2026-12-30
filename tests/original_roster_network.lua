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
eq(table.concat(CriminalsManager.character_names()," "),"russian german spanish american")
eq(CriminalsManager.get_num_characters(),4)
eq(cm:get_free_character_name(),last)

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
eq(bm:get_preferred_character(),"german");eq(bm:get_preferred_character_string(),"german american russian spanish")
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
-- Simulate a pre-0.1.28 host receiving the actual client preference string.
-- Dallas occupied and later characters present in its native free pool:
-- native picks the first advertised free preference before any random fallback.
local function legacy_host(preferences, occupied)
 local available={russian=true,german=true,spanish=true,american=true,bonnie=true,ethan=true}
 for _, id in ipairs(occupied) do available[id]=nil end
 for id in preferences:gmatch("%S+") do if available[id] then return id end end
 return "bonnie" -- reproduce later-character random fallback
end
eq(legacy_host("russian",{"russian"}),"bonnie")
eq(bm:get_preferred_character_string(),"russian german spanish american")
eq(legacy_host(bm:get_preferred_character_string(),{"russian"}),"german")
eq(legacy_host(bm:get_preferred_character_string(),{"russian","german","spanish"}),"american")
eq(bm:num_preferred_characters(),1) -- no change to UI/save preferences

-- Native client hooks are exercised at the actual join reply and handshake
-- interfaces; do not remap server assignments to a local-only name.
HostNetworkSession.JOIN_REPLY={OK=1,FAILED_CONNECT=0}
local replies,handshakes,lost=0,0,0
ClientNetworkSession=setmetatable({},{__index=BaseNetworkSession})
function ClientNetworkSession:on_join_request_reply(reply, id, mine, level, difficulty, one_down, state, host, user, mission, job, stage, alt, interrupted, xuid, sender)
 replies=replies+1
 self.last_reply={reply,mine,host,sender}
 return reply,id
end
function ClientNetworkSession:peer_handshake(name,id,user,account_type,account,lobby,loading,synched,character,...)
 handshakes=handshakes+1
 self._peers_all[id]=peer(character)
 return id,character,...
end
function ClientNetworkSession:server_peer() return self._peers_all[1] end
function ClientNetworkSession:on_peer_lost(host,id)
 assert(host==self:server_peer() and id==1)
 lost=lost+1
 self._peers_all[1]=nil
end
function ClientNetworkSession:is_client() return true end
function ClientNetworkSession:peer(id) return self._peers_all[id] end
dofile("hooks/team_ai/clientnetworksession.lua")
local function client()
 return setmetatable({_peers_all={[1]=peer("russian"),[2]=peer("german")}}, {__index=ClientNetworkSession})
end
local c=client()
local function reply(code,mine,host,state)
 return c:on_join_request_reply(code,2,mine,1,1,false,state,host,"uid","mission",1,1,0,0,"xuid","sender")
end
eq(reply(1,"german","russian",1),1);eq(c.last_reply[2],"german");eq(c.last_reply[4],"sender")
eq(reply(1,"american","russian",2),1) -- valid in-progress join
eq(reply(1,"bonnie","russian",1),0);eq(c.last_reply[2],"bonnie") -- refuse, not local remap
eq(reply(1,"german","ethan",1),0)
eq(reply(1,"russian","russian",1),0)
eq(reply(8,"bonnie","ethan",1),8) -- native non-success codes unchanged
eq(replies,6)
local id,char,extra=c:peer_handshake("P3",3,"uid","STEAM","acct",true,false,true,"spanish","xuid")
eq(id,3);eq(char,"spanish");eq(extra,"xuid")
c:peer_handshake("P3",3,"uid","STEAM","acct",true,false,true,"spanish") -- repeated same peer is legal
eq(handshakes,2)
c:peer_handshake("P4",4,"uid","STEAM","acct",true,false,true,"bonnie")
eq(lost,1);eq(handshakes,2)
c:u2_reject_roster("repeated");eq(lost,1)
c=client()
c:peer_handshake("P3",3,"uid","STEAM","acct",true,false,true,"german")
eq(lost,2);eq(handshakes,2)

-- A mismatched old host can also send a later AI/player during drop-in.
local synced=0
UnitNetworkHandler={_verify_gamestate=function() return true end,_gamestate_filter={any_ingame=true},
 set_unit=function() synced=synced+1;return "native" end}
alive=function(unit) return unit~=nil end
managers.network.session=function() return c end
ModPath="./"
local interacted=0
function UnitNetworkHandler:sync_interacted(...) interacted=interacted+1 end
dofile("hooks/team_ai/init_unitnetworkhandler.lua")
UnitNetworkHandler:sync_interacted(nil,1,"hostage_move",1,nil)
UnitNetworkHandler:sync_interacted(nil,1,"hostage_stay",1,nil)
UnitNetworkHandler:sync_interacted(nil,1,"other",1,nil)
eq(interacted,1)
c=client()
eq(UnitNetworkHandler:set_unit({}, "german", "", 1, 2, "player", 1),"native")
eq(UnitNetworkHandler:set_unit({}, "spanish", "", 1, 0, "player", 1),"native")
UnitNetworkHandler:set_unit({}, "bonnie", "", 1, 0, "player", 1)
eq(lost,3);eq(synced,2)
c=client()
UnitNetworkHandler:set_unit({}, "bonnie", "", 1, 2, "player", 1)
eq(lost,4);eq(synced,2)
print("PASS: original player allocation, occupied Dallas, all four peers, AI replacement, pending human reservations, preference migration, outfit, tutorial, legacy-host preference fallback, client reply/handshake and unit sync compatibility")
