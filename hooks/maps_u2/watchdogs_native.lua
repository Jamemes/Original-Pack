-- Watchdogs U2: use original placements and scripts while retaining Diesel 3
-- world, portal shapes, sky/dome, and projection data for unchanged placements.
-- Modern day/night, collision and construction-only layers are not spawned.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local R={}
local layouts={
    [1]={world={3134,3208},day_only={0,9},night_only={0,32},collision={0,3}},
    [2]={world={3128,3190},pc_only={170,170},day_only={0,1},night_only={0,43}}
}
R.days={watchdogs_1=1,watchdogs_1_night=1,watchdogs_2=2,watchdogs_2_day=2}
local fields={"disable_shadows","hide_on_projection_light","disable_on_ai_graph",
    "lights","projection_light","projection_lights","projection_textures"}
local pole="units/world/props/desert/des_prop_str_electric_pole/des_prop_str_electric_pole"
local pole_new="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_electric_pole"
local wall="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_4x2_indoor_wall"
local cone="units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks"
local cone_new="units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks_blue_small"
local civ="units/characters/civilians/casual_male_2/casual_male_2"
local civ_new="units/payday2/characters/civ_male_casual_2/civ_male_casual_2"
local shield="units/characters/enemies/shield/shield"
local shield_new="units/payday2/characters/ene_shield_2/ene_shield_2"
local replacements={[pole]=pole_new,[wall]=wall.." ",[cone]=cone_new}
-- These day/night lights were moved to later continents and given new IDs,
-- occasionally reusing their former IDs for unrelated modern script elements.
local light_alias={
    [1]={[101336]=400002,[101262]=400006,[101162]=400003,[102002]=400007,
        [101164]=400000,[100522]=400008,[102597]=400004,[100450]=400005,[101165]=400001},
    [2]={[100490]=500010,[101566]=500040,[101568]=500031,[101570]=500027,
        [101664]=500022,[102475]=500018,[103655]=500006,[103668]=500007,[103669]=500008}
}
local function copy(t)local o={} for k,v in pairs(t or {}) do o[k]=v end return o end
local function close(a,b,e)
    return a and b and math.abs(a.x-b.x)<=e and math.abs(a.y-b.y)<=e and math.abs(a.z-b.z)<=e
end
local function rot_close(a,b)
    if not (a and b) then return a==b end
    if type(a)=="table" and type(b)=="table" and #a==4 and #b==4 then
        local dot=0;for i=1,4 do dot=dot+a[i]*b[i] end
        return math.abs(dot)>0.99999
    end
    return close(a:x(),b:x(),0.0001) and close(a:y(),b:y(),0.0001) and close(a:z(),b:z(),0.0001)
end
local function same(u,v)
    return u.name==v.name and close(u.position,v.position,0.05) and rot_close(u.rotation,v.rotation)
end
local function no_other(layer)
    return not(next(layer.dynamics or {}) or next(layer.wires or {}) or next(layer.instances or {}))
end
local function db_has(name)
    return DB:has(Idstring("unit"),Idstring(name)) or PackageManager:has(Idstring("unit"),Idstring(name))
end
local function clear_projection(u)
    u.projection_light=nil;u.projection_lights=nil;u.projection_textures=nil
end
local function copy_render(u,v)
    for _,k in ipairs(fields) do u[k]=v[k] end
end

