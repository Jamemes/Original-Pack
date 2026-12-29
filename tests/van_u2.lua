-- Standalone regression using the exact 250.1 van defaults and native
-- selection/application entry points with mocked engine objects.
-- Run from Original Pack root: texlua tests/van_u2.lua

function class(super)
    local c = {super = super}
    c.__index = c
    setmetatable(c, {__index = super})
    function c:new(...)
        local obj = setmetatable({}, self)
        if obj.init then obj:init(...) end
        return obj
    end
    return c
end
function Idstring(s) return s end
local host, unlocked = true, true
Network = {is_server=function() return host end}
Global = {blackmarket_manager={}}
managers = {dlc={is_dlc_unlocked=function(_, dlc)
    assert(dlc == "overkill_pack")
    return unlocked
end}}

BlackMarketManager = class()
function BlackMarketManager:equipped_van_skin()
	if Global.blackmarket_manager.equipped_van_skin then
		return Global.blackmarket_manager.equipped_van_skin
	else
		return managers.dlc:is_dlc_unlocked("overkill_pack") and "overkill" or tweak_data.van.default_skin_id
	end
end

function BlackMarketManager:equip_van_skin(van_skin)
	local van_tweak = tweak_data.van.skins[van_skin]

	if not van_skin or not van_tweak or van_tweak.dlc and not managers.dlc:is_dlc_unlocked(van_tweak.dlc) then
		return false
	end

	Global.blackmarket_manager.equipped_van_skin = van_skin

	return true
end


VanSkinsTweakData = VanSkinsTweakData or class()

function VanSkinsTweakData:init(tweak_data)
	self.skins = {}
	self.default_skin_id = "default"
	self.skins.default = {}
	self.skins.default.dlc = nil
	self.skins.default.sequence_name = "mat_normal"
	self.skins.overkill = {}
	self.skins.overkill.dlc = "overkill_pack"
	self.skins.overkill.sequence_name = "mat_overkill"
	self.skins.brown = {}
	self.skins.brown.dlc = nil
	self.skins.brown.sequence_name = "mat_chill_brown"
	self.skins.green = {}
	self.skins.green.dlc = nil
	self.skins.green.sequence_name = "mat_chill_green"
	self.skins.grey = {}
	self.skins.grey.dlc = nil
	self.skins.grey.sequence_name = "mat_chill_grey"
	self.skins.red = {}
	self.skins.red.dlc = nil
	self.skins.red.sequence_name = "mat_chill_red"
	self.skins.white = {}
	self.skins.white.dlc = nil
	self.skins.white.sequence_name = "mat_chill_white"
	self.skins.yellow = {}
	self.skins.yellow.dlc = nil
	self.skins.yellow.sequence_name = "mat_chill_yellow"
	self.skins.icecream = {}
	self.skins.icecream.dlc = nil
	self.skins.icecream.sequence_name = "mat_chill_icecream"
	self.skins.spooky = {}
	self.skins.spooky.dlc = nil
	self.skins.spooky.sequence_name = "mat_chill_halloween"
end

tweak_data = {van = VanSkinsTweakData:new()}
assert(tweak_data.van.default_skin_id == "default")
assert(tweak_data.van.skins.default.sequence_name == "mat_normal")

VanSkinExt = VanSkinExt or class()

function VanSkinExt:init(unit)
	self._unit = unit

	unit:set_extension_update_enabled(Idstring("van_skin"), false)
	self:apply_skin()
end

function VanSkinExt:apply_skin(skin_id)
	skin_id = skin_id or managers.blackmarket:equipped_van_skin() or tweak_data.van.default_skin_id

	if Network:is_server() and self._unit:damage() and skin_id then
		local van_data = tweak_data.van.skins[skin_id]

		if not van_data then
			return
		end

		if van_data.dlc and not managers.dlc:is_dlc_unlocked(van_data.dlc) then
			skin_id = tweak_data.van.default_skin_id
			van_data = tweak_data.van.skins[skin_id]
		end

		if self._unit:damage():has_sequence(van_data.sequence_name) then
			self._unit:damage():run_sequence_simple(van_data.sequence_name)
		end
	end
end

local links = 0
ElementChangeVanSkin = class({on_executed=function(_, instigator)
    assert(instigator == "instigator")
    links = links + 1
end})
function ElementChangeVanSkin:on_executed(instigator)
	if not self._values.enabled or not self._values.target_skin then
		return
	end

	local van_data = tweak_data.van.skins[self._values.target_skin]

	if Network:is_server() and van_data.dlc and not managers.dlc:is_dlc_unlocked(van_data.dlc) then
		return
	end

	if Network:is_server() then
		managers.blackmarket:equip_van_skin(self._values.target_skin)
	end

	for i, unit in pairs(self._units) do
		if unit:damage() and unit:damage():has_sequence(van_data.sequence_name) then
			unit:damage():run_sequence_simple(van_data.sequence_name)
		end
	end

	ElementChangeVanSkin.super.on_executed(self, instigator)
