-- Standalone U2 assault/hostage corner regression; run from repository root.
-- The fake native entry points retain the relevant 250.1 call order.
function alive(x) return x ~= nil and not x.destroyed end
function callback(object, instance, name, ...)
    local args = {...}
    return function(panel)
        return instance[name](object, args[1], panel)
    end
end
local function widget(w,h)
    local p={width=w,height=h,px=0,py=0,visible=true,children={}}
    function p:w() return self.width end
    function p:h() return self.height end
    function p:left() return self.px end
    function p:set_y(y) self.py=y end
    function p:set_right(r) self.px=r-self.width end
    function p:set_center_y(y) self.cy=y end
    function p:child(name) return self.children[name] end
    function p:stop() self.animation=nil end
    function p:animate(fn) self.animation=fn; self.animation_count=(self.animation_count or 0)+1 end
    function p:show() self.visible=true end
    function p:hide() self.visible=false end
    return p
end
HUDAssaultCorner={}
function HUDAssaultCorner:init(hud,full_hud,tweak)
    self._hud_panel=hud.panel
    local hostages=widget(70,38)
    self._hud_panel.children.hostages_panel=hostages
    local box=widget(38,38)
    local icon=widget(32,32)
    box:set_right(43)
    icon:set_right(75)
    hostages.children.hostages_icon=icon
    self._hostages_bg_box=box
    if tweak.no_hostages then hostages:hide() end
    self._assault_color="normal"
    self._vip_assault_color="vip"
    self._assault_mode="normal"
end
function HUDAssaultCorner:_update_assault_hud_color(col) self.color=col end
function HUDAssaultCorner:set_assault_wave_number(n) self.wave_number=n end
function HUDAssaultCorner:start_assault_callback()
    assert(not self._hud_panel:child("hostages_panel").visible)
    self.starts=(self.starts or 0)+1
    self._assault=true
end
function HUDAssaultCorner:sync_start_assault(n)
    if self._point_of_no_return or self._casing then return end
    local color=self._assault_mode=="phalanx" and self._vip_assault_color or self._assault_color
    self:_update_assault_hud_color(color)
    self:set_assault_wave_number(n)
    self._start_assault_after_hostage_offset=true
    self:_set_hostage_offseted(true)
end
function HUDAssaultCorner:sync_end_assault()
    if not self._assault then self._start_assault_after_hostage_offset=nil; return end
    self._assault=false
    self._remove_hostage_offset=true
    self._start_assault_after_hostage_offset=nil
end
function HUDAssaultCorner:_offset_hostage(offset,panel)
    panel:set_y(offset and 46 or 0)
    if self._start_assault_after_hostage_offset then
        self._start_assault_after_hostage_offset=nil
        self:start_assault_callback()
    end
end
function HUDAssaultCorner:show_noreturn()
    self:sync_end_assault()
    self._hud_panel:child("hostages_panel"):hide()
    self._point_of_no_return=true
end
function HUDAssaultCorner:hide_noreturn()
    self._point_of_no_return=false
    self:_show_hostages()
end

dofile("hooks/hud_u2/hudassaultcorner.lua")
local function create(no_hostages, waves)
    local root=widget(1200,800)
    if waves then root.children.wave_panel=widget(145,38) end
    local hud=setmetatable({},{__index=HUDAssaultCorner})
    hud:init({panel=root},{panel=root},{no_hostages=no_hostages})
    return hud,root:child("hostages_panel"), root:child("wave_panel")
end
local hud,hostages,waves=create(false,true)
assert(hostages.py==0 and hostages.visible)
assert(hud._hostages_bg_box:left()==32)
assert(hostages:child("hostages_icon").px==0)
hud:sync_start_assault(2)
assert(hostages.py==0 and not hostages.visible and not hostages.animation)
assert(hud._assault and hud.starts==1 and hud.wave_number==2 and hud.color=="normal")
assert(not hud._start_assault_after_hostage_offset)
waves.animation(waves)
assert(waves.py==46 and hud.starts==1)
hud:_show_hostages()
assert(not hostages.visible)
hud:sync_end_assault()
-- U37+ native hiding-icon coroutine requests offset reset just before
-- completion; only its final _show_hostages call may reveal the count.
hud:_set_hostage_offseted(false)
assert(hostages.py==0 and not hostages.visible)
waves.animation(waves)
assert(waves.py==0)
hud:_show_hostages()
assert(hostages.visible)

hud:sync_start_assault(3)
hud:show_noreturn()
hud:_set_hostage_offseted(false)
hud:_show_hostages()
assert(not hostages.visible)
hud:hide_noreturn()
assert(hostages.visible)
hud._casing=true
hud:sync_start_assault(4)
hud:_show_hostages()
assert(not hostages.visible and hud.starts==2)
hud._casing=false
hud:_show_hostages()
assert(hostages.visible)

local no,hidden=create(true,false)
no:_show_hostages()
assert(not hidden.visible)
no:sync_start_assault(1)
no:sync_end_assault()
no:_set_hostage_offseted(false)
no:_show_hostages()
assert(not hidden.visible and hidden.py==0)
local standard,counter=create(false,false)
standard:sync_start_assault(1)
assert(standard._assault and standard.starts==1 and not counter.visible)
print("PASS: U2 hostage upper-right ordering, assault hide/restore, native start timing, wave/casing/no-return and no-hostages modes")