function R.adapt(world,map,level)
    local day=R.days[level];local expected=layouts[day]
    local native=world._continent_definitions or {}
    local old_world=map["world.world"]
    if not expected or not world._definition or not world._definition.portal or not old_world.portal
        or not native.world or day==2 and not native.pc_only then
        return nil,"Watchdogs native layout unavailable"
    end
    local native_by_id,old_by_id,dependencies={},{},{}
    local stats={same=0,changed=0,aliases=0,renamed=0,removed=0,projections=0,civ=0,shields=0}
    for name,layer in pairs(native) do
        local spec=expected[name]
        if not spec or #layer.statics~=spec[2] or not no_other(layer) then
            return nil,"Watchdogs native layout fingerprint mismatch: "..name
        end
        for _,r in ipairs(layer.statics) do
            local u=r.unit_data
            if native_by_id[u.unit_id] then return nil,"duplicate Watchdogs native unit" end
            native_by_id[u.unit_id]=r
        end
    end
    for name,spec in pairs(expected) do
        if spec[1]>0 then
            local layer=map[name.."/"..name..".continent"]
            if not layer or #layer.statics~=spec[1] or not no_other(layer) then
                return nil,"Watchdogs original layout fingerprint mismatch: "..name
            end
            for _,r in ipairs(layer.statics) do
                if old_by_id[r.unit_data.unit_id] then return nil,"duplicate original Watchdogs placement" end
                old_by_id[r.unit_data.unit_id]=r
            end
        end
    end
    -- Native day 2 portal shapes include a later visibility fix. Keep them,
    -- but replace memberships with the authored original set of unit IDs.
    local portal=copy(world._definition.portal)
    local og=old_world.portal.unit_groups or {}
    local ng=portal.unit_groups or {}
    local groups=copy(ng);local group_count=0
    for k,g in pairs(og) do
        if k~="_meta" then
            if not ng[k] then return nil,"Watchdogs missing native portal group "..k end
            local c=copy(ng[k]);c.ids=g.ids;groups[k]=c;group_count=group_count+1
        end
    end
    for k in pairs(ng) do
        if k~="_meta" and not og[k] then return nil,"unexpected Watchdogs native portal group" end
    end
    if group_count~=(day==2 and 3 or 0) then return nil,"Watchdogs portal fingerprint mismatch" end
    portal.unit_groups=groups

    for name,spec in pairs(expected) do
        if spec[1]>0 then
            local old=map[name.."/"..name..".continent"]
            local cur=native[name]
            local lookup,used,rows={},{},{}
            for _,r in ipairs(old.statics) do lookup[r.unit_data.unit_id]=r end
            local function add(r)
                local u=copy(r.unit_data)
                local n=native_by_id[u.unit_id]
                local alias=light_alias[day][u.unit_id]
                local matched=n and same(u,n.unit_data)
                local alt=alias and native_by_id[alias]
                if matched then
                    copy_render(u,n.unit_data)
                    stats.same=stats.same+1
                elseif alt and same(u,alt.unit_data) then
                    copy_render(u,alt.unit_data)
                    -- No original baked light on these moved decorative units.
                    if u.projection_light and not u.projection_textures then clear_projection(u);stats.projections=stats.projections+1 end
                    stats.aliases=stats.aliases+1
                else
                    if u.projection_light then
                        local explicit=u.projection_textures and u.projection_textures[u.projection_light]
                        if type(explicit)~="string" or not explicit:match("^units/lights/spot_light_projection_textures/") then
                            clear_projection(u);stats.projections=stats.projections+1
                        end
                    end
                    local replacement=replacements[u.name]
                    if replacement and not db_has(u.name) and db_has(replacement) then
                        u.name=replacement
                        if alt and alt.unit_data.name==replacement then copy_render(u,alt.unit_data) end
                        clear_projection(u)
                        stats.renamed=stats.renamed+1
                    end
                    stats.changed=stats.changed+1
                end
                local out=copy(matched and n or r);out.unit_data=u
                rows[#rows+1]=out;used[u.unit_id]=true;dependencies[u.name]=true
            end
            for _,r in ipairs(cur.statics) do
                local id=r.unit_data.unit_id
                if lookup[id] then add(lookup[id]) else stats.removed=stats.removed+1 end
            end
            for _,r in ipairs(old.statics) do if not used[r.unit_data.unit_id] then add(r) end end
            assert(#rows==spec[1])
            local layer=copy(cur);layer.statics=rows
            map[name.."/"..name..".continent"]=layer
            local file=map["mission.mission"][name].file..".mission"
            for _,script in pairs(map[file]) do
                for _,e in ipairs(script.elements or {}) do
                    if day==1 and e.id==101110 and e.class=="ElementSpawnCivilian"
                        and e.values.enemy==civ and not db_has(civ) and db_has(civ_new) then
                        e.values.enemy=civ_new;stats.civ=stats.civ+1
                    end
                    -- The two old scripted shield spawn points still use
                    -- a retired prototype path even in the modern mission.
                    -- Use U2 CS_shield's native resource if that path is absent.
                    if day==1 and (e.id==101279 or e.id==101280)
                        and e.class=="ElementSpawnEnemyDummy" and e.values.enemy==shield
                        and not db_has(shield) and db_has(shield_new) then
                        e.values.enemy=shield_new;stats.shields=stats.shields+1
                    end
                    if e.values.enemy then dependencies[e.values.enemy]=true end
                end
            end
        elseif native[name] then
            stats.removed=stats.removed+#native[name].statics
        end
    end
    map.dependencies=dependencies
    map._op_watchdogs_native_portal=portal
    map._op_watchdogs_native_stats=stats
    return true
end
OriginalPackU2Maps.watchdogs_native=R
