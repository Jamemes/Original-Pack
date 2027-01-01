if not WorldDefinition or WorldDefinition._op_u2_world then return end
local root = ModPath
OriginalPackU2Maps = OriginalPackU2Maps or {}
dofile(root.."hooks/maps_u2/worlds.lua")
dofile(root.."hooks/maps_u2/decode.lua")
local paths,decode = OriginalPackU2Maps.paths, OriginalPackU2Maps.decode
dofile(root.."hooks/maps_u2/framing2_compat.lua")
local framing2_compat=OriginalPackU2Maps.framing2_compat
dofile(root.."hooks/maps_u2/original_lighting.lua")
local original_lighting=OriginalPackU2Maps.original_lighting
-- Firestarter-only gameplay/asset rules stay separate from the shared
-- native bank world merge. All standalone Bank Heist job variants use branchbank.
local firestarter = {firestarter_1 = true, firestarter_2 = true, firestarter_3 = true}
local framing = {framing_frame_1 = true, framing_frame_2 = true, framing_frame_3 = true}
local native_bank = {firestarter_3=true, branchbank=true}
local rats = {alex_1=true, alex_2=true, alex_3=true}
dofile(root.."hooks/maps_u2/watchdogs_native.lua")
local watchdogs_native=OriginalPackU2Maps.watchdogs_native
local watchdogs=watchdogs_native.days
dofile(root.."hooks/maps_u2/watchdogs_containers.lua")
local watchdogs_containers=OriginalPackU2Maps.watchdogs_containers
dofile(root.."hooks/maps_u2/watchdogs2_wall.lua")
local watchdogs2_wall=OriginalPackU2Maps.watchdogs2_wall
dofile(root.."hooks/maps_u2/classic_native.lua")
local classic_native=OriginalPackU2Maps.classic_native
local classic=classic_native.levels
dofile(root.."hooks/maps_u2/vlad_geometry.lua")
local vlad_geometry=OriginalPackU2Maps.vlad_geometry
dofile(root.."hooks/maps_u2/four_stores_ceiling.lua")
local four_stores_ceiling=OriginalPackU2Maps.four_stores_ceiling
local function native_merge(id) return native_bank[id] or rats[id] or watchdogs[id] or classic[id] end
local function map_label(id) return classic[id] and classic[id].label or watchdogs[id] and "Watchdogs" or rats[id] and "Rats" or framing[id] and "Framing Frame" or "Firestarter" end
dofile(root.."hooks/maps_u2/rats_native.lua")
local rats_native=OriginalPackU2Maps.rats_native
dofile(root .. "hooks/maps_u2/firestarter_lighting.lua")
local light_ids = OriginalPackU2Maps.firestarter_light_ids or {}
dofile(root .. "hooks/maps_u2/firestarter_interactions.lua")
local fs_interactions = OriginalPackU2Maps.firestarter_interactions
dofile(root.."hooks/maps_u2/firestarter3_native.lua")
local bank_native=OriginalPackU2Maps.firestarter3_native
local W = WorldDefinition
local unit_type = Idstring("unit")
local package = "packages/dyn_resources"
local function note(msg)
    if log then log("[Original Pack U2 maps] "..msg) end
end

-- The 250.1 world and continent packages must load first, including any
-- day/night setting. No native placements have been made at this point.
local insert = W._insert_instances
local function stage_for(self)
    if Application:editor() then return end
    local id = Global.level_data and Global.level_data.level_id or Global.game_settings and Global.game_settings.level_id
    local path = paths[id]
    if path and self:world_dir() == "levels/"..path.."/" then
        return path,id
    end
