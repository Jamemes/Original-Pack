-- Native Diesel 3 world merge for audited historical levels.
-- Never load old pointer-bearing .world/.continent binaries. Use source
-- U2D1 placements, mission, nav, cover and brush, plus native renderer.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local R={}
local table_small="units/payday2/props/res_prop_livingroom_table_coffee/res_prop_livingroom_table_small"
local table_small_native="units/payday2/props/res_prop_livingroom_table_small/res_prop_livingroom_table_small"
local penpaper="units/world/props/diamond_heist/apartment/apartment_room/penpaper/penpaper"
local oil1={
    label="Big Oil", key="bigoil_1",
    layout={backdrop={2,2},pc_only={137,87},world={2148,1956},day_only={0,4},night_only={0,12}},
    original_lighting=true,original_dome=true,native_environment=true,groups=2,
    expected_projection_files={100022,100325,100355,100505,100596,100606,100896,100904,101574,102284,102722},
    expected_dome=true
}
local oil2={
    label="Big Oil",key="bigoil_2",
    layout={backdrop={54,56},nature={68,68},pc_only={192,192},world={2895,3006}},
    groups=0, replacements={[table_small]=table_small_native},
    optional={[103559]=penpaper}
}
-- Actual extracted 250.1 Four Stores: same world/portal/environment, 55
-- additional/reused placements and a revised money pickup event.
local stores={label="Four Stores",key="four_stores",layout={world={2243,2298}},
    groups=0,native_environment=true}
-- Exact native 250.1 escape maps supplied by James. Preserve native portal
-- shapes and old authored memberships, world settings and mission flows.
local cafe={label="Escape Cafe",key="escape_cafe",layout={pc_only={57,66},world={1263,1247},temp={0,83}},groups=1,prefer_loaded_original_environment=true}
local garage={label="Escape Garage",key="escape_garage",layout={artpass={26,26},backdrop={271,271},world={3494,3497}},groups=0,native_environment=true}
local overpass={label="Escape Overpass",key="escape_overpass",layout={pc_only={25,25},world={2253,2284}},groups=0,native_environment=true}
local park={label="Escape Park",key="escape_park",layout={backdrop={895,899},world={1522,1540}},groups=11,native_environment=true}
local street={label="Escape Street",key="escape_street",layout={backdrop={183,183},pc_only={108,108},world={2387,2385}},groups=0,native_environment=true}
local nightclub={label="Nightclub",key="nightclub",layout={background={45,47},kitchen={42,40},nightclub_interior={867,1133},pc_only={215,262},world={2438,2881}},groups=0,native_environment=true}
local mall={label="Mallcrasher",key="mallcrasher",layout={ed3_world={1608,1637},mission_turf_war={292,296},pc_only={70,66},world={709,717}},groups=1,native_environment=true}
local jewelry={label="Jewelry Store",key="jewelry_store",layout={pc_only={140,187},world={2468,2790}},groups=8,native_environment=true}
local ukrainian={label="Ukrainian Job",key="ukrainian_job",layout={pc_only={130,159},world={2424,2783}},groups=6,native_environment=true}
R.levels={welcome_to_the_jungle_1=oil1,welcome_to_the_jungle_1_night=oil1,
    welcome_to_the_jungle_2=oil2,four_stores=stores,
    escape_cafe=cafe,escape_garage=garage,escape_overpass=overpass,escape_overpass_night=overpass,
    escape_park=park,escape_street=street,nightclub=nightclub,mallcrasher=mall,jewelry_store=jewelry,ukrainian_job=ukrainian}

local fields={"disable_shadows","hide_on_projection_light","disable_on_ai_graph",
    "lights","projection_light","projection_lights","projection_textures"}
