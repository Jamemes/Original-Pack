-- Fixed four-direction HUD hit feedback from Update 2.
-- Current game assets still expose guis/textures/pd2/hitdirection.
local native_init = HUDHitDirection.init
local native_direction = HUDHitDirection.on_hit_direction
function HUDHitDirection:init(hud)
    native_init(self,hud)
    if _G.IS_VR then return end
    local parent = self._hit_direction_panel
    if not alive(parent) then return end
    local panel = parent:panel({name="u2_hit_direction", visible=true,w=256,h=256,halign="center",valign="center"})
    self._u2_hit_panel = panel
    panel:set_center(parent:w()/2,parent:h()/2)
    local function make(name,rotation)
        return panel:bitmap({name=name,rotation=rotation,visible=true,texture="guis/textures/pd2/hitdirection",color=Color.white,blend_mode="add",alpha=0,halign="right"})
    end
    local right=make("right",0)
    right:set_right(panel:w())
    local width=right:texture_width()
    make("left",180):set_left(0)
    local up=make("up",-90)
    up:set_top(-width*1.5); up:set_center_x(panel:w()/2)
    local down=make("down",90)
    down:set_y(width*1.5); down:set_center_x(panel:w()/2)
end

function HUDHitDirection:_u2_animate_hit(direction)
    direction:set_alpha(1)
    local remaining, red = 0.6, 0.4
    while remaining > 0 and alive(direction) do
        local dt=coroutine.yield()
        remaining=math.max(0,remaining-dt)
        red=math.clamp(red-dt,0,1)
        if alive(direction) then
            direction:set_color(Color(1,red/0.4,red/0.4))
            direction:set_alpha(remaining/0.6)
        end
    end
    if alive(direction) then direction:set_alpha(0) end
end

function HUDHitDirection:on_hit_direction(origin,damage_type,fixed_angle)
    local panel=self._u2_hit_panel
    local direction=type(origin)=="string" and origin
    -- 250.1 sends its fall damage as an explicit downward vector/angle.
    if not direction and fixed_angle==0 and origin and origin.z==-1 and origin.x==0 and origin.y==0 then
        direction="down"
    end
    if direction and alive(panel) then
        local sprite=panel:child(direction)
        if alive(sprite) then
            sprite:stop()
            sprite:set_color(Color.white)
            sprite:animate(callback(self,self,"_u2_animate_hit"))
        end
        return
    end
    if type(origin)~="string" then
        return native_direction(self,origin,damage_type,fixed_angle)
    end
end
