-- Regression: native HUDTemp init -> show_carry_bag -> hide_carry_bag path.
-- lua tests/hud_carry_u2.lua (from the repository root)
local function panel(args, parent)
    args = args or {}
    local p = { _w = args.w or (parent and parent:w() or 1280),
        _h = args.h or (parent and parent:h() or 720),
        _x = args.x or 0, _y = args.y or 0, _children = {},
        _name = args.name, _text = args.text, _visible = args.visible ~= false,
        _parent = parent }
    function p:w() return self._w end
    function p:h() return self._h end
    function p:size() return self._w, self._h end
    function p:x() return self._x end
    function p:top() return self._y end
    function p:right() return self._x + self._w end
    function p:bottom() return self._y + self._h end
    function p:center_y() return self._y + self._h / 2 end
    function p:center_x() return self._x + self._w / 2 end
    function p:set_w(w) self._w = w end
    function p:set_h(h) self._h = h end
    function p:set_size(w,h) self._w,self._h = w,h end
    function p:set_position(x,y) self._x,self._y = x,y end
    function p:set_x(x) self._x = x end
    function p:set_top(y) self._y = y end
    function p:set_left(x) self._x = x end
    function p:set_right(x) self._x = x - self._w end
    function p:set_bottom(y) self._y = y - self._h end
    function p:set_center_x(x) self._x = x - self._w / 2 end
    function p:set_center_y(y) self._y = y - self._h / 2 end
    function p:parent() return self._parent end
    function p:child(name) return self._children[name] end
    function p:remove(c) self._children[c._name] = nil end
    function p:panel(params)
        local child = panel(params, self)
        if params.name then self._children[params.name] = child end
        return child
    end
    p.text,p.rect,p.bitmap = p.panel,p.panel,p.panel
    function p:set_text(s) self._text = s end
    function p:text_rect()
        local width=0
        for line in (self._text or ""):gmatch("[^\n]+") do
            local n=0
            for char in line:gmatch("[\1-\127\194-\244][\128-\191]*") do
                n=n+(char=="I" and 5 or (char==" " and 5 or 10))
            end
            width=math.max(width,n)
        end
        return 0,0,width,48
    end
    function p:set_visible(v) self._visible = v end
    function p:set_alpha() end
    function p:stop() end
    function p:animate(fn,...) self._animation = fn; self._animation_args = {...} end
    return p
end

function class() local c = {}; c.__index = c; return c end
Color = setmetatable({white = {},black = {}},{__call=function() return {} end})
utf8 = {to_upper=string.upper}
managers = {hud={teampanels_height=function() return 100 end},
    localization={text=function(_,id) return id == "hud_carrying" and "Carrying:" or id end,
        btn_macro=function() return "G" end},
    experience={cash_string=function(_,v) return tostring(v) end}}
tweak_data = {carry={money={name_id="Money"},acid={name_id="HYDROGEN CHLORIDE"},long={name_id="ДРАГОЦЕННЫЕ МЕТАЛЛЫ"}},player={movement_state={stamina={MIN_STAMINA_THRESHOLD=2}}}}
function callback(_,o,k) return function(...) return o[k](o,...) end end
function HUDBGBox_create(p,args)
    local b=p:panel(args); b:rect({name="bg"}); return b
end
function wait() end
function HUDBGBox_animate_open_center() end
function HUDBGBox_animate_close_left() end
math.lerp=function(a,b,t) return a+(b-a)*t end

-- Optional: pass the pinned native 250.1 HUDTemp source as arg[1].
-- The fallback reconstructs the native geometry and animation contract.
if arg and arg[1] then
    dofile(arg[1])