local function copy(t)local o={} for k,v in pairs(t or {}) do o[k]=v end return o end
-- The modern loot/interaction resources emit new global event names on
-- pickup. Compare the exact matching 250.1 mission element IDs, not generic
-- guesses: folder -> pku_folder, weapons -> pku_weapons. Preserve every U2
-- downstream link (Bain dialogue, waypoint removal and escape objective).
local function restore_oil1_pickup_events(map)
    local expected={
        [101007]={name="objectiveDone",old="special_event_c",new="pku_folder",links={100556,102047,101669}},
        [102058]={name="pickedUpBag",old="special_event_e",new="pku_weapons",links={100515,103252}}
    }
    local mission=map["world/world.mission"]
    local script=mission and mission.default
    local found={}
    for _,e in ipairs(script and script.elements or {}) do
        local spec=expected[e.id]
        if spec then
            local v=e.values
            if e.class~="ElementGlobalEventTrigger" or e.editor_name~=spec.name
                or v.global_event~=spec.old or not v.enabled or v.trigger_times~=1
                or #v.on_executed~=#spec.links then return false end
            for i,id in ipairs(spec.links) do if v.on_executed[i].id~=id then return false end end
            found[e.id]=e
        end
    end
    if not found[101007] or not found[102058] then return false end
    for id,e in pairs(found) do e.values.global_event=expected[id].new end
    return true
end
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
-- Both U2 and 250.1 retain an orphaned Undercover interrogation graph on
-- Big Oil Day 2. These five robe NPC spawns can only be reached from five
-- disconnected hostage roots (no startup or references in either map).
-- If the unused robe resource is absent, keep the IDs and disable that
-- exact unreachable graph instead of replacing a real civilian or falling
-- back to the modern world.
local robe="units/payday2/characters/civ_male_italian_robe_1/civ_male_italian_robe_1"
local function disable_unused_oil2_robes(map)
    local pairs_by_root={[100701]=100651,[100783]=100773,[100784]=100774,[100785]=100775,[100786]=100776}
    local roots,spawns,seen={}, {}, {}
    local function references_root(v)
        if type(v)=="table" then
            if seen[v] then return false end
            seen[v]=true
            for _,x in pairs(v) do if references_root(x) then return true end end
        elseif type(v)=="number" and pairs_by_root[v] then return true end
        return false
    end
    local count=0
    for filename,mission in pairs(map) do
        if type(filename)=="string" and filename:match("/[^/]+%.mission$") then
            for _,script in pairs(mission) do
                for _,e in ipairs(script.elements or {}) do
                    if references_root(e.values) then return false end
                    if pairs_by_root[e.id] then
                        if e.class~="MissionScriptElement" or e.values.execute_on_startup or
                            #e.values.on_executed~=2 or e.values.on_executed[1].id~=pairs_by_root[e.id] then return false end
                        roots[e.id]=e
                    end
                    if e.values.enemy==robe then
                        if e.class~="ElementSpawnCivilian" or e.values.execute_on_startup then return false end
                        spawns[e.id]=e;count=count+1
                    end
                end
            end
        end
    end
    if count~=5 then return false end
    for id,spawn in pairs(pairs_by_root) do
        if not roots[id] or not spawns[spawn] then return false end
    end
    -- Verify no other on_executed edge to any of the five spawns.
    for filename,mission in pairs(map) do
        if type(filename)=="string" and filename:match("/[^/]+%.mission$") then
            for _,script in pairs(mission) do
                for _,e in ipairs(script.elements or {}) do
                    for _,link in ipairs(e.values.on_executed or {}) do
                        if spawns[link.id] and pairs_by_root[e.id]~=link.id then return false end
                    end
                end
            end
        end
    end
    for _,e in pairs(roots) do e.values.enabled=false end
    for _,e in pairs(spawns) do e.values.enabled=false end
    return true
end
local function no_other(layer)
    return not(next(layer.dynamics or {}) or next(layer.wires or {}) or next(layer.instances or {}))
end
local function db_has(kind,name)
    return DB:has(Idstring(kind),Idstring(name)) or PackageManager:has(Idstring(kind),Idstring(name))
