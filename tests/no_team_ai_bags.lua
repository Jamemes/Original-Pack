-- Host and husk teammate bag regression. The native entry point methods
-- below are from 250.1 (f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6).
-- Engine objects are stubbed; test from the repository root with Lua.
CarryData={carry_links={}}
CopMovement={}
UnitNetworkHandler={_gamestate_filter={any_ingame=true}}
local function eq(actual,expected,what)
	assert(actual==expected,(what or "value")..": "..tostring(actual).." ~= "..tostring(expected))
end

local server=true
Network={is_server=function()return server end}
function alive(unit)return unit~=nil and unit~=false and not unit.dead end
function Idstring(value)return value end
function call_on_next_update(fn)end -- actual visual attachment deferred by the engine
TimerManager={game=function()return {time=function()return 0 end}end}

local catch_scans,shouts,packets=0,0,{}
local ai_units={}
local state={all_AI_criminals=function()catch_scans=catch_scans+1;return ai_units end}
managers={groupai={state=function()return state end},network={session=function()return {
	send_to_peers_synched=function(_,...) packets[#packets+1]={...}end
}end}}

function UnitNetworkHandler._verify_gamestate()return true end
function UnitNetworkHandler._verify_sender()return true end

function CarryData:update(unit, t, dt)
	local needs_updating = false

	if Network:is_server() then
		needs_updating = self:_update_throw_link(unit, t, dt) or needs_updating
		needs_updating = self:_update_teleport(unit, t, dt) or needs_updating
		needs_updating = self:_update_expire_t(unit, t, dt) or needs_updating
	else
		needs_updating = self:_update_teleport(unit, t, dt) or needs_updating
	end

	if not needs_updating then
		unit:set_extension_update_enabled(IDS_CARRY_DATA, false)
	end
end

function CarryData:_update_throw_link(unit, t, dt)
	if self._linked_to or not self._spawn_time or t > self._spawn_time + 1 or not self._link_obj or not self._link_obj:visibility() then
		return false
	end

	local bag_center = self._link_obj:oobb():center()
	local links = CarryData.carry_links
	local oobb_mod = self._oobb_mod

	for u_key, entry in pairs(managers.groupai:state():all_AI_criminals()) do
		if not links[u_key] then
			local mov_ext = entry.unit:movement()

			if not mov_ext.vehicle_unit and not mov_ext:cool() and not mov_ext:downed() then
				local body_oobb = entry.unit:oobb()

				body_oobb:grow(oobb_mod)

				if body_oobb:point_inside(bag_center) then
					body_oobb:shrink(oobb_mod)
					entry.unit:sound():say("r03x_sin", true)
					self:link_to(entry.unit)

					return false
				end

				body_oobb:shrink(oobb_mod)
			end
		end
	end

	return true
end

function CarryData:clbk_pickup_SO_verification(candidate_unit)
	if not self._steal_SO_data or not self._steal_SO_data.SO_id then
		debug_pause_unit(self._unit, "[CarryData:clbk_pickup_SO_verification] SO is not registered", self._unit, candidate_unit, inspect(self._steal_SO_data))

		return
	end

	local mov_ext = candidate_unit:movement()

	if mov_ext:cool() then
		return
	end

	if not candidate_unit:base():char_tweak().steal_loot then
		return
	end

	local nav_seg = mov_ext:nav_tracker():nav_segment()

	if not self._steal_SO_data.pickup_area.nav_segs[nav_seg] then
		if math.abs(self._steal_SO_data.pickup_pos.z - mov_ext:m_pos().z) >= 250 then
			return
		end

		local close_by

		for _, neighbour_area in pairs(self._steal_SO_data.pickup_area.neighbours) do
			if neighbour_area.nav_segs[nav_seg] then
				close_by = true

				break
			end
		end

		if not close_by then
			return
		end
	end

	return true
end

function CarryData:link_to(parent_unit)
	if not self._link_body then
		Application:error("[CarryData:link_to] No available link body carry unit. ", self._unit)

		return
	end

	if CarryData.carry_links[parent_unit:key()] then
		debug_pause_unit(parent_unit, "[CarryData:link_to] Parent unit was already carrying something?. ", parent_unit)
	end

	CarryData.carry_links[parent_unit:key()] = true

	if self._linked_to then
		local linked_mov_ext = self._linked_to:movement()

		if linked_mov_ext and linked_mov_ext.set_carrying_bag then
			linked_mov_ext:set_carrying_bag(nil)
		end

		self._unit:unlink()
	end

	self._link_body:set_keyframed()

	local int_ext = self._unit:interaction()

	if int_ext then
		int_ext._has_modified_timer = true
		int_ext._air_start_time = TimerManager:game():time()
	end

	self:_remove_body_activation_clbk()

	if self._steal_SO_data and (not self._steal_SO_data.picked_up or parent_unit ~= self._steal_SO_data.thief) then
		self:_unregister_steal_SO()
	end

	if self._register_out_of_world_clbk_id then
		managers.enemy:remove_delayed_clbk(self._register_out_of_world_clbk_id)

		self._register_out_of_world_clbk_id = nil
	end

	if self._register_steal_SO_clbk_id then
		managers.enemy:remove_delayed_clbk(self._register_steal_SO_clbk_id)

		self._register_steal_SO_clbk_id = nil
	end

	self:_remove_collisions()

	self._linked_to = parent_unit

	call_on_next_update(function()
		if not alive(self._unit) or not alive(parent_unit) or self._linked_to ~= parent_unit or self._zipline_unit then
			return
		end

		local parent_obj_name = Idstring("Neck")
		local parent_obj = parent_unit:get_object(parent_obj_name)

		if not parent_obj then
			parent_obj = parent_unit:orientation_object()
			parent_obj_name = parent_obj:name()
		end

		parent_unit:link(parent_obj_name, self._unit)

		local parent_obj_rot = parent_obj:rotation()
		local world_pos = parent_obj:position() - parent_obj_rot:z() * 30 - parent_obj_rot:y() * 10

		self._unit:set_position(world_pos)
		self._unit:set_velocity(Vector3(0, 0, 0))

		local world_rot = Rotation(parent_obj_rot:x(), -parent_obj_rot:z())

		self._unit:set_rotation(world_rot)
	end)

	local linked_mov_ext = parent_unit:movement()

	if linked_mov_ext and linked_mov_ext.set_carrying_bag then
		linked_mov_ext:set_carrying_bag(self._unit)
	end

	self:_set_expire_enabled(false)

	if Network:is_server() then
		managers.network:session():send_to_peers_synched("loot_link", self._unit, parent_unit)
	end
end

function CarryData:unlink()
	if not self._link_body or not self._linked_to then
		return
	end

	local linked_to = self._linked_to

	self._linked_to = nil
	CarryData.carry_links[linked_to:key()] = nil

	local linked_mov_ext = linked_to:movement()

	if linked_mov_ext and linked_mov_ext.set_carrying_bag then
		linked_mov_ext:set_carrying_bag(nil)
	end

	self._unit:unlink()
	self._link_body:set_dynamic()
	self:_restore_collisions()

	local int_ext = self._unit:interaction()

	if int_ext then
		int_ext:register_collision_callbacks()
	end

	self:_set_expire_enabled(true)

	if Network:is_server() then
		managers.network:session():send_to_peers_synched("loot_link", self._unit, self._unit)
		self:_add_body_activation_clbk()

		if self._AI_carry and not self._register_steal_SO_clbk_id then
			self._register_steal_SO_clbk_id = "carrydata_registerSO" .. tostring(self._unit:key())

			managers.enemy:add_delayed_clbk(self._register_steal_SO_clbk_id, callback(self, self, "clbk_register_steal_SO"), TimerManager:game():time() + 2 * math.random())
		end
	end
end

function CopMovement:set_carrying_bag(unit)
	self._carry_unit = unit or nil

	self:set_carry_speed_modifier()
end

function CopMovement:carrying_bag()
	return self._carry_unit and true or false
end

function UnitNetworkHandler:loot_link(loot_unit, parent_unit, sender)
	if not alive(loot_unit) or not alive(parent_unit) or not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end

	if loot_unit == parent_unit then
		loot_unit:carry_data():unlink()
	else
		loot_unit:carry_data():link_to(parent_unit)
	end
end

function UnitNetworkHandler:sync_carried_bag_unit(ai_unit, carry_unit, sender)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) or not self._verify_sender(sender) then
		return
	end

	if alive(ai_unit) and alive(carry_unit) and ai_unit:movement() and carry_unit:carry_data() then
		ai_unit:movement():set_carrying_bag(carry_unit)
		carry_unit:carry_data():link_to(ai_unit)
	end
