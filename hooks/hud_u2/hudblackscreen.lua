-- Update 2's black pre-mission intro. Keep the modern panel layer, fade
-- callbacks and streaming/peer readiness gating; only restore its presentation.
local native_init = HUDBlackScreen.init
local native_job_data = HUDBlackScreen._set_job_data
local native_loading = HUDBlackScreen.set_loading_text_status
-- Convert the supplied white 64x64 DXT5 skull's alpha plane into a small
-- set of GUI triangle lists once. No DB entry, texture request, or cache
-- lifetime is involved when the next job panel is constructed.
local skull_file = ModPath .. "assets/guis/textures/pd2/originalpack_u2_blackscreen_risk.texture"
local function load_skull()
    local f = assert(io.open(skull_file, "rb"))
    local d = f:read("*a")
    f:close()
    assert(#d==4224 and d:sub(1,4)=="DDS " and d:sub(85,88)=="DXT5")
    local rows, groups = {}, {}
    for y=0,63 do rows[y]={} end
    for block=0,255 do
        local offset=129+16*block
        local a,b=d:byte(offset,offset+1)
        local palette = {[0]=a, b}
        local steps = a>b and 7 or 5
        for j=1,steps-1 do palette[j+1]=((steps-j)*a+j*b)/steps end
        if steps==5 then palette[6],palette[7]=0,255 end
        local codes=0
        for k=7,2,-1 do codes=codes*256+d:byte(offset+k) end
        for i=0,15 do
            local x,y=block%16*4+i%4,math.floor(block/16)*4+math.floor(i/4)
            rows[y][x]=math.floor(palette[codes%8]/17+0.5)
            codes=math.floor(codes/8)
        end
    end
    for y=0,63 do
        local x=0
        while x<64 do
            local a=rows[y][x]
            local stop=x+1
            while rows[y][stop]==a do stop=stop+1 end
            if a>0 then
                local list=groups[a] or {}
                groups[a]=list
                local tl,bl=Vector3(x,y,0),Vector3(x,y+1,0)
                local tr,br=Vector3(stop,y,0),Vector3(stop,y+1,0)
                local n=#list
                list[n+1],list[n+2],list[n+3]=tl,bl,tr
                list[n+4],list[n+5],list[n+6]=tr,bl,br
            end
            x=stop
        end
    end
    assert(groups[15] and #groups[15]>0)
    return groups
end
local skull_groups
local function draw_skull(parent,x,size)
    local cell=parent:panel({x=x,y=0,w=size,h=size})
    local ok=pcall(function()
        skull_groups=skull_groups or load_skull()
        for alpha,triangles in pairs(skull_groups) do
            cell:polygon({triangles=triangles,alpha=alpha/15,w=size,h=size,
                color=tweak_data.screen_colors.risk})
        end
    end)
    if not ok then
        parent:remove(cell)
        parent:bitmap({texture="guis/textures/pd2/hud_difficultymarkers_2",
            texture_rect={0,0,30,30},color=tweak_data.screen_colors.risk,x=x,y=0,w=size,h=size})
    end
    return ok
end
local function classic()
    return not _G.IS_VR and not (managers.crime_spree and managers.crime_spree:is_active())
end

function HUDBlackScreen:init(hud)
    native_init(self, hud)
    if classic() then
        self._blackscreen_panel:child("skip_text"):set_text(utf8.to_upper(managers.localization:text("hud_skip_blackscreen", {
            BTN_ACCEPT = managers.localization:btn_macro("continue")
        })))
    end
end

function HUDBlackScreen:_set_job_data()
    if not classic() then
        return native_job_data(self)
    end
    local parent = self._blackscreen_panel
    local previous = parent:child("job_panel")
    if previous then
        parent:remove(previous)
    end
    if not managers.job:has_active_job() then
        return
    end
    local job_panel = parent:panel({
        visible = true, name = "job_panel", y = 0,
        valign = "grow", halign = "grow", layer = 1
    })
    local settings = Global and Global.game_settings
    local rank = settings and settings.difficulty
    local stars = ({normal=0, hard=1, overkill=2, overkill_145=3})[rank]
        or managers.job:current_difficulty_stars() or 0
    if stars > 0 then
        local size=64
        local risk_panel=job_panel:panel({w=stars*size,h=size})
        local direct=true
        for i=1,stars do direct=draw_skull(risk_panel,(i-1)*size,size) and direct end
        if log then log("[Original Pack 0.1.39] intro skulls="..stars.." source="..(direct and "U2" or "atlas")) end
        risk_panel:set_center(job_panel:w() / 2, job_panel:h() / 2)
        risk_panel:set_position(math.round(risk_panel:x()), math.round(risk_panel:y()))
        local risk_text = job_panel:text({
            text = managers.localization:to_upper_text((tweak_data.difficulty_name_ids or {})[rank] or tweak_data.difficulty_name_id),
            font = tweak_data.menu.pd2_large_font,
            font_size = tweak_data.menu.pd2_small_large_size,
            align = "center", vertical = "bottom",
            color = tweak_data.screen_colors.risk
        })
        risk_text:set_bottom(risk_panel:top())
        risk_text:set_center_x(risk_panel:center_x())
    end
end

function HUDBlackScreen:set_loading_text_status(status)
    if not classic() then
        return native_loading(self, status)
    end
    -- Suppress late-era loading percentages/peer names on this old screen.
    -- Keep the host's continue prompt gated on native streaming readiness.
    self._blackscreen_panel:child("loading_text"):set_visible(false)
    self._blackscreen_panel:child("skip_text"):set_visible(Network:is_server() and (not status or status == "allow_skip"))
end