end

function ElementChangeVanSkin:client_on_executed(...)
	self:on_executed(...)
end


managers.blackmarket = BlackMarketManager:new()
-- Demonstrate why the modern manager has to be pinned: DLC auto selection and
-- saved custom skin would otherwise override the original regular material.
assert(managers.blackmarket:equipped_van_skin() == "overkill")
assert(managers.blackmarket:equip_van_skin("red"))
assert(managers.blackmarket:equipped_van_skin() == "red")

dofile("hooks/van_u2/blackmarket.lua")
dofile("hooks/van_u2/vanskinext.lua")
dofile("hooks/van_u2/elementchangevanskin.lua")

local bm = managers.blackmarket
assert(bm:equipped_van_skin() == "default")
assert(Global.blackmarket_manager.equipped_van_skin == "red") -- read does not mutate previous data
assert(not bm:equip_van_skin("overkill"))
assert(not bm:equip_van_skin("green"))
assert(not bm:equip_van_skin(nil))
assert(bm:equip_van_skin("default"))
assert(Global.blackmarket_manager.equipped_van_skin == "default")
Global.blackmarket_manager.equipped_van_skin = nil
unlocked = false
assert(bm:equipped_van_skin() == "default")
unlocked = true
assert(bm:equipped_van_skin() == "default")

local function vehicle(sequences)
    local calls = {}
    local damage = {
        has_sequence = function(_, name) return sequences[name] end,
        run_sequence_simple = function(_, name)
            assert(sequences[name], "attempt to run unverified sequence")
            table.insert(calls, name)
        end
    }
    return {
        damage = function() return damage end,
        set_extension_update_enabled = function(_, name, enabled)
            assert(name == "van_skin" and enabled == false)
        end
    }, calls
end

-- Host spawn and explicit customization calls both use the existing default.
Global.blackmarket_manager.equipped_van_skin = "yellow"
local van, calls = vehicle({mat_normal=true, mat_chill_red=true})
local ext = VanSkinExt:new(van)
assert(#calls == 1 and calls[1] == "mat_normal")
ext:apply_skin("red")
assert(#calls == 2 and calls[2] == "mat_normal")
local missing_van, missing_calls = vehicle({mat_chill_red=true})
VanSkinExt:new(missing_van)
assert(#missing_calls == 0, "must not invent a default material for a different unit")
host = false
local client_van, client_calls = vehicle({mat_normal=true, mat_chill_red=true})
local client_ext = VanSkinExt:new(client_van)
client_ext:apply_skin("red")
assert(#client_calls == 0, "native VanSkinExt is host-authoritative")
host = true

-- Dedicated mission customization applies directly, unlike VanSkinExt. A
-- regular van stays default but a different scripted unit keeps its authored
-- sequence when it lacks the native regular van material.
local scripted, scripted_calls = vehicle({mat_chill_red=true})
local no_material, no_material_calls = vehicle({})
local element = setmetatable({
    _values = {enabled=true, target_skin="red"},
    _units = {van, scripted, no_material}
}, ElementChangeVanSkin)
element:on_executed("instigator")
assert(#calls == 3 and calls[3] == "mat_normal")
assert(#scripted_calls == 1 and scripted_calls[1] == "mat_chill_red")
assert(#no_material_calls == 0)
assert(Global.blackmarket_manager.equipped_van_skin == "default" and links == 1)
assert(element._values.target_skin == "red", "do not mutate authored mission data")

-- Native client_on_executed dispatch invokes the override too without writing
-- the client's equipped cosmetic.
host = false
Global.blackmarket_manager.equipped_van_skin = "yellow"
element._units = {client_van}
element:client_on_executed("instigator")
assert(#client_calls == 1 and client_calls[1] == "mat_normal")
assert(Global.blackmarket_manager.equipped_van_skin == "yellow" and links == 2)

-- Preserve original enabled/target and host DLC gating.
host = true
element._values.enabled = false
element:on_executed("instigator")
assert(links == 2 and #client_calls == 1)
element._values.enabled = true
element._values.target_skin = nil
element:on_executed("instigator")
assert(links == 2)
element._values.target_skin = "overkill"
unlocked = false
element:on_executed("instigator")
assert(links == 2 and #client_calls == 1)
unlocked = true
element:on_executed("instigator")
assert(links == 3 and #client_calls == 2 and client_calls[2] == "mat_normal")
assert(bm:equipped_van_skin() == "default")

print("PASS U2 default van, stale saved selection, DLC auto-selection, host/client, mission chain and custom vehicle fallback")
