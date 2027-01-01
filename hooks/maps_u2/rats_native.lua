-- Rats: actual 250.1 stage_1..3 data were compared to the U2D1 source.
-- Restore U2 statics/scenario/nav/cover/brush, retain native render settings.
-- No automatic culling bypass, old binary override or changes to Cook Off.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local R={}
local layout={
    alex_1={editor_only={1065,1111},interior_01={299,285},world={882,1033}},
    alex_2={pc_only={181,188},world={3261,3372}},
    alex_3={pc_only={26,27},world={722,757}}
}
-- The modern stage still names a removed legacy sniper in these two
-- placeholder spawn dummies. 250.1's character data and MutatorHydra
-- identify the corresponding actual native sniper resource.
local old_sniper="units/characters/enemies/sniper/sniper"
local new_sniper="units/payday2/characters/ene_sniper_1/ene_sniper_1"
local sniper_ids={ [100891]=true,[100892]=true }
local old_bulb="units/world/props/apartment/hanging_lightbulb/hanging_lightbulb"
local new_bulb=old_bulb.."2"
-- Matched by exact XY and <=0.17 Z from the user-supplied modern stage.
-- Keep the original IDs and transforms, so the historical light switch,
-- break and reset graph still addresses the same bulbs.
local bulbs={
    [300012]=102152,[300065]=102153,[300268]=102154,[300077]=102155,
    [300181]=102156,[300047]=102157,[300105]=102158,[300120]=102159,
    [300104]=102160,[300112]=102161
}
local render_fields={"disable_shadows","hide_on_projection_light","disable_on_ai_graph",
    "lights","projection_light","projection_lights","projection_textures"}
local function copy(t)
    local o={}
    for k,v in pairs(t or {}) do o[k]=v end
    return o
end
local function close(a,b,e)
    return a and b and math.abs(a.x-b.x)<=e and math.abs(a.y-b.y)<=e and math.abs(a.z-b.z)<=e
end
local function rot_close(a,b)
    if not (a and b) then return a==b end
    if type(a)=="table" and type(b)=="table" and #a==4 and #b==4 then
        local dot=0
        for i=1,4 do dot=dot+a[i]*b[i] end
        return math.abs(dot)>0.99999
    end
    return close(a:x(),b:x(),0.0001) and close(a:y(),b:y(),0.0001) and close(a:z(),b:z(),0.0001)
end
local function same(u,v)
    return u.name==v.name and close(u.position,v.position,0.05) and rot_close(u.rotation,v.rotation)
end
local function index(list)
    local o={}
    for _,r in ipairs(list or {}) do
        local u=r.unit_data
        if not u or not u.unit_id or o[u.unit_id] then return nil end
        o[u.unit_id]=r
    end
    return o
end
local function no_other(layer)
    return not (next(layer.dynamics or {}) or next(layer.wires or {}) or next(layer.instances or {}))
end
local function db_has(name)
    return DB:has(Idstring("unit"),Idstring(name)) or PackageManager:has(Idstring("unit"),Idstring(name))
end
local function clear_projection(u)
    u.projection_light=nil;u.projection_lights=nil;u.projection_textures=nil
end
-- A named spot projection is a reusable 2D gobo, not a positional
-- cubemap. Removing it leaves the native light unit's default missing
-- texture visible on geometry. Preserve such gobo paths at old positions.
local function reusable_spot(u)
    local name=u.projection_light and u.projection_textures and u.projection_textures[u.projection_light]
    return type(name)=="string" and name:match("^units/lights/spot_light_projection_textures/")
end
local function fields_from(u,v)
    for _,k in ipairs(render_fields) do u[k]=v[k] end