else
    HUDTemp=class()
    function HUDTemp:_bag_panel_bottom() return self._temp_panel:h()-managers.hud:teampanels_height() end
    function HUDTemp:init(hud)
        self._temp_panel=hud.panel:panel({name="temp_panel"})
        self._temp_panel:text({name="throw_instruction",w=300,h=40,visible=false})
        local bag=self._temp_panel:panel({name="bag_panel",visible=false})
        self._bg_box=HUDBGBox_create(bag,{w=204,h=56})
        bag:set_size(self._bg_box:size())
        self._bg_box:text({name="bag_text",x=8,y=2})
        bag:text({name="bag_text",visible=false,w=204,h=56,y=4})
        self._bag_panel_w,self._bag_panel_h=bag:size()
        self._stamina_panel=self._temp_panel:panel({name="stamina_panel",w=16,h=128})
    end
    function HUDTemp:show_carry_bag(id,value)
        local bag=self._temp_panel:child("bag_panel")
        self._bg_box:child("bag_text"):set_text("CARRYING:\n"..string.upper(tweak_data.carry[id].name_id))
        self._bg_box:set_w(self._bag_panel_w)
        self._bg_box:set_position(0,0)
        bag:set_visible(true)
        bag:animate(callback(self,self,"_animate_show_bag_panel"))
    end
    function HUDTemp:_animate_show_bag_panel(bag)
        self._bg_box:animate(function() end,nil,self._bag_panel_w)
        bag:set_size(self._bag_panel_w,self._bag_panel_h)
        bag:set_right(self._temp_panel:w())
        bag:set_bottom(self:_bag_panel_bottom())
        self._temp_panel:child("throw_instruction"):set_visible(true)
    end
    function HUDTemp:hide_carry_bag()
        self._temp_panel:child("throw_instruction"):set_visible(false)
    end
end

local root = (arg and arg[0] or "tests/hud_carry_u2.lua"):match("^(.*)tests[/\\]")
dofile((root or "").."hooks/hud_u2/hudtemp.lua")
local hud=setmetatable({},HUDTemp)
hud:init({panel=panel()})
local bag=hud._temp_panel:child("bag_panel")
local instruction=hud._temp_panel:child("throw_instruction")
assert(hud._bag_panel_w==142 and hud._bag_panel_h==56)
assert(hud._bg_box:w()==142 and hud._bg_box:h()==56)
assert(bag:w()==142 and bag:h()==56 and bag:right()==1280 and bag:bottom()==620)
assert(bag:child("bag_text"):w()==142 and bag:child("bag_text"):top()==4)
assert(hud._bg_box:child("bag_text"):w()==126 and hud._bg_box:child("bag_text"):x()==8 and hud._bg_box:child("bag_text"):top()==2)
assert(instruction:right()==1280 and instruction:bottom()==564)
assert(hud._stamina_panel:w()==16 and hud._stamina_panel:h()==128)
local previous_width
for _,id in ipairs({"money","acid","money","long","acid","money"}) do
    hud:show_carry_bag(id,100)
    local label=hud._bg_box:child("bag_text")
    local _,_,textw=label:text_rect()
    local expected=math.max(142,math.ceil(textw+16))
    assert(bag._visible and hud._bg_box:w()==expected)
    assert(hud._bag_panel_w==expected and label:w()==expected-16)
    assert(label._text=="CARRYING:\n"..string.upper(tweak_data.carry[id].name_id))
    if id=="money" then assert(expected==142) else assert(expected>142) end
    local co=coroutine.create(bag._animation)
    assert(coroutine.resume(co,bag))
    while coroutine.status(co)~="dead" do assert(coroutine.resume(co,0.25)) end
    assert(bag:w()==expected and bag:h()==56 and bag:right()==1280 and bag:bottom()==620)
    assert(hud._bg_box._animation_args[2]==expected)
    assert(instruction._visible and instruction:right()==bag:right() and instruction:bottom()==bag:top())
    hud:hide_carry_bag()
    assert(not instruction._visible)
    previous_width=expected
end
assert(previous_width==142)
print("U2 carry frame: passed dynamic short/long/localized widths, shrink, animation and right-bottom anchors")