end

local function criminal(key,team)
	local u={_key=key}
	local base={_is_team_ai=team,char_tweak=function()return {steal_loot=true}end}
	local move=setmetatable({_unit=u},{__index=CopMovement})
	function move:set_carry_speed_modifier()self.speed_changes=(self.speed_changes or 0)+1 end
	function move:cool()return false end
	function move:downed()return false end
	function move:nav_tracker()return {nav_segment=function()return 1 end}end
	function u:key()return self._key end
	function u:base()return base end
	function u:movement()return move end
	function u:oobb()return {grow=function()end,shrink=function()end,point_inside=function()return true end}end
	function u:sound()return {say=function()shouts=shouts+1 end}end
	return u
end
local function carry()
	local unit={_enabled=true}
	local body={}
	local data=setmetatable({_unit=unit,_link_body=body,_spawn_time=0,_oobb_mod=10},{
		__index=CarryData
	})
	function body:set_keyframed()self.keyframed=true end
	function body:set_dynamic()self.keyframed=false end
	function unit:carry_data()return data end
	function unit:interaction()return nil end
	function unit:set_extension_update_enabled(_,value)self._enabled=value end
	function unit:unlink()self.unlinked=true end
	function data:_remove_body_activation_clbk()end
	function data:_add_body_activation_clbk()end
	function data:_remove_collisions()self.collisions_removed=true end
	function data:_restore_collisions()self.collisions_removed=false end
	function data:_set_expire_enabled(value)self.expiry_enabled=value end
	function data:_update_teleport()self.teleport_calls=(self.teleport_calls or 0)+1;return self.do_teleport end
	function data:_update_expire_t()self.expiry_calls=(self.expiry_calls or 0)+1;return self.do_expiry end
	data._link_obj={visibility=function()return true end,oobb=function()return {center=function()return {}end}end}
	return data,unit