end
-- A missing decorative unit must not invalidate an entire historical
-- level. Classify only source-authored static plants, editor navigation
-- helpers and the three isolated first-day environment objects. A
-- mission reference, dynamic/wire placement, spawn reference or sequence
-- makes the entire resource required. Never treat walls, doors, loot,
-- cameras, collisions or ordinary mission props as optional.
local function firestarter_optional(self,data,id)
    local referenced,resource_refs,seen = {},{},{}
    local function scan(v)
        if type(v)=="table" then
            if seen[v] then return end
            seen[v]=true
            for _,value in pairs(v) do scan(value) end
        elseif type(v)=="number" then referenced[v]=true
        elseif type(v)=="string" then
            if v:match("^%d+$") then referenced[tonumber(v)]=true end
            if v:match("^units/") or v:match("^core/units/") then resource_refs[v]=true end
        end
    end
    local layers={}
    for name,meta in pairs(data["continents.continents"]) do
        if not self:_continent_editor_only(meta) then
            local layer=data[name.."/"..name..".continent"]
            layers[name]=layer
            local scripts=data[data["mission.mission"][name].file..".mission"]
            for _,script in pairs(scripts) do
                for _,element in ipairs(script.elements or {}) do scan(element.values) end
            end
            for _,kind in ipairs({"statics","dynamics","wires"}) do
                for _,r in ipairs(layer[kind] or {}) do scan(r.unit_data.triggers) end
            end
        end
    end
    local optional,required={},{}
    local function candidate(name,layer,unit_id)
        if name:match("^units/world/vegetation/") or name:match("^units/payday2/vegetation/") or
            ((rats[id] or classic[id]) and name:match("^units/payday2/nature/")) then return true end
        if name=="units/dev_tools/level_tools/ai_coverpoint"
            or name:match("^units/dev_tools/level_tools/navigation_splitter[%w_]*$")
            or name:match("^units/dev_tools/level_tools/navigation_blocker[%w_]*$") then return true end
        if classic[id] and classic_native.optional(id,{unit_id=unit_id,name=name}) then return true end
        -- Rats 1: a single original decorative can (300005) was removed
        -- from the native asset DB. It has no mission links, lights or
        -- triggers. Keep it if installed; never fall back for that can.
        if id=="alex_1" and layer=="interior_01" and unit_id==300005
            and name=="units/world/architecture/secret_stash/props/secret_stash_can_1" then return true end
        if id=="firestarter_1" and layer=="editor_only" and name=="units/test/jocke/plane_black_temp" then return true end
        -- Real 0.1.45 runtime report: this removed airport fixture is
        -- exactly two unreferenced static meshes (100637, 101633).
        -- Neither record has authored lights/projection/interaction or
        -- a mission/sequence reference. The bundled level data is kept;
        -- if the original unit is ever restored, spawn it normally.
        if id=="firestarter_1" and layer=="world"
            and name=="units/payday2/props/air_prop_terminal_lamp_ceiling/air_prop_terminal_lamp_ceiling"
            and (unit_id==100637 or unit_id==101633) then return true end
        return id=="firestarter_1" and layer=="env" and (
            name=="units/test/jocke/oneplanetorulethemall"
            or name=="units/payday2/architecture/air_backdrop/air_backdrop"
            or name=="units/payday2/architecture/air_tower_control/air_ext_tower_control")
    end
    for layer,rows in pairs(layers) do
        for _,kind in ipairs({"statics","dynamics","wires"}) do
            for _,r in ipairs(rows[kind] or {}) do
                local u=r.unit_data
                if kind=="statics" and candidate(u.name,layer,u.unit_id) and not referenced[u.unit_id]
                    and not resource_refs[u.name] and not (u.triggers and next(u.triggers))
                    and not u.delayed_load and not u.projection_light and not u.editable_gui
                    and not u.lights then
                    optional[u.name]=true
                else required[u.name]=true end
            end
        end
    end
    for _,r in ipairs(data["world.world"].wires or {}) do required[r.unit_data.name]=true end
    for name in pairs(required) do optional[name]=nil end
    return optional
end

