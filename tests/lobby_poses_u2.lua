-- Run from repo root: texlua tests/lobby_poses_u2.lua
-- Native 250.1 lobby entry and cleanup reproduced from f5715bdb.
local function eq(a,b,msg) assert(a==b,(msg or "mismatch")..": "..tostring(a).." ~= "..tostring(b)) end
local function clone(v) return {x=v.x,y=v.y,z=v.z} end
function Vector3(x,y,z) return {x=x or 0,y=y or 0,z=z or 0} end
function Rotation(y,p,r) return {yaw=y or 0,pitch=p or 0,roll=r or 0} end
math.UP = Vector3(0,0,1)
mrotation = {
 set_yaw_pitch_roll=function(r,y,p,t) r.yaw,r.pitch,r.roll=y,p,t end,
 set_look_at=function(r,v,up) r.look=clone(v); r.up=up end
}
mvector3={
 set=function(a,b) a.x,a.y,a.z=b.x,b.y,b.z end,
 y=function(a) return a.y end,
 set_y=function(a,y) a.y=y end,
 set_z=function(a,z) a.z=z end,
 negate=function(a) a.x,a.y,a.z=-a.x,-a.y,-a.z end,
 rotate_with=function(a,r) local y=math.rad(r.yaw); a.x,a.y=a.x*math.cos(y)-a.y*math.sin(y),a.x*math.sin(y)+a.y*math.cos(y) end
}
function Idstring(s) return s end
function alive(u) return u and not u.dead end
local ids_unit="unit"
DynamicResourceManager={DYN_RESOURCES_PACKAGE="dynamic"}
World={delete_unit=function(self,u) u.dead=true end}
local unloaded={}
local outfit={
 character="outfit_character",
 mask={mask_id="dallas",blueprint="mask_blueprint"},
 armor="level_3", deployable="ammo_bag",
 primary={factory_id="factory_primary",blueprint="primary_blueprint",cosmetics="skin"},
 secondary={factory_id="factory_secondary",blueprint="secondary_blueprint"},
 armor_skin="armor_skin",player_style="style",suit_variation="variation",glove_id="glove"
}
local session={
 peer=function(self,i) if i~=5 then return {character_id=function()return "network_character_"..i end} end end,
 local_peer=function()return {id=function()return 2 end}end
}
managers={
 network={session=function()return session end},
 blackmarket={
  unpack_outfit_from_string=function(self,str)eq(str,"packed");return outfit end,
  mask_blueprint_from_outfit_string=function(self,str)eq(str,"packed");return outfit.mask.blueprint end,
  equipped_armor_skin=function()return "default_skin" end,
  equipped_player_style=function()return "default_style" end,
  get_suit_variation=function()return "default_variation" end,
  equipped_glove_id=function()return "default_glove" end
 },
 dyn_resource={unload=function(self,kind,name,pkg,async) eq(kind,"unit");eq(pkg,"dynamic");eq(async,false);unloaded[name]=true end}
}
local function unit(i)
 local u={slot=i,poses={},redirects={},props={}}
 local machine={set_parameter=function(self,state,pose,value) eq(state,"idle_menu_state");u.weights=u.weights or {};u.weights[pose]=value;if value==1 then u.poses[#u.poses+1]=pose end end}
 function u:play_redirect(name) self.redirects[#self.redirects+1]=name;return "idle_menu_state" end
 function u:anim_state_machine()return machine end
 function u:key()return self.slot end
 function u:set_position(v)self.pos=clone(v) end
 function u:set_rotation(r)self.rot=r end
 return u
end
local function prop()return {unlink=function(self)self.unlinked=true end,set_slot=function(self,slot)self.slot=slot end}end
MenuSceneManager={}
function MenuSceneManager:_init_character(unit, peer_id)
	local state = unit:play_redirect(Idstring("idle_menu"))

	unit:anim_state_machine():set_parameter(state, "husk" .. peer_id, 1)
end

function MenuSceneManager:set_lobby_character_out_fit(i, outfit_string, rank)
	local outfit = managers.blackmarket:unpack_outfit_from_string(outfit_string)
	local character = outfit.character

	if managers.network:session() then
		if not managers.network:session():peer(i) then
			return
		end

		character = managers.network:session():peer(i):character_id()
	end

	self:change_lobby_character(i, character)

	local unit = self._lobby_characters[i]
	local mask_blueprint = managers.blackmarket:mask_blueprint_from_outfit_string(outfit_string)

	self:set_character_mask_by_id(outfit.mask.mask_id, outfit.mask.blueprint, unit, i)
	self:set_character_armor(outfit.armor, unit)
	self:set_character_deployable(outfit.deployable, unit, i)
	self:set_character_armor_skin(outfit.armor_skin or managers.blackmarket:equipped_armor_skin(), unit)
	self:set_character_player_style(outfit.player_style or managers.blackmarket:equipped_player_style(), outfit.suit_variation or managers.blackmarket:get_suit_variation(), unit)
	self:set_character_gloves(outfit.glove_id or managers.blackmarket:equipped_glove_id(), unit)
	self:_delete_character_weapon(unit, "all")

	local prio_item = self:_get_lobby_character_prio_item(rank, outfit)

	if prio_item == "rank" then
		self:set_character_card(i, rank, unit)
	else
		self:_select_lobby_character_pose(i, unit, outfit[prio_item])
		self:set_character_equipped_weapon(unit, outfit[prio_item].factory_id, outfit[prio_item].blueprint, "primary", outfit[prio_item].cosmetics)
	end

	local is_me = i == managers.network:session():local_peer():id()
	local mvec = Vector3()
	local math_up = math.UP
	local pos = Vector3()
	local rot = Rotation()

	mrotation.set_yaw_pitch_roll(rot, self._characters_rotation[(is_me and 4 or 0) + i], 0, 0)
	mvector3.set(pos, self._characters_offset)

	if is_me then
		mvector3.set_y(pos, mvector3.y(pos) + 100)
	end

	mvector3.rotate_with(pos, rot)
	mvector3.set(mvec, pos)
	mvector3.negate(mvec)
	mvector3.set_z(mvec, 0)
	mrotation.set_look_at(rot, mvec, math_up)
	unit:set_position(pos)
	unit:set_rotation(rot)
	self:set_lobby_character_visible(i, true)
end

function MenuSceneManager:_delete_character_weapon(owner, type)
	local weapons = {}

	self._weapon_units[owner:key()] = self._weapon_units[owner:key()] or {}

	if type == "all" then
		table.insert(weapons, self._weapon_units[owner:key()].primary)
		table.insert(weapons, self._weapon_units[owner:key()].secondary)

		self._weapon_units[owner:key()] = nil
	else
		table.insert(weapons, self._weapon_units[owner:key()][type])

		self._weapon_units[owner:key()][type] = nil
	end

	for _, old_weapon_data in ipairs(weapons) do
		local name = old_weapon_data.name

		if alive(old_weapon_data.unit) then
			old_weapon_data.unit:unlink()
			old_weapon_data.unit:set_slot(0)
			World:delete_unit(old_weapon_data.unit)
		end

		managers.dyn_resource:unload(ids_unit, name, DynamicResourceManager.DYN_RESOURCES_PACKAGE, false)
	end

	if self._card_units and self._card_units[owner:key()] and type ~= "primary" then
		local card_unit = self._card_units[owner:key()]

		if alive(card_unit) then
			card_unit:unlink()
			card_unit:set_slot(0)
			World:delete_unit(card_unit)
		end

		self._card_units[owner:key()] = nil
	end
end
function MenuSceneManager:change_lobby_character(i,c) self._lobby_characters[i].character=c end
function MenuSceneManager:set_character_mask_by_id(mask,bp,u,i) eq(i,u.slot);u.props.mask=mask;u.props.blueprint=bp end
function MenuSceneManager:set_character_armor(armor,u)u.props.armor=armor end
function MenuSceneManager:set_character_deployable(deployable,u,i)eq(i,u.slot);u.props.deployable=deployable end
function MenuSceneManager:set_character_armor_skin(skin,u)u.props.skin=skin end
function MenuSceneManager:set_character_player_style(style,variation,u)u.props.style=style;u.props.variation=variation end
function MenuSceneManager:set_character_gloves(glove,u)u.props.glove=glove end
function MenuSceneManager:set_lobby_character_visible(i,visible)self._lobby_characters[i].visible=visible end
function MenuSceneManager:_get_lobby_character_prio_item(rank,o) self.prio_calls=self.prio_calls+1;return rank and rank>0 and "rank" or "primary" end
function MenuSceneManager:set_character_card(i,rank,u)
 self.card_calls=self.card_calls+1
 u:anim_state_machine():set_parameter(u:play_redirect("idle_menu"),"husk_card"..i,1)
 self._card_units[u:key()]=prop()
end
function MenuSceneManager:_select_lobby_character_pose(i,u,weapon)u:anim_state_machine():set_parameter(u:play_redirect("idle_menu"),"lobby_generic_idle"..i,1) end
function MenuSceneManager:set_character_equipped_weapon(u,factory,bp,kind,cosmetics)
 self.weapon_calls=self.weapon_calls+1
 self._weapon_units[u:key()]={[kind]={name=factory,unit=prop()}}
end
function MenuSceneManager:_select_character_pose()return "inventory" end
function MenuSceneManager:_select_henchmen_pose()return "henchmen" end
function MenuSceneManager:set_lobby_character_stance(i,stance)self._lobby_characters[i]:play_redirect(stance)end
local old_inventory=MenuSceneManager._select_character_pose
local old_henchmen=MenuSceneManager._select_henchmen_pose
local old_stance=MenuSceneManager.set_lobby_character_stance
local scene=setmetatable({
 _lobby_characters={unit(1),unit(2),unit(3),unit(4)},
 _weapon_units={},_card_units={},
 _characters_offset=Vector3(0,-200,-130),
 _characters_rotation={-89,-73,-56,-106,-89,-64,-35,-115},
 prio_calls=0,card_calls=0,weapon_calls=0
},{__index=MenuSceneManager})
for i=1,4 do scene:_init_character(scene._lobby_characters[i],i) end
-- Reproduce later native pose and props through the actual outfit API.
scene:set_lobby_character_out_fit(1,"packed",0)
scene:set_lobby_character_out_fit(2,"packed",7)
local u1,u2=scene._lobby_characters[1],scene._lobby_characters[2]
eq(u1.poses[#u1.poses],"lobby_generic_idle1")
eq(u2.poses[#u2.poses],"husk_card2")
eq(scene.weapon_calls,1);eq(scene.card_calls,1);eq(scene.prio_calls,2)
local stale_weapon=scene._weapon_units[1].primary.unit
local stale_card=scene._card_units[2]
local posthook
Hooks={PostHook=function(self,class,method,id,fn)eq(class,MenuSceneManager);eq(method,"_setup_bg");posthook=fn end}
-- Resolve real runtime source from manifest rather than a test-only load path.
local f=assert(io.open("mod.txt","r"));local manifest=f:read("*a");f:close()
local path
for entry in manifest:gmatch("{[^{}]+}") do
 if entry:find('"hook_id"%s*:%s*"lib/managers/menu/menuscenemanager"') then path=entry:match('"script_path"%s*:%s*"([^"]+)"') end
end
assert(path);dofile(path);assert(posthook,"existing logo behavior lost")
-- Use the same unarmed poses on every peer while
-- equipment/outfit packets still process as native, including Infamy rank.
for i=1,4 do
 scene:set_lobby_character_out_fit(i,"packed",i==2 and 7 or 0)
 local u=scene._lobby_characters[i]
 eq(u.poses[#u.poses],"husk"..i)
 eq(u.redirects[#u.redirects],"idle_menu")
 eq(u.character,"network_character_"..i);eq(u.visible,true)
 eq(u.props.mask,outfit.mask.mask_id);eq(u.props.blueprint,outfit.mask.blueprint)
 eq(u.props.armor,outfit.armor);eq(u.props.deployable,outfit.deployable)
 eq(u.props.skin,outfit.armor_skin);eq(u.props.style,outfit.player_style)
 eq(u.props.variation,outfit.suit_variation);eq(u.props.glove,outfit.glove_id)
 eq(u.pos.z,-130)
 local radius=math.sqrt(u.pos.x^2+u.pos.y^2)
 assert(math.abs(radius-(i==2 and 100 or 200))<0.00001)
 eq(u.rot.yaw,scene._characters_rotation[(i==2 and 4 or 0)+i])
 eq(u.rot.look.x,-u.pos.x);eq(u.rot.look.y,-u.pos.y);eq(u.rot.look.z,0)
 eq(scene._weapon_units[i],nil);eq(scene._card_units[i],nil)
end
assert(stale_weapon.dead and stale_weapon.unlinked and unloaded.factory_primary)
assert(stale_card.dead and stale_card.unlinked)
eq(scene.weapon_calls,1);eq(scene.card_calls,1);eq(scene.prio_calls,2)
-- A peer refresh cannot switch back to choice-dependent weapon/card poses,
-- and must not restart the already-playing idle animation.
outfit.primary.factory_id="new_factory"
outfit.armor_skin,outfit.player_style,outfit.suit_variation,outfit.glove_id=nil,nil,nil,nil
local before=#u2.redirects
for _=1,8 do scene:set_lobby_character_out_fit(2,"packed",100) end
eq(#u2.redirects,before,"repeated outfit refresh restarted idle_menu")
eq(u2.poses[#u2.poses],"husk2")
eq(u2.props.skin,"default_skin");eq(u2.props.style,"default_style");eq(u2.props.variation,"default_variation");eq(u2.props.glove,"default_glove")
eq(scene.weapon_calls,1);eq(scene.card_calls,1);eq(scene.prio_calls,2)
-- Native guard for a stale peer and stance/inventory/henchmen paths remain untouched.
scene:set_lobby_character_out_fit(5,"packed",100)
local saved_session=managers.network.session
managers.network.session=function()return nil end
scene:set_lobby_character_out_fit(2,"packed",100)
managers.network.session=saved_session
local saved_local_peer=session.local_peer
session.local_peer=function()return nil end
scene:set_lobby_character_out_fit(2,"packed",100)
session.local_peer=saved_local_peer
eq(#u2.redirects,before,"stale session/peer restarted idle_menu")
eq(MenuSceneManager._select_character_pose,old_inventory)
eq(MenuSceneManager._select_henchmen_pose,old_henchmen)
eq(MenuSceneManager.set_lobby_character_stance,old_stance)
scene:set_lobby_character_stance(1,"ready")
eq(u1.redirects[#u1.redirects],"ready")
print("PASS: native lobby outfit API restores original four peer poses, no gun/card, native cleanup, cosmetics, position, rank and stale-peer handling; inventory/henchmen untouched")

for local_id=1,4 do
 session.local_peer=function()return {id=function()return local_id end}end
 local poses={}
 for i=4,1,-1 do
  local u=scene._lobby_characters[i]
  scene:set_lobby_character_out_fit(i,"packed",0)
  local pose=u.poses[#u.poses]
  local expected=i==local_id and 2 or (i==2 and local_id or i)
  eq(pose,"husk"..expected)
  assert(not poses[pose],"Duplicate clip assignment");poses[pose]=true
  for j=1,4 do eq(u.weights["husk"..j],pose=="husk"..j and 1 or 0) end

  local n=#u.redirects
  scene:set_lobby_character_out_fit(i,"packed",0)
  eq(#u.redirects,n)
 end
end
print("PASS: local clasped-hands clip 2 for host and clients; all four clips unique; repeated outfit preserves pose")

-- On-disk diagnostics must distinguish a missing native override from four
-- byte-matching files, without activating the experimental Wren loader.
local native_open=io.open
local logs={}
log=function(s)logs[#logs+1]=s end
io.open=function(path,mode)
 if path:find("assets/mod_overrides/Original-Pack-U2-Lobby/",1,true) then return nil end
 return native_open(path,mode)
end
scene._u2_lobby_assets_reported=nil
scene:set_lobby_character_out_fit(4,"packed",0)
assert(logs[1]:find("0/4 match on disk",1,true))
io.open=function(path,mode)
 local name=path:match("^assets/mod_overrides/Original%-Pack%-U2%-Lobby/(.+)$")
 if name then path="assets/x64/"..name end
 return native_open(path,mode)
end
scene._u2_lobby_assets_reported=nil
logs={}
scene:set_lobby_character_out_fit(4,"packed",0)
assert(logs[1]:find("4/4 match on disk",1,true))
io.open=native_open
print("PASS: native override missing/matching diagnostics do not claim playback")