end

local host_bot=criminal(1,true)
local husk_bot=criminal(2,true)
local cop=criminal(3,false)
local human=criminal(4,false)
ai_units[1]={unit=host_bot}

-- Reproduce the original modern host catch before applying the hooks.
local vanilla,vanilla_unit=carry()
vanilla:update(vanilla_unit,0.5,0.1)
eq(vanilla._linked_to,host_bot,"vanilla host bot links bag")
eq(host_bot:movement():carrying_bag(),true,"vanilla host bot carries bag")
eq(shouts,1)
eq(catch_scans,1)
vanilla:unlink()
eq(host_bot:movement():carrying_bag(),false)
packets={}
catch_scans,shouts=0,0

-- Actual require IDs must install these two hooks via the manifest. Read
-- the JSON strings rather than depending on a nonstandard Lua JSON library.
local f=assert(io.open("mod.txt","r"))
local manifest=f:read("*a");f:close()
local function hook_for(id)
	for block in manifest:gmatch("{[^{}]+}")do
		if block:match('"hook_id"%s*:%s*"([^"]+)"')==id then
			return assert(block:match('"script_path"%s*:%s*"([^"]+)"'))
		end
	end
	error("missing hook "..id)
end
local carry_hook=hook_for("lib/units/props/carrydata")
local mov_hook=hook_for("lib/units/enemies/cop/copmovement")
dofile(carry_hook)
dofile(mov_hook)
local link_method,move_method=CarryData.link_to,CopMovement.set_carrying_bag
dofile(carry_hook)
dofile(mov_hook)
eq(CarryData.link_to,link_method,"idempotent carry hook")
eq(CopMovement.set_carrying_bag,move_method,"idempotent movement hook")

