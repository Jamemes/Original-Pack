-- Run from the project directory: lua tests/update2_firemode.lua
local expected = {
    ak5 = "auto",
    ak74 = "auto",
    akm = "auto",
    akmsu = "auto",
    amcar = "auto",
    aug = "auto",
    b92fs = "single",
    colt_1911 = "single",
    deagle = "single",
    g36 = "auto",
    glock_17 = "single",
    glock_18c = "auto",
    huntsman = "single",
    m16 = "auto",
    mac10 = "auto",
    mp9 = "auto",
    new_m14 = "single",
    new_m4 = "auto",
    new_mp5 = "auto",
    new_raging_bull = "single",
    olympic = "auto",
    p90 = "auto",
    r870 = "single",
    saiga = "auto",
    saw = "auto",
    serbu = "single",
}
Idstring = function(s) return s end
Hooks = {PostHook=function(_, class, name, id, callback)
    local old = assert(class[name], name)
    class[name] = function(self, ...)
        old(self, ...)
        callback(self, ...)
    end
end}
local vanilla_toggles = 0
NewRaycastWeaponBase = {
    init = function(self) self._fire_mode = "burst" end,
    _update_stats_values = function(self)
        self._locked_fire_mode = "single"
        self._fire_mode = self._locked_fire_mode
        self._recorded_fire_modes = {any = "burst"}
        self._toggable_fire_modes = {"auto","single"}
    end,
    _get_spread = function() return 42 end,
    weapon_range = function() return 20000 end,
    weapon_tweak_data = function(self) return self.data end,
    fire_mode = function(self) return self._fire_mode end,
    can_toggle_firemode = function() return true end,
    toggle_firemode = function(self) vanilla_toggles = vanilla_toggles+1; self._fire_mode = "burst"; return true end,
    record_fire_mode = function(self) self._recorded_fire_modes = {any = true} end,
    get_recorded_fire_mode = function() return "burst" end
}
PlayerStandard = {
    _start_action_interact = function() end,
    _interupt_action_interact = function() end,
    _end_action_interact = function() end,
    _check_action_weapon_firemode = function() error("Vanilla fire-mode input should never be invoked") end
}
dofile("lib/units/weapons/update2_raycast_stats.lua")
dofile("hooks/visibility/interaction.lua")
local count=0
for id, mode in pairs(expected) do
    local gun=setmetatable({data={FIRE_MODE=mode,_u2_legacy_weapon_balance=true}}, {__index=NewRaycastWeaponBase})
    gun:init()
    assert(gun._fire_mode==mode and gun._locked_fire_mode==mode,id)
    gun:_update_stats_values()
    assert(gun._fire_mode==mode and gun._locked_fire_mode==mode and gun._toggable_fire_modes==nil,id)
    assert(gun:can_toggle_firemode()==false and gun:toggle_firemode()==false,id)
    gun._fire_mode="volley"; gun._locked_fire_mode="burst"
    assert(gun:fire_mode()==mode and gun._fire_mode==mode,id)
    gun:record_fire_mode()
    assert(gun._recorded_fire_modes==nil and gun:get_recorded_fire_mode(id)==mode,id)
    count=count+1
end
assert(count==26 and vanilla_toggles==0)
assert(PlayerStandard:_check_action_weapon_firemode(0,{btn_weapon_firemode_press=true})==false)
local modern=setmetatable({data={FIRE_MODE="auto"}},{__index=NewRaycastWeaponBase})
modern:init(); assert(modern:can_toggle_firemode()==true and modern:toggle_firemode()==true and modern:fire_mode()=="burst")
assert(vanilla_toggles==1)
print("PASS: 26 U2 modes fixed, input blocked, forced/cached modes reset, modern-only hidden weapon delegates")
