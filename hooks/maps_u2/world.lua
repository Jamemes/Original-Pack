if not WorldDefinition or WorldDefinition._op_u2_world then return end
local root = ModPath
OriginalPackU2Maps = OriginalPackU2Maps or {}
dofile(root.."hooks/maps_u2/worlds.lua")
dofile(root.."hooks/maps_u2/decode.lua")
local paths,decode = OriginalPackU2Maps.paths, OriginalPackU2Maps.decode
-- Firestarter is the only scope of the new compatibility path. Keep the
-- 0.1.43 behavior intact for all other level IDs, including branchbank.
local firestarter = {firestarter_1 = true, firestarter_2 = true, firestarter_3 = true}
dofile(root .. "hooks/maps_u2/firestarter_lighting.lua")
local light_ids = OriginalPackU2Maps.firestarter_light_ids or {}
dofile(root .. "hooks/maps_u2/firestarter_interactions.lua")
local fs_interactions = OriginalPackU2Maps.firestarter_interactions
dofile(root.."hooks/maps_u2/firestarter_bank_visibility.lua")
local bank_visibility=OriginalPackU2Maps.firestarter_bank_visibility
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
        if name:match("^units/world/vegetation/") or name:match("^units/payday2/vegetation/") then return true end
        if name=="units/dev_tools/level_tools/ai_coverpoint"
            or name:match("^units/dev_tools/level_tools/navigation_splitter[%w_]*$")
            or name:match("^units/dev_tools/level_tools/navigation_blocker[%w_]*$") then return true end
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
    -- Native modern packages can exclude the historical env/background
    -- continents through world_setting. Load any published matching layer
    -- packages while the engine is still preparing the world; never load
    -- an old Diesel 2 binary .world/.unit.
    local is_fire = firestarter[id]
    if is_fire then
        for name,meta in pairs(data["continents.continents"]) do
            if not self:_continent_editor_only(meta) and not (self._continent_definitions or {})[name] then
                local p = self:world_dir() .. name .. "/" .. name
                if PackageManager.package_exists and PackageManager:package_exists(p) then
                    if PackageManager:package_exists(p .. "_init") then self:_load_continent_init_package(p .. "_init") end
                    self:_load_continent_package(p)
                    note("Firestarter historical layer package " .. p)
                else
                    note("Firestarter no matching layer package " .. p .. "; preloading its units individually")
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
        note("Firestarter optional original unavailable "..original.." ("..reason..")")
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
            if resolved ~= name then note("Firestarter replacement " .. name .. " -> " .. resolved) end
        end
        for name in pairs(data.dependencies) do include(name) end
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
        if not PackageManager:has(unit_type,asset) then
            if not DB:has(unit_type,asset) then unavailable(name,"not in database")
            elseif is_fire or not MassUnitManager:can_spawn_unit(asset) then extra[#extra+1]=name end
        end
    end
    if #missing_required>0 then return nil,missing_reason() end
    if is_fire then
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
        note("Firestarter preflight accepted; unavailable optional resource types "..omitted)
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
        release(self)
        if firestarter[id] then self._op_u2_firestarter_fallback = id end
        local reason=ok and defs or map
        note("FALLBACK "..id.." / "..(reason and tostring(reason) or ("native error while "..tostring(self._op_u2_prepare_step))))
        self._op_u2_prepare_step=nil
        return insert(self,...)
    end
    self._op_u2_data, self._op_u2_id = map,id
    self._op_u2_firestarter_fallback = nil
    self._op_u2_prepare_step=nil
    self._definition = map["world.world"]
    self._continents = map["continents.continents"]
    self._continent_definitions,self._excluded_continents = defs,excluded
    self._op_u2_cover = map["cover_data.cover_data"]
    if bank_visibility then bank_visibility.configure(self,defs,root,note) end
    if firestarter[id] and fs_interactions then fs_interactions.activate(self) end
    note("ACTIVE "..id.." / "..path.." / extra units "..#self._op_u2_resources)
end

-- Native WorldHolder's legacy load path rebuilds the spatial culling
-- octree after statics and before merge_occluders(5). The modern path
-- normally does not. The U2 transplant replaces its placed world, so
-- run the same engine call at that exact point on Firestarter day 3.
-- No new geometry visibility is forced and no global render setting changes.
local create_world_layer=W.create
function W:create(layer,offset,...)
    local result=create_world_layer(self,layer,offset,...)
    if self._op_u2_id=="firestarter_3" and (layer=="statics" or layer=="all")
        and not self._op_u2_bank_octree_rebuilt and not Application:editor()
        and not (Global and Global.running_slave) then
        local disabled=io.open(root.."disable_firestarter_bank_octree_rebuild.txt","rb")
        if disabled then
            disabled:close()
            note("BANK_RENDER native culling octree rebuild disabled")
        elseif World and World.culling_octree then
            local tree=World:culling_octree()
            if tree and tree.build_tree then
                tree:build_tree()
                self._op_u2_bank_octree_rebuilt=true
                note("BANK_RENDER native culling octree rebuilt before occluder merge")
            else
                note("BANK_RENDER native culling octree rebuild unavailable")
            end
        else
            note("BANK_RENDER native culling octree rebuild unavailable")
        end
    end
    return result
end

-- Keep historical visibility data on disk and the decoded map unchanged;
-- feed filtered groups to the native engine only on the affected stage.
local create_portal=W._create_portal
if create_portal and bank_visibility then
    function W:_create_portal(data,offset)
        return create_portal(self,bank_visibility.portal_data(self,data,note),offset)
    end
end

local serialize = W._serialize_to_script
function W:_serialize_to_script(kind,path)
    local map = self._op_u2_data
    if map then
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
    if not self._op_u2_data then return mass(self,data,offset) end
    MassUnitManager:delete_all_units()
    local spawned,missing = 0,0
    for original,records in pairs(self._op_u2_data.brush) do
        local name=firestarter[self._op_u2_id] and self._massunit_replace_names and self._massunit_replace_names[original] or original
        local asset = Idstring(name)
        if MassUnitManager:can_spawn_unit(asset) and (firestarter[self._op_u2_id] or DB:has(unit_type,asset)) then
            for _,record in ipairs(records) do
                MassUnitManager:spawn_unit(asset,record[1]+offset,record[2])
                spawned = spawned+1
                if spawned%256 == 0 then Application:check_termination() end
            end
        else
            if firestarter[self._op_u2_id] then note("Firestarter missing brush "..name.." x"..#records) end
            missing = missing+#records
        end
    end
    note("Brush "..spawned.." / unavailable "..missing)
end

-- Suppress time-of-day overrides on the shared modern stage variants.
local set_env = W._set_environment
function W:_set_environment(name)
    if not self._op_u2_data then return set_env(self,name) end
    if name ~= "none" then
        managers.viewport:preload_environment(name)
        managers.viewport:set_default_environment(name,nil,nil)
    end
end
local grade = W._set_default_color_grading
function W:_set_default_color_grading(name)
    if not self._op_u2_data then return grade(self,name) end
    managers.environment_controller:set_default_color_grading(name,true)
    managers.environment_controller:refresh_render_settings()
end

local projection = W._setup_projection_light
function W:_setup_projection_light(unit,data)
    if self._op_u2_data and data.projection_light then
        if not unit:get_object(Idstring(data.projection_light)) then return end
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
        note("Missing variation "..data.name.." / "..data.mesh_variation)
        data.mesh_variation = nil
    end
    return variations(self,unit,data)
end

local done, unload = W.init_done, W.unload_packages
function W:init_done(...)
    if firestarter[self._op_u2_id] and self._continent_definitions and self._all_units then
        local total,spawned=0,0
        for name,layer in pairs(self._continent_definitions) do
            local requested,present,missing = 0,0,0
            for _,record in ipairs(layer.statics or {}) do
                local u = record.unit_data
                total=total+1
                if alive(self._all_units[u.unit_id]) then spawned=spawned+1 end
                if name=="env" or name=="background" or u.name:find("backdrop",1,true) then
                    requested = requested+1
                    if alive(self._all_units[u.unit_id]) then present=present+1
                    else
                        missing=missing+1
                        if missing<=8 then note("Firestarter scenery missing "..name.." "..u.unit_id.." "..u.name) end
                    end
                end
            end
            if requested>0 then note("Firestarter scenery "..name.." "..present.."/"..requested.." (unit presence, not renderer)") end
        end
        note("WORLD_READY "..self._op_u2_id.." / static IDs present "..spawned.."/"..total.." (includes editor-only and network-filtered records)")
    end
    if bank_visibility then bank_visibility.report(self,note) end
    self._op_u2_data = nil
    return done(self,...)
end
function W:unload_packages(...)
    if bank_visibility then bank_visibility.restore(self) end
    if fs_interactions and self._op_fire_interactions then fs_interactions.restore(self) end
    release(self)
    self._op_u2_id, self._op_u2_cover, self._op_u2_data = nil,nil,nil
    self._op_u2_firestarter_fallback = nil
    self._op_u2_bank_octree_rebuilt=nil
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
    if bank_visibility then bank_visibility.assigned(self,unit,data) end
    if self._op_u2_id == "framing_frame_3" and vault[data.unit_id] and unit.attention then
        local handler = unit:attention()
        if handler and type(handler) == "table" and handler.set_attention then
            handler:set_attention(nil)
            handler.get_attention = function() return nil end
        end
    end
end