-- Same native per-frame update, now no scan/link/voice or carry state.
local bag,bag_unit=carry()
bag:update(bag_unit,0.5,0.1)
eq(catch_scans,0,"no teammate catch scan")
eq(shouts,0,"no fake catch sound")
eq(bag._linked_to,nil)
eq(host_bot:movement():carrying_bag(),false)
eq(CarryData.carry_links[host_bot:key()],nil)
eq(#packets,0)
eq(bag.teleport_calls,1)
eq(bag.expiry_calls,1)
eq(bag_unit._enabled,false)
-- Independent bag update duties still keep the extension active.
local expiring,expiring_unit=carry()
expiring.do_expiry=true
expiring:update(expiring_unit,0.5,0.1)
eq(expiring_unit._enabled,true)
local teleporting,teleporting_unit=carry()
server=false
teleporting.do_teleport=true
teleporting:update(teleporting_unit,0.5,0.1)
eq(teleporting_unit._enabled,true)
eq(teleporting.teleport_calls,1)
eq(teleporting.expiry_calls,nil)
server=true

-- Explicit AI link and SO verification do not acquire bags.
bag:link_to(host_bot)
host_bot:movement():set_carrying_bag(bag_unit)
eq(bag._linked_to,nil)
eq(host_bot:movement():carrying_bag(),false)
bag._steal_SO_data={SO_id="test",pickup_area={nav_segs={[1]=true}}}
eq(bag:clbk_pickup_SO_verification(host_bot),false)
eq(bag:clbk_pickup_SO_verification(husk_bot),false)
eq(bag:clbk_pickup_SO_verification(cop),true,"enemy theft allowed")
bag._steal_SO_data=nil

-- Native network entry points: late-join RPC first writes the movement
-- state, then links the bag; ordinary loot_link only links it.
server=false
UnitNetworkHandler:sync_carried_bag_unit(husk_bot,bag_unit,{})
UnitNetworkHandler:loot_link(bag_unit,husk_bot,{})
eq(husk_bot:movement():carrying_bag(),false)
eq(bag._linked_to,nil)
eq(CarryData.carry_links[husk_bot:key()],nil)
eq(bag._link_body.keyframed,nil)
eq(#packets,0)

-- Enemy loot links and unlinks still execute, including native RPCs.
UnitNetworkHandler:loot_link(bag_unit,cop,{})
eq(bag._linked_to,cop)
eq(cop:movement():carrying_bag(),true)
eq(bag.collisions_removed,true)
eq(bag._link_body.keyframed,true)
UnitNetworkHandler:loot_link(bag_unit,bag_unit,{})
eq(bag._linked_to,nil)
eq(cop:movement():carrying_bag(),false)
eq(bag.collisions_removed,false)
eq(bag._link_body.keyframed,false)
eq(#packets,0)

-- Check preservation of native host link path for a non-teammate
-- and explicit human/non-TeamAI movement setter behavior.
server=true
bag:link_to(cop)
eq(packets[1][1],"loot_link")
bag:unlink()
eq(packets[2][1],"loot_link")
eq(packets[2][2],packets[2][3])
human:movement():set_carrying_bag(bag_unit)
eq(human:movement():carrying_bag(),true)
human:movement():set_carrying_bag(nil)
eq(human:movement():carrying_bag(),false)
-- The nil cleanup path is never blocked for a teammate.
host_bot:movement()._carry_unit=bag_unit
host_bot:movement():set_carrying_bag(nil)
eq(host_bot:movement():carrying_bag(),false)
print("PASS: no teammate bag catches, direct/link RPC or carried-bag RPC; native enemy loot theft and bag update/cleanup preserved")