end
-- Only adapt confirmed renamed light/pole resource families, and only
-- when the original resource is missing. Never substitute walls, mission
-- props, collision, vehicles, or other structural records by name.
local renamed={
    ["units/world/props/desert/des_prop_str_electric_pole/des_prop_str_electric_pole"]="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_electric_pole",
    ["units/world/props/desert/des_prop_str_electric_pole/des_prop_str_streetlight_single"]="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_streetlight_single",
    ["units/world/street/street_lights/street_lights_night_cone"]="units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks_blue_small",
    ["units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks"]="units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks_blue_small",
    ["units/payday2/props/ind_prop_alley_lamp_wall/ind_prop_alley_lamp_wall"]="units/payday2/props/ind_prop_alley_lamp_wall/ind_prop_alley_lamp_wall_il"
}
function R.adapt(world,map,level)
    local expected=layout[level]
    local native=world._continent_definitions or {}
    local old_world=map["world.world"]
    if not expected or not world._definition or not world._definition.portal or not old_world.portal then
        return nil,"native Rats world unavailable"
    end
    local n_by_id,n_by_name,old_by_id={}, {}, {}
    local stats={same=0,changed=0,projections=0,bulbs=0,renamed=0,removed=0,snipers=0}
    for name,counts in pairs(expected) do
        local old=map[name.."/"..name..".continent"]
        local cur=native[name]
        if not old or not cur or #old.statics~=counts[1] or #cur.statics~=counts[2]
            or not no_other(old) or not no_other(cur) then
            return nil,"Rats native layout fingerprint mismatch: "..name
        end
        for _,r in ipairs(cur.statics) do
            local u=r.unit_data
            if n_by_id[u.unit_id] then return nil,"duplicate native Rats placement" end
            n_by_id[u.unit_id]=r
            if not n_by_name[u.name] or u.unit_id<n_by_name[u.name].unit_data.unit_id then n_by_name[u.name]=r end
        end
        for _,r in ipairs(old.statics) do
            if old_by_id[r.unit_data.unit_id] then return nil,"duplicate original Rats placement" end
            old_by_id[r.unit_data.unit_id]=r
        end
    end
    for name in pairs(native) do
        if not expected[name] then return nil,"unexpected native Rats continent "..name end
    end
    if level=="alex_1" then
        local van=old_by_id[101474] and old_by_id[101474].unit_data
        local modern_van=n_by_id[101980] and n_by_id[101980].unit_data
        if not van or van.name~="units/payday2/vehicles/str_vehicle_van_player/str_vehicle_van_player"
            or not close(van.position,{x=-1392.010,y=-2549.560,z=982.171},0.05)
            or not modern_van or modern_van.name~="units/payday2/vehicles/str_vehicle_van_alex_1/str_vehicle_van_alex_1" then
            return nil,"Rats first day van fingerprint mismatch"
        end
        for old_id,new_id in pairs(bulbs) do
            local old=old_by_id[old_id] and old_by_id[old_id].unit_data
            local new=n_by_id[new_id] and n_by_id[new_id].unit_data
            if not old or not new or old.name~=old_bulb or new.name~=new_bulb
                or not close(old.position,new.position,0.18) then return nil,"Rats bulb fingerprint mismatch" end
        end
    end
    -- Retain enlarged native portal volumes on day 2; historical
    -- memberships match restored IDs. Days 1 and 3 have no groups.
    local portal=copy(world._definition.portal)
    local og=old_world.portal.unit_groups or {}
    local ng=portal.unit_groups or {}
    local groups,group_count=copy(ng),0
    for k,g in pairs(og) do
        if k~="_meta" then
            if not ng[k] then return nil,"Rats native portal group absent "..tostring(k) end
            local c=copy(ng[k]);c.ids=g.ids;groups[k]=c;group_count=group_count+1
        end
    end
    for k in pairs(ng) do
        if k~="_meta" and not og[k] then return nil,"unexpected Rats native portal group" end
    end
    if group_count~=(level=="alex_2" and 5 or 0) then return nil,"Rats portal fingerprint mismatch" end
    portal.unit_groups=groups
    -- Build merged records in native ordering first, then restored old
    -- placements. The renderer flags for unchanged assets are modern.
    -- Changed placements never pick up stale cubemap IDs.
    local dependencies={}
    for name in pairs(expected) do
        local old=map[name.."/"..name..".continent"]
        local cur=native[name]
        local old_index=index(old.statics)
        local used,rows={},{}
        local function add(r)
            local u=copy(r.unit_data)
            local n=n_by_id[u.unit_id]
            local b=level=="alex_1" and bulbs[u.unit_id]
            if b then
                local modern=n_by_id[b].unit_data
                u.name=modern.name
                fields_from(u,modern)
                clear_projection(u)
                stats.bulbs=stats.bulbs+1
            elseif n and same(u,n.unit_data) then
                fields_from(u,n.unit_data)
                stats.same=stats.same+1
            else
                if u.projection_light then
                    if reusable_spot(u) then
                        -- Editor cubemap metadata can be positional; omit
                        -- it while retaining the explicit authored gobo.
                        u.projection_lights=nil
                        stats.spot_textures=(stats.spot_textures or 0)+1
                    else
                        clear_projection(u);stats.projections=stats.projections+1
                    end
                end
                local replacement=renamed[u.name]
                if replacement and not db_has(u.name) and n_by_name[replacement] and db_has(replacement) then
                    u.name=replacement
                    fields_from(u,n_by_name[replacement].unit_data)
                    clear_projection(u)
                    stats.renamed=stats.renamed+1
                end
                stats.changed=stats.changed+1
            end
            local out=copy(n and same(u,n.unit_data) and n or r)
            out.unit_data=u
            rows[#rows+1]=out
            used[u.unit_id]=true
            dependencies[u.name]=true
        end
        for _,r in ipairs(cur.statics) do
            local id=r.unit_data.unit_id
            if old_index[id] then add(old_index[id]) else stats.removed=stats.removed+1 end
        end
        for _,r in ipairs(old.statics) do if not used[r.unit_data.unit_id] then add(r) end end
        if #rows~=#old.statics then return nil,"Rats placement count mismatch" end
        local layer=copy(cur)
        layer.statics=rows
        map[name.."/"..name..".continent"]=layer
        -- Include authored mission spawn dependencies; do not retain
        -- phantom old bulb resource or omit required historical enemies.
        local file=map["mission.mission"][name].file..".mission"
        for _,script in pairs(map[file]) do
            for _,e in ipairs(script.elements or {}) do
                if level=="alex_1" and sniper_ids[e.id] and e.class=="ElementSpawnEnemyDummy"
                    and e.values.enemy==old_sniper and not db_has(old_sniper) then
                    e.values.enemy=new_sniper
                    stats.snipers=stats.snipers+1
                end
                if e.values.enemy then dependencies[e.values.enemy]=true end
            end
        end
    end
    if level=="alex_1" and stats.bulbs~=10 then return nil,"Rats original light count mismatch" end
    -- The later sniper-pack tower geometry is already excluded from
    -- historical statics, but its chimney is a separate ambient effect
    -- in the current world environment. Remove just that authored effect,
    -- not the three U2 effects, money/vehicle fire, or native dome/sky.
    if level=="alex_3" then
        local env=world._definition.environment
        if env and env.effects then
            local effects,removed={},0
            for _,effect in ipairs(env.effects) do
                if effect.name_id=="effect_004"
                    and effect.name=="effects/particles/environment/scene_apartm_mid_chimney"
                    and close(effect.position,{x=16600,y=22759,z=2981.8798828125},0.05) then
                    removed=removed+1
                else
                    effects[#effects+1]=effect
                end
            end
            if removed>0 then
                map._op_rats_native_environment=copy(env)
                map._op_rats_native_environment.effects=effects
            end
            stats.tower_smoke=removed
        end
    end
    map.dependencies=dependencies
    map._op_rats_native_portal=portal
    map._op_rats_native_stats=stats
    return true
end
OriginalPackU2Maps.rats_native=R