end
-- In both supplied scripts element 102082 has identical downstream links;
-- 250.1's money-pickup event name differs. Also preserve the old special
-- enemy roles using the exact native U2 group mapping if a retired
-- prototype unit is missing in Diesel 3.
local store_enemies={
    [101996]={"tank","ene_bulldozer_1"},[101999]={"tank","ene_bulldozer_1"},
    [102000]={"shield","ene_shield_2"},[102001]={"taser","ene_tazer_1"},
    [102002]={"tank","ene_bulldozer_1"}
}
local function adapt_stores_mission(map,stats)
    local m=map["world/world.mission"]
    local found,trigger={},nil
    for _,script in pairs(m or {}) do
        for _,e in ipairs(script.elements or {}) do
            if e.id==102082 then
                local v=e.values
                if e.class~="ElementGlobalEventTrigger" or e.editor_name~="player_picks_up_bag_from_random_safe"
                    or v.global_event~="special_event_b" or v.enabled~=false
                    or v.execute_on_startup~=false or v.trigger_times~=0
                    or #v.on_executed~=1 or v.on_executed[1].id~=102084
                    or v.on_executed[1].delay~=0 then return false end
                trigger=e
            elseif store_enemies[e.id] then
                local spec=store_enemies[e.id]
                local old="units/characters/enemies/"..spec[1].."/"..spec[1]
                if e.class~="ElementSpawnEnemyDummy" or e.values.enemy~=old or e.values.execute_on_startup then return false end
                found[e.id]=e
            end
        end
    end
    if not trigger then return false end
    for id in pairs(store_enemies) do if not found[id] then return false end end
    trigger.values.global_event="pku_money"
    stats.pickup_events=1
    stats.special_aliases=0
    for id,e in pairs(found) do
        if not db_has("unit",e.values.enemy) then
            local name=store_enemies[id][2]
            local replacement="units/payday2/characters/"..name.."/"..name
            if db_has("unit",replacement) then
                e.values.enemy=replacement
                stats.special_aliases=stats.special_aliases+1
            end
        end
    end
    return true
end
-- The trade script is an inactive prototype in BOTH supplied U2 and
-- native Jewelry/Ukrainian data; it is not the active heist script.
-- Preserve all script elements and links. Avoid loading the retired
-- prototype units only if this exact inactive script has no activator.
local function adapt_jewelry_mission(map,spec,stats)
    local scripts=map["world/world.mission"]
    local trade=scripts and scripts.trade
    if not trade or trade.activate_on_parsed~=false then return nil end
    local seen={}
    local function references_trade(v)
        if type(v)=="string" then return v=="trade" end
        if type(v)~="table" or seen[v] then return false end
        seen[v]=true
        for _,x in pairs(v)do if references_trade(x)then return true end end
        return false
    end
    for file,mission in pairs(map)do
        if type(file)=="string" and file:match("/[^/]+%.mission$") then
            for name,script in pairs(mission)do
                if name~="trade" and references_trade(script)then return nil end
            end
        end
    end
    local expected={[103825]="gangster1",[103826]="gangster4",[103838]="gangster4",[103831]="gangster4"}
    local ignored,found={},0
    for _,e in ipairs(trade.elements or {})do
        local role=expected[e.id]
        if role then
            if e.class~="ElementSpawnEnemyDummy" or e.values.execute_on_startup or
                e.values.enemy~="units/characters/enemies/"..role.."/"..role then return nil end
            found=found+1
            if not db_has("unit",e.values.enemy) then e.values.enabled=false;ignored[e.id]=true end
        end
    end
    if found~=4 then return nil end
    if spec==jewelry then
        local cops=0
        for _,e in ipairs(scripts.default.elements or {})do
            if e.id==102835 or e.id==102837 then
                if e.class~="ElementSpawnEnemyDummy" or e.values.execute_on_startup or
                    e.values.enemy~="units/characters/enemies/cop3/cop3" then return nil end
                cops=cops+1
                if not db_has("unit",e.values.enemy) and db_has("unit","units/payday2/characters/ene_cop_3/ene_cop_3") then
                    e.values.enemy="units/payday2/characters/ene_cop_3/ene_cop_3"
                end
            end
        end
        if cops~=2 then return nil end
    end
    stats.dormant_trade=0
    for _ in pairs(ignored)do stats.dormant_trade=stats.dormant_trade+1 end
    return ignored