local function prepare(self,path,id)
    if not (MissionManager and MissionManager._op_u2_mission) then return nil,"mission hook not loaded" end
    local file = path:sub(#"narratives/"+1):gsub("/","_")
    local data = decode(root.."assets/maps_u2/"..file..".u2d",path)
    data._op_original_lighting=original_lighting.capture(data,id)
    if id=="framing_frame_2" then framing2_compat.adapt(data) end
    -- Native modern packages can exclude the historical env/background
    -- continents through world_setting. Load any published matching layer
    -- packages while the engine is still preparing the world; never load
    -- an old Diesel 2 binary .world/.unit.
    local is_fire = firestarter[id] or native_merge(id)
    local label = map_label(id)
    if rats[id] then
        local ok,reason=rats_native.adapt(self,data,id)
        if not ok then return nil,reason end
    elseif watchdogs[id] then
        local ok,reason=watchdogs_native.adapt(self,data,id)
        if not ok then return nil,reason end
        watchdogs_containers.apply(self,data,id)
        watchdogs2_wall.apply(self,data,id)
    elseif classic[id] then
        local ok,reason=classic_native.adapt(self,data,id)
        if not ok then return nil,reason end
        if id=="four_stores" then four_stores_ceiling.apply(self,data,id) end
        local okay,why=vlad_geometry.apply(data,id)
        if not okay then return nil,why end
    end
    if is_fire then
        for name,meta in pairs(data["continents.continents"]) do
            if not self:_continent_editor_only(meta) and not (self._continent_definitions or {})[name] then
                local p = self:world_dir() .. name .. "/" .. name
                if PackageManager.package_exists and PackageManager:package_exists(p) then
                    if PackageManager:package_exists(p .. "_init") then self:_load_continent_init_package(p .. "_init") end
                    self:_load_continent_package(p)
                    note(label.." historical layer package " .. p)
                else
                    note(label.." no matching layer package " .. p .. "; preloading its units individually")
                end
            end
        end
    end
    local dependencies = data.dependencies
    local optional_original = is_fire and firestarter_optional(self,data,id) or {}
    local originals_by_resolved, required_resolved, missing_scenery = {}, {}, {}
    local missing_required={}
    local function skip_optional(original,reason)
        missing_scenery[original]=true
        note(label.." optional original unavailable "..original.." ("..reason..")")
    end
    local function required_missing(name,reason)
        missing_required[#missing_required+1]=name.." ("..reason..")"
    end
    if is_fire then
        dependencies = {}
        local function include(name)
            local resolved = self._replace_names and self._replace_names[name] or name
            if type(resolved)~="string" or resolved=="" then
                if optional_original[name] then skip_optional(name,"native replacement missing")
                else required_missing(name,"native replacement missing") end
                return
            end
            originals_by_resolved[resolved]=originals_by_resolved[resolved] or {}
            originals_by_resolved[resolved][name]=true
            if not optional_original[name] then required_resolved[resolved]=true end
            dependencies[resolved]=true
            if resolved ~= name then note(label.." replacement " .. name .. " -> " .. resolved) end
        end
        for name in pairs(data.dependencies) do include(name) end
        if id=="firestarter_3" then include(bank_native.recording_helper) end
        for _,record in ipairs(data["world.world"].wires or {}) do include(record.unit_data.name) end
    end
    local function unavailable(name,reason)
        if is_fire and not required_resolved[name] and originals_by_resolved[name] then
            for original in pairs(originals_by_resolved[name]) do skip_optional(original,reason) end
        else required_missing(name,reason) end
    end
    local function missing_reason()
        table.sort(missing_required)
        for _,msg in ipairs(missing_required) do note("REQUIRED missing "..msg) end
        return "missing required resources ("..#missing_required.."): "..table.concat(missing_required,"; ")
    end
    local extra,optional = {},{}
    -- Complete the whole DB preflight first, rather than assert on the
    -- first missing asset (SuperBLT logs even caught assertions as FATAL).
    for name in pairs(dependencies) do
        local asset=Idstring(name)
        local asset_failure=OriginalPackU2BigOilUnavailable and OriginalPackU2BigOilUnavailable[name]
        if asset_failure then unavailable(name,asset_failure)
        elseif not PackageManager:has(unit_type,asset) then
            if not DB:has(unit_type,asset) then unavailable(name,"not in database")
            elseif is_fire or not MassUnitManager:can_spawn_unit(asset) then extra[#extra+1]=name end
        end
    end
    if #missing_required>0 then return nil,missing_reason() end
    if is_fire and not native_bank[id] then
        for original in pairs(data.brush) do
            local name=self._massunit_replace_names and self._massunit_replace_names[original] or original
            local asset = Idstring(name)
            if not dependencies[name] and not PackageManager:has(unit_type,asset)
                and not MassUnitManager:can_spawn_unit(asset) and DB:has(unit_type,asset) and not optional[name] then
                extra[#extra+1] = name
                optional[name] = true
            end
        end
    end
    table.sort(extra)
    for i,name in ipairs(extra) do
        local asset=Idstring(name)
        self._op_u2_prepare_step="loading "..name
        managers.dyn_resource:load(unit_type,asset,package,false)
        self._op_u2_resources[#self._op_u2_resources+1]=asset
        if not optional[name] and not PackageManager:has(unit_type,asset) then unavailable(name,"not loaded") end
        if i%32==0 then Application:check_termination() end
    end
    if #missing_required>0 then return nil,missing_reason() end
    local definitions,excluded = {},{}
    for name,meta in pairs(data["continents.continents"]) do
        if self:_continent_editor_only(meta) then
            excluded[name] = true
        else
            local layer=data[name.."/"..name..".continent"]
            if is_fire and next(missing_scenery) then
                local records={}
                for _,r in ipairs(layer.statics or {}) do
                    if not missing_scenery[r.unit_data.name] then records[#records+1]=r
                    end
                end
                layer.statics=records
            end
            definitions[name] = layer
        end
    end
    local env = data["world.world"].environment
    local current = self._definition.environment
    local function available(name)
        return name == "none" or DB:has(Idstring("environment"),Idstring(name))
    end
    if not available(env.environment_values.environment) then
        note("Missing environment "..env.environment_values.environment..", retaining native sky")
        env.environment_values.environment = current.environment_values.environment
    end
    for _,area in ipairs(env.environment_areas) do
        if not available(area.environment) then area.environment = env.environment_values.environment end
    end
    if is_fire then
        local omitted=0
        for _ in pairs(missing_scenery) do omitted=omitted+1 end
        note(label.." preflight accepted; unavailable optional resource types "..omitted)
    end
    if native_bank[id] then
        local merged,portal,stats=bank_native.prepare(self,data,definitions,id)
        if not merged then return nil,portal end
        data._op_bank_native_portal=portal
        data._op_bank_native_stats=stats
        definitions=merged
    end
    return data,definitions,excluded
end

local function release(self)
    if self._op_u2_resources then
        for _,name in ipairs(self._op_u2_resources) do
            managers.dyn_resource:unload(unit_type,name,package,false)
        end
        self._op_u2_resources = nil
    end
end
function W:_insert_instances(...)
    local path,id = stage_for(self)
    if not path then return insert(self,...) end
    self._op_u2_resources = {}
    self._op_u2_prepare_step="decode "..path
    note("SELECT "..id.." / "..path)
    local ok,map,defs,excluded = pcall(prepare,self,path,id)
    if not ok or not map then
        self._op_u2_lighting=nil
        self._op_u2_classic_fallback=id
        OriginalPackU2ClassicFallback=id
        release(self)
        if firestarter[id] then self._op_u2_firestarter_fallback = id end
        if framing[id] then
            self._op_u2_framing_fallback=id
            OriginalPackU2FramingFallback=id
        end
        local reason=ok and defs or map
        note("FALLBACK "..id.." / "..(reason and tostring(reason) or ("native error while "..tostring(self._op_u2_prepare_step))))
        self._op_u2_prepare_step=nil
        return insert(self,...)
    end
    self._op_u2_classic_fallback=nil
    OriginalPackU2ClassicFallback=nil
    self._op_u2_data, self._op_u2_id = map,id
    self._op_u2_lighting=map._op_original_lighting
    self._op_u2_framing_fallback=nil
    OriginalPackU2FramingFallback=nil
    self._op_u2_firestarter_fallback = nil
    self._op_u2_prepare_step=nil
    if native_bank[id] then
        self._definition.portal=map._op_bank_native_portal
        self._continent_definitions=defs
        self._op_bank_native_stats=map._op_bank_native_stats
        local s=self._op_bank_native_stats
        note("BANK_NATIVE native occluder 104326 (-3200,2800,-350), matched "..s.same..
            " / restored "..s.changed.." / removed current "..s.removed..
            " / relocated projectors skipped "..s.projections..
            " / recording helper "..s.recording_helper.." / native massunit and environment")
    elseif classic[id] then
        self._definition.portal=map._op_classic_native_portal
        self._definition.environment=map._op_classic_native_environment
        self._definition.wires=map["world.world"].wires
        self._continent_definitions=defs
        self._op_classic_native_stats=map._op_classic_native_stats
        local s=self._op_classic_native_stats
        note("CLASSIC_NATIVE "..classic[id].key.." matched "..s.same.." / renumbered "..s.renumbered..
            " / restored "..s.restored.." / renamed "..s.renamed.." / current-only removed "..s.removed..
            " / legacy external projection set "..tostring(s.original_lighting).." / relocated projections skipped "..s.projection_skipped)
        if s.sky_fallback then note("CLASSIC_NATIVE original sky unavailable; native sky retained") end
        if id=="four_stores" then
            note("FOUR_STORES_PICKUP_EVENT pku_money (original mission links retained) / special resources aliased "..(s.special_aliases or 0))
        elseif s.pickup_events then note("BIG_OIL_PICKUP_EVENTS pku_folder / pku_weapons (original mission links retained)") end
        if s.unused_robe then note("BIG_OIL_DORMANT_HOSTAGES disabled "..s.unused_robe.." unused robe spawns (no reachable roots)") end
    elseif watchdogs[id] then
        self._definition.portal=map._op_watchdogs_native_portal
        self._definition.wires=map["world.world"].wires
        self._continent_definitions=defs
        self._op_watchdogs_native_stats=map._op_watchdogs_native_stats
        local s=self._op_watchdogs_native_stats
        note("WATCHDOGS_NATIVE matched "..s.same.." / restored "..s.changed.." / moved lights reused "..s.aliases..
            " / renamed "..s.renamed.." / civil resource "..s.civ.." / shield resources "..s.shields.." / current-only removed "..s.removed..
            " / native portal/environment, original brush")
    elseif rats[id] then
        self._definition.portal=map._op_rats_native_portal
        if map._op_rats_native_environment then
            self._definition.environment=map._op_rats_native_environment
        end
        self._definition.wires=map["world.world"].wires
        self._continent_definitions=defs
        self._op_rats_native_stats=map._op_rats_native_stats
        local s=self._op_rats_native_stats
        note("RATS_NATIVE matched "..s.same.." / restored "..s.changed.." / modern bulbs "..s.bulbs..
            " / renamed "..s.renamed.." / sniper resources "..s.snipers.." / current-only removed "..s.removed..
            " / reusable spot textures "..(s.spot_textures or 0).." / relocated projections skipped "..s.projections.." / native portal shapes/environment, original brush")
        if id=="alex_3" then note("RATS_TOWER_SMOKE removed "..(s.tower_smoke or 0)) end
    else
        self._definition = map["world.world"]
        self._continents = map["continents.continents"]
        self._continent_definitions,self._excluded_continents = defs,excluded
    end
    self._op_u2_cover = map["cover_data.cover_data"]
    if firestarter[id] and fs_interactions then fs_interactions.activate(self) end
    note("ACTIVE "..id.." / "..path.." / extra units "..#self._op_u2_resources)
    if native_merge(id) then return insert(self,...) end
end

local serialize = W._serialize_to_script
function W:_serialize_to_script(kind,path)
    local map = self._op_u2_data
    if map and (not native_merge(self._op_u2_id) or kind=="nav_data" or kind=="cover_data" or kind=="mission") then
        local prefix = self:world_dir()
        if path:sub(1,#prefix) == prefix then
            local entry = map[path:sub(#prefix+1).."."..kind]
            if entry then return entry end
        end
    end
    return serialize(self,kind,path)
end
local cover = W.get_cover_data
function W:get_cover_data()
    if self._op_u2_cover then return self._op_u2_cover end
    return cover(self)
end
local mass = W._create_massunit
function W:_create_massunit(data,offset)
    if not self._op_u2_data or native_bank[self._op_u2_id] then return mass(self,data,offset) end
    MassUnitManager:delete_all_units()
    local spawned,missing = 0,0
    for original,records in pairs(self._op_u2_data.brush) do
        local guarded=firestarter[self._op_u2_id] or rats[self._op_u2_id] or watchdogs[self._op_u2_id] or classic[self._op_u2_id]
        local name=guarded and self._massunit_replace_names and self._massunit_replace_names[original] or original
        local asset = Idstring(name)
        if MassUnitManager:can_spawn_unit(asset) and (guarded or DB:has(unit_type,asset)) then
            for _,record in ipairs(records) do
                MassUnitManager:spawn_unit(asset,record[1]+offset,record[2])
                spawned = spawned+1
                if spawned%256 == 0 then Application:check_termination() end
            end
        else
            if guarded then note(map_label(self._op_u2_id).." missing brush "..name.." x"..#records) end
            missing = missing+#records
        end
    end
    note("Brush "..spawned.." / unavailable "..missing)
end

-- Suppress time-of-day overrides on the shared modern stage variants.
local set_env = W._set_environment
function W:_set_environment(name)
    if not self._op_u2_data or (native_merge(self._op_u2_id) and not watchdogs[self._op_u2_id] and not classic[self._op_u2_id]) then return set_env(self,name) end
    if name ~= "none" then
        if classic[self._op_u2_id] then note("CLASSIC_ENV "..tostring(self._op_u2_id).." / "..tostring(name)) end
        managers.viewport:preload_environment(name)
        managers.viewport:set_default_environment(name,nil,nil)
    end
end
local grade = W._set_default_color_grading
function W:_set_default_color_grading(name)
    if not self._op_u2_data or native_merge(self._op_u2_id) then return grade(self,name) end
    managers.environment_controller:set_default_color_grading(name,true)
    managers.environment_controller:refresh_render_settings()
end

-- Original source mask and dome are restored independently of the
-- verified native merge, so no portal/occluder/collision change is needed.
local environment=W._create_environment
if environment then
    function W:_create_environment(data,offset,...)
        local shape,dome=original_lighting.dome(self._op_u2_lighting)
        if shape and dome then
            local copy={}
            for k,v in pairs(data) do copy[k]=v end
            copy.dome_occ_shapes=nil
            local result=environment(self,copy,offset,...)
            managers.environment_controller:set_dome_occ_params(shape.position,Vector3(shape.depth,shape.width,shape.height),dome)
            note("U2_LIGHTING "..self._op_u2_id.." original dome occlusion")
            return result
        end
        return environment(self,data,offset,...)
    end
end

local projection = W._setup_projection_light
function W:_setup_projection_light(unit,data)
    local handled,original=original_lighting.projection(self._op_u2_lighting,data,unit)
    if handled then
        if original then return projection(self,unit,original) end
        return
    end
    if self._op_u2_data and data.projection_light then
        if not unit:get_object(Idstring(data.projection_light)) then return end
        if rats[self._op_u2_id] or watchdogs[self._op_u2_id] or classic[self._op_u2_id] then
            local tex=Idstring("texture")
            local explicit=data.projection_textures and data.projection_textures[data.projection_light]
            local path=explicit or (self._cube_lights_path or self:world_dir()).."cube_lights/"..data.unit_id
            if not DB:has(tex,Idstring(path)) then
                if data.projection_light=="ls_spot" then
                    local round="units/lights/spot_light_projection_textures/spotprojection_07_round_df"
                    if DB:has(tex,Idstring(round)) then
                        data.projection_textures={[data.projection_light]=round}
                        note(map_label(self._op_u2_id).." missing spot texture "..path.." -> "..round)
                    else
                        note(map_label(self._op_u2_id).." unavailable spot texture "..path)
                        return
                    end
                else
                    note(map_label(self._op_u2_id).." unavailable baked projection "..path)
                    return
                end
            end
        end
        local ids = light_ids[self._op_u2_id]
        if ids and not data.projection_textures and not ids[data.unit_id] then
            -- The source has no projection with this ID; do not accidentally
            -- apply an unrelated contemporary light map with a reused ID.
            note("Firestarter original projection absent "..tostring(data.unit_id))
            return
        end
    end
    return projection(self,unit,data)
end
local variations = W._setup_variations
function W:_setup_variations(unit,data)
    if self._op_u2_data and data.mesh_variation and data.mesh_variation ~= "default"
        and not (unit:damage() and unit:damage():has_sequence(data.mesh_variation)) then
        -- Both supplied U2 and 250.1 models have identical triangle
        -- geometry and collision objects, and neither unit defines an
        -- open sequence. These four legacy editor flags are inert.
        if self._op_u2_id=="framing_frame_1" and data.name=="units/payday2/architecture/com_int_gallery/com_int_gallery_wall_painting_4m"
            and data.mesh_variation=="open" and (data.unit_id==100420 or data.unit_id==100421 or data.unit_id==100428 or data.unit_id==100509) then
            if not self._op_framing_open_noted then
                note("FRAMING_GEOMETRY stale original open flags ignored; U2/current wall and collision geometry match")
                self._op_framing_open_noted=true
            end
        else
            note("Missing variation "..data.name.." / "..data.mesh_variation)
        end
        data.mesh_variation = nil
    end
    return variations(self,unit,data)
end

local done, unload = W.init_done, W.unload_packages
function W:init_done(...)
    if (firestarter[self._op_u2_id] or native_merge(self._op_u2_id) or framing[self._op_u2_id]) and self._continent_definitions and self._all_units then
        local total,spawned=0,0
        local audit=(rats[self._op_u2_id] or watchdogs[self._op_u2_id] or classic[self._op_u2_id] or framing[self._op_u2_id]) and {editor=0,delayed=0,network=0,unexplained=0} or nil
        local audit_label=classic[self._op_u2_id] and "CLASSIC" or watchdogs[self._op_u2_id] and "WATCHDOGS" or framing[self._op_u2_id] and "FRAMING" or "RATS"
        for name,layer in pairs(self._continent_definitions) do
            local requested,present,missing = 0,0,0
            for _,record in ipairs(layer.statics or {}) do
                local u = record.unit_data
                total=total+1
                if alive(self._all_units[u.unit_id]) then
                    spawned=spawned+1
                elseif audit then
                    local resolved=self._replace_names and self._replace_names[u.name] or u.name
                    if self._delayed_units and self._delayed_units[u.unit_id] then
                        audit.delayed=audit.delayed+1
                    elseif self._ignore_spawn_list and (self._ignore_spawn_list[Idstring(u.name):key()]
                        or self._ignore_spawn_list[Idstring(resolved):key()]) then
                        audit.editor=audit.editor+1
                    else
                        local network_filtered=false
                        -- Native make_unit already queried this same loaded
                        -- resource on clients; do not inspect absent entries.
                        if not Network:is_server() and PackageManager:has(Idstring("unit"),Idstring(resolved)) then
                            local entry=PackageManager:unit_data(Idstring(resolved))
                            local sync=entry and entry:network_sync()
                            network_filtered=sync and sync~="none" and sync~="client"
                        end
                        if network_filtered then audit.network=audit.network+1
                        else
                            audit.unexplained=audit.unexplained+1
                            if audit.unexplained<=12 then note(audit_label.."_STATIC_UNEXPLAINED "..u.unit_id.." "..u.name) end
                        end
                    end
                end
                if name=="env" or name=="background" or u.name:find("backdrop",1,true) then
                    requested = requested+1
                    if alive(self._all_units[u.unit_id]) then present=present+1
                    else
                        missing=missing+1
                        if missing<=8 then note(map_label(self._op_u2_id).." scenery missing "..name.." "..u.unit_id.." "..u.name) end
                    end
                end
            end
            if requested>0 then note(map_label(self._op_u2_id).." scenery "..name.." "..present.."/"..requested.." (unit presence, not renderer)") end
        end
        note("WORLD_READY "..self._op_u2_id.." / static IDs present "..spawned.."/"..total.." (includes editor-only and network-filtered records)")
        if audit then
            note(audit_label.."_STATIC_AUDIT editor-filtered "..audit.editor.." / delayed "..audit.delayed..
                " / network-filtered "..audit.network.." / unexplained "..audit.unexplained.." / total "..total)
        end
    end
    if self._op_u2_lighting then
        local st=self._op_u2_lighting.stats
        note("U2_LIGHTING "..self._op_u2_id.." baked "..st.baked.." / shared spot "..st.spot
            .." / unavailable original "..st.missing.." / suppressed modern-only "..st.modern_only
            .." / model/placement changed "..st.mismatch.." / light object missing "..st.object_missing.." / light type mismatch "..st.type_mismatch.." (not visual validation)")
    end
    if self._op_u2_id=="watchdogs_2" or self._op_u2_id=="watchdogs_2_day" then
        local ok=pcall(watchdogs2_wall.report,self,self._op_u2_id,note)
        if not ok then note("WATCHDOGS_WALL diagnostic unavailable") end
    end
    self._op_u2_data = nil
    return done(self,...)
end
function W:unload_packages(...)
    if fs_interactions and self._op_fire_interactions then fs_interactions.restore(self) end
    release(self)
    if self._op_u2_classic_fallback then OriginalPackU2ClassicFallback=nil end
    self._op_u2_classic_fallback=nil
    self._op_u2_id, self._op_u2_cover, self._op_u2_data = nil,nil,nil
    self._op_u2_lighting=nil
    self._op_u2_firestarter_fallback = nil
    if self._op_u2_framing_fallback then OriginalPackU2FramingFallback=nil end
    self._op_u2_framing_fallback=nil
    self._op_framing_open_noted=nil
    self._op_bank_native_stats=nil
    self._op_rats_native_stats=nil
    self._op_watchdogs_native_stats=nil
    self._op_classic_native_stats=nil
    self._op_rats3_bus_probe=nil
    return unload(self,...)
end
W._op_u2_world = true

-- Only these three vault-door units and their moving shelves are exempt
-- from modern prop sight detection. The U2 enemy areas and SO completions
-- remain active, as do camera, body, player and loot detection.
local vault = {[100476]=true,[100490]=true,[100421]=true,
               [100408]=true,[103234]=true,[100527]=true}
local assign = W._project_assign_unit_data
function W:_project_assign_unit_data(unit,data)
    assign(self,unit,data)
    if self._op_u2_id == "framing_frame_3" and vault[data.unit_id] and unit.attention then
        local handler = unit:attention()
        if handler and type(handler) == "table" and handler.set_attention then
            handler:set_attention(nil)
            handler.get_attention = function() return nil end
        end
    end
end
