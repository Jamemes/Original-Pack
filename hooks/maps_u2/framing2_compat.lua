-- Only two unit-name changes verified by matching historical and current
-- Watchdogs stage 2 data. Preserve all original Framing Frame transforms.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local M={}
local wall="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_4x2_indoor_wall"
local pole="units/world/props/desert/des_prop_str_electric_pole/des_prop_str_electric_pole"
local stairs="units/payday2/architecture/sub/sub_int_platform_stairs_04/sub_int_platform_stairs_04"
local replacements={
    [wall]=wall.." ", -- exact current resource path ends in a space
    [pole]="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_electric_pole"
}
local stair_ids={[102526]=true,[102553]=true,[102555]=true,[102556]=true}
local function has(name)
    return DB:has(Idstring("unit"),Idstring(name)) or PackageManager:has(Idstring("unit"),Idstring(name))
end
local function note(s) if log then log("[Original Pack U2 maps] FRAMING2 "..s) end end
local function ref(value,seen)
    if type(value)=="table" then
        if seen[value] then return false end
        seen[value]=true
        for _,v in pairs(value) do if ref(v,seen) then return true end end
    elseif type(value)=="number" then return stair_ids[value] or false
    elseif type(value)=="string" then return value==stairs or stair_ids[tonumber(value) or 0] or false end
    return false
end
function M.adapt(map)
    local records={}
    for name,meta in pairs(map["continents.continents"]) do
        if type(meta)=="table" and not meta.editor_only then
            local layer=map[name.."/"..name..".continent"]
            for _,kind in ipairs({"statics","dynamics","wires"}) do
                for _,r in ipairs(layer[kind] or {}) do
                    records[#records+1]={layer=layer,kind=kind,u=r.unit_data,r=r}
                end
            end
        end
    end
    local dep=map.dependencies
    for old,new in pairs(replacements) do
        if dep[old] and not has(old) and has(new) then
            local count=0
            for _,r in ipairs(records) do
                if r.u.name==old then r.u.name=new;count=count+1 end
            end
            dep[old]=nil;dep[new]=true
            note("native alias "..old.." -> "..new.." / placements "..count)
        end
    end
    -- Four scenery stair pieces are at x=-17125/-16325. U2 navigation
    -- starts at x=-4025 (25-unit room grid); these are >120m outside it.
    -- Keep the actual stairs when installed, never remove any other type.
    if dep[stairs] and not has(stairs) then
        local count,allowed=0,true
        for _,r in ipairs(records) do
            local u=r.u
            if u.name==stairs then
                count=count+1
                if r.kind~="statics" or not stair_ids[u.unit_id] or not u.position or u.position.x>-16000
                    or u.delayed_load or u.triggers or u.lights or u.projection_light or u.editable_gui then allowed=false end
            elseif ref(u.triggers,{}) then allowed=false end
        end
        for file,data in pairs(map) do
            if type(file)=="string" and file:match("%.mission$") and ref(data,{}) then
                -- The U2 file has no mission element referring to these
                -- four unit IDs. Do not ignore a new required reference.
                allowed=false
            end
        end
        if ref(map["world.world"].wires,{}) then allowed=false end
        local nav=map["nav_manager_data.nav_data"]
        if not nav or not nav.room_borders_x_neg then allowed=false
        else for _,x in ipairs(nav.room_borders_x_neg) do if x*25 < -4025 then allowed=false end end end
        if allowed and count==4 then
            local layer=map["world/world.continent"]
            local kept={}
            for _,r in ipairs(layer.statics) do
                if r.unit_data.name~=stairs then kept[#kept+1]=r end
            end
            layer.statics=kept;dep[stairs]=nil
            note("optional distant backdrop stairs unavailable 4 (no mission links; original asset still needed)")
        end
    end
end
OriginalPackU2Maps.framing2_compat=M