end
local function clear_projection(u)
    u.projection_light=nil;u.projection_lights=nil;u.projection_textures=nil
end
local function copy_render(u,v)
    for _,k in ipairs(fields) do u[k]=v[k] end
end
local function reusable(u)
    local explicit=u.projection_light and u.projection_textures and u.projection_textures[u.projection_light]
    return type(explicit)=="string" and explicit:match("^units/lights/spot_light_projection_textures/")
end
local function installed_original_lights(world,spec)
    if not spec.original_lighting then return false end
    local dir=(ModPath or "").."../../assets/mod_overrides/Original-Pack-U2-BigOil-Lighting/"..world:world_dir().."cube_lights/"
    -- An incomplete or unrelated override must not be treated as the historical
    -- projection set. Standard mod_overrides loads the DDS through Diesel itself.
    local ids=copy(spec.expected_projection_files)
    if spec.expected_dome then ids[#ids+1]="dome_occlusion" end
    for _,id in ipairs(ids) do
        local f=io.open(dir..id..".texture","rb")
        if not f then return false end
        local magic=f:read(4);f:close()
        if magic~="DDS " or not DB:has(Idstring("texture"),Idstring(world:world_dir().."cube_lights/"..id)) then return false end
    end
    return true
end
function R.optional(level,u)
    local spec=R.levels[level]
    return spec and spec.optional and spec.optional[u.unit_id]==u.name
end
function R.adapt(world,map,level)
    local spec=R.levels[level]
    local original=map["world.world"];local native=world._continent_definitions or {}
    if not spec or not world._definition or not world._definition.portal or not original.portal
        or not world._definition.environment or not original.environment then return nil,"native layout unavailable" end
    local old_by_id,native_by_id,native_by_name,dependencies={},{},{},{}
    local ignored_dormant={}
    local stats={same=0,renumbered=0,restored=0,renamed=0,removed=0,projection_skipped=0,original_lighting=installed_original_lights(world,spec)}
    for name,layer in pairs(native) do
        local counts=spec.layout[name]
        if not counts or not layer.statics or #layer.statics~=counts[2] or not no_other(layer) then
            return nil,spec.label.." native layout fingerprint mismatch: "..name
        end
        for _,r in ipairs(layer.statics) do
            local u=r.unit_data
            if native_by_id[u.unit_id] then
                local prev=native_by_id[u.unit_id].unit_data
                local door="units/world/architecture/bank/bank_door_toilet/bank_door_toilet"
                local ac="units/world/props/office/airconditioner/airconditioner_01"
                if spec~=mall or u.unit_id~=100076 or
                    not ((u.name==door and prev.name==ac) or (u.name==ac and prev.name==door)) then
                    return nil,"duplicate native placement"
                end
                if u.name==door then native_by_id[u.unit_id]=r end
            else native_by_id[u.unit_id]=r end
            local list=native_by_name[u.name] or {};list[#list+1]=r;native_by_name[u.name]=list
        end
    end
    for name,counts in pairs(spec.layout) do
        if spec.key:match("^escape_") and counts[2]>0 and not native[name] then return nil,spec.label.." missing native continent "..name end
        if counts[1]>0 then
            local layer=map[name.."/"..name..".continent"]
            if not layer or #layer.statics~=counts[1] or not no_other(layer) or not native[name] then
                return nil,spec.label.." original/native continent mismatch: "..name
            end
            for _,r in ipairs(layer.statics) do
                local u=r.unit_data
                if old_by_id[u.unit_id] then return nil,"duplicate original placement" end
                old_by_id[u.unit_id]=r
            end
        end
    end
    if spec==stores then
        if not adapt_stores_mission(map,stats) then return nil,"Four Stores mission fingerprint mismatch" end
    end
    if spec==jewelry or spec==ukrainian then
        ignored_dormant=adapt_jewelry_mission(map,spec,stats)
        if not ignored_dormant then return nil,"Jewelry dormant trade fingerprint mismatch" end
    end
    -- Preserve the old Park spawn role, not the modern SWAT replacement.
    if spec==park then
        local found
        for _,script in pairs(map["world/world.mission"] or {}) do
            for _,e in ipairs(script.elements or {}) do
                if e.id==102034 then
                    if e.class~="ElementSpawnEnemyDummy" or e.editor_name~="ai_spawn_enemy_061" or
                        e.values.enemy~="units/characters/enemies/sniper/sniper" then return nil,"Escape Park sniper fingerprint mismatch" end
                    found=e
                end
            end
        end
        if not found then return nil,"Escape Park sniper missing" end
        if not db_has("unit",found.values.enemy) then
            local sniper="units/payday2/characters/ene_sniper_1/ene_sniper_1"
            if db_has("unit",sniper) then found.values.enemy=sniper;stats.escape_sniper=1 end
        end
    end
    -- All compared portal shapes are compatible.

    -- Keep native shape objects and substitute just the U2 memberships.
    local portal=copy(world._definition.portal)
    local og=original.portal.unit_groups or {};local ng=portal.unit_groups or {}
    local groups=copy(ng);local group_count=0
    for k,g in pairs(og) do
        if k~="_meta" then
            if not ng[k] then return nil,spec.label.." missing native portal group "..k end
            local c=copy(ng[k]);c.ids=g.ids;groups[k]=c;group_count=group_count+1
        end
    end
    for k in pairs(ng) do
        if k~="_meta" and not og[k] then return nil,spec.label.." unexpected native portal group "..k end
    end
    if group_count~=spec.groups then return nil,spec.label.." portal fingerprint mismatch" end
    portal.unit_groups=groups
    local old_env=original.environment
    local current_env=world._definition.environment
    local env=copy(current_env)
    env.environment_values=copy(current_env.environment_values)
    for k,v in pairs(old_env.environment_values or {}) do env.environment_values[k]=v end
    local old_sky=env.environment_values.environment
    -- U2 morning is still indexed by the DB but the 250.1 Big Oil package
    -- does not load that environment. Native preload_environment crashes
    -- inside PackageManager:script_data before Lua can catch it. Keep the
    -- verified current stage environment and original authored rotation.
    if spec.native_environment or (spec.prefer_loaded_original_environment and not PackageManager:has(Idstring("environment"),Idstring(old_sky))) or (old_sky~="none" and not DB:has(Idstring("environment"),Idstring(old_sky))) then
        env.environment_values.environment=current_env.environment_values.environment
        stats.sky_fallback=old_sky~=current_env.environment_values.environment
    end
    env.environment_areas=old_env.environment_areas
    env.effects=old_env.effects
    -- The modern first-day dome volume belongs to a redesigned world; a
    -- mismatched occlusion texture is worse than no baked dome. Use the U2
    -- shape only with the matching historical DDS installed.
    if spec.original_dome then env.dome_occ_shapes=stats.original_lighting and old_env.dome_occ_shapes or {} end
    -- Neither U2 nor 250.1 Garage contains a dome texture; its authored
    -- shape is explicitly type none. Do not ask native renderer to load it.
    if spec==garage and old_env.dome_occ_shapes and old_env.dome_occ_shapes[1]
        and old_env.dome_occ_shapes[1].type=="none" then env.dome_occ_shapes={} end
    for name,counts in pairs(spec.layout) do
        if counts[1]>0 then
            local old=map[name.."/"..name..".continent"];local cur=native[name]
            local lookup,used,rows={},{},{}
            for _,r in ipairs(old.statics) do lookup[r.unit_data.unit_id]=r end
            local function add(r)
                local u=copy(r.unit_data)
                local n=native_by_id[u.unit_id];local matched=n and same(u,n.unit_data)
                local alt
                if not matched then
                    for _,candidate in ipairs(native_by_name[u.name] or {}) do
                        if same(u,candidate.unit_data) then
                            if alt then alt=nil;break else alt=candidate end
                        end
                    end
                end
                if matched or alt then
                    local source=matched and n or alt
                    copy_render(u,source.unit_data)
                    -- U2 Mallcrasher editable signs stored only text, size
                    -- and color. Current setters require native layout fields.
                    -- Preserve authored values and fill only missing fields.
                    if u.editable_gui and source.unit_data.editable_gui then
                        local gui=copy(source.unit_data.editable_gui)
                        for k,v in pairs(u.editable_gui) do gui[k]=v end
                        u.editable_gui=gui
                    end
                    if stats.original_lighting and r.unit_data.projection_light then
                        for _,k in ipairs({"lights","projection_light","projection_lights","projection_textures"}) do u[k]=r.unit_data[k] end
                    elseif alt and u.projection_light and not u.projection_textures then
                        -- Re-IDed native light: its projection belongs to its
                        -- native ID, not any unrelated reused old ID.
                        local path=world:world_dir().."cube_lights/"..source.unit_data.unit_id
                        if DB:has(Idstring("texture"),Idstring(path)) then u.projection_textures={[u.projection_light]=path}
                        else clear_projection(u);stats.projection_skipped=stats.projection_skipped+1 end
                    end
                    if matched then stats.same=stats.same+1 else stats.renumbered=stats.renumbered+1 end
                else
                    if u.projection_light and not stats.original_lighting then
                        if reusable(u) then u.projection_lights=nil
                        else clear_projection(u);stats.projection_skipped=stats.projection_skipped+1 end
                    end
                    local replacement=spec.replacements and spec.replacements[u.name]
                    if replacement and not db_has("unit",u.name) and db_has("unit",replacement) then
                        u.name=replacement;clear_projection(u);stats.renamed=stats.renamed+1
                    end
                    stats.restored=stats.restored+1
                end
                local out=copy(matched and n or r);out.unit_data=u
                rows[#rows+1]=out;used[u.unit_id]=true;dependencies[u.name]=true
            end
            for _,r in ipairs(cur.statics) do
                local id=r.unit_data.unit_id
                if lookup[id] then add(lookup[id]) else stats.removed=stats.removed+1 end
            end
            for _,r in ipairs(old.statics) do if not used[r.unit_data.unit_id] then add(r) end end
            assert(#rows==counts[1])
            local layer=copy(cur);layer.statics=rows
            map[name.."/"..name..".continent"]=layer
            local file=map["mission.mission"][name].file..".mission"
            for _,script in pairs(map[file]) do
                for _,e in ipairs(script.elements or {}) do
                    if e.values.enemy and not ignored_dormant[e.id] then dependencies[e.values.enemy]=true end
                end
            end
        elseif native[name] then stats.removed=stats.removed+#native[name].statics end
    end
    if spec==oil1 then
        if not restore_oil1_pickup_events(map) then return nil,"Big Oil pickup event fingerprint mismatch" end
        stats.pickup_events=2
    elseif spec==oil2 and not db_has("unit",robe) then
        if not disable_unused_oil2_robes(map) then return nil,"Big Oil dormant hostage graph fingerprint mismatch" end
        dependencies[robe]=nil;stats.unused_robe=5
    end
    map.dependencies=dependencies
    map._op_classic_native_portal=portal
    map._op_classic_native_environment=env
    map._op_classic_native_stats=stats
    return true
end
OriginalPackU2Maps.classic_native=R
