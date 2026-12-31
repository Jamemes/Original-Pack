if not WorldDefinition or WorldDefinition._op_u2_world then return end
local root = ModPath
OriginalPackU2Maps = OriginalPackU2Maps or {}
dofile(root.."hooks/maps_u2/worlds.lua")
dofile(root.."hooks/maps_u2/decode.lua")
local paths,decode = OriginalPackU2Maps.paths, OriginalPackU2Maps.decode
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
local function prepare(self,path)
    assert(MissionManager and MissionManager._op_u2_mission, "mission hook not loaded")
    local file = path:sub(#"narratives/"+1):gsub("/","_")
    local data = decode(root.."assets/maps_u2/"..file..".u2d",path)
    -- Check all names before making any permanent change. Do not feed
    -- unloaded resources into CoreUnit.safe_spawn_unit or :unit_data().
    local extra = {}
    for name in pairs(data.dependencies) do
        local asset = Idstring(name)
        if not PackageManager:has(unit_type,asset) then
            assert(DB:has(unit_type,asset), "unit not in database: "..name)
            if not MassUnitManager:can_spawn_unit(asset) then extra[#extra+1] = name end
        end
    end
    table.sort(extra)
    for i,name in ipairs(extra) do
        local asset = Idstring(name)
        managers.dyn_resource:load(unit_type,asset,package,false)
        self._op_u2_resources[#self._op_u2_resources+1] = asset
        assert(PackageManager:has(unit_type,asset),"unit not loaded: "..name)
        if i%32 == 0 then Application:check_termination() end
    end
    local definitions,excluded = {},{}
    for name,meta in pairs(data["continents.continents"]) do
        if self:_continent_editor_only(meta) then
            excluded[name] = true
        else
            definitions[name] = data[name.."/"..name..".continent"]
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
    local ok,map,defs,excluded = pcall(prepare,self,path)
    if not ok then
        release(self)
        note("FALLBACK "..id.." / "..tostring(map))
        return insert(self,...)
    end
    self._op_u2_data, self._op_u2_id = map,id
    self._definition = map["world.world"]
    self._continents = map["continents.continents"]
    self._continent_definitions,self._excluded_continents = defs,excluded
    self._op_u2_cover = map["cover_data.cover_data"]
    note("ACTIVE "..id.." / "..path.." / extra units "..#self._op_u2_resources)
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
    for name,records in pairs(self._op_u2_data.brush) do
        local asset = Idstring(name)
        if DB:has(unit_type,asset) and MassUnitManager:can_spawn_unit(asset) then
            for _,record in ipairs(records) do
                MassUnitManager:spawn_unit(asset,record[1]+offset,record[2])
                spawned = spawned+1
                if spawned%256 == 0 then Application:check_termination() end
            end
        else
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
    if self._op_u2_data and data.projection_light and not unit:get_object(Idstring(data.projection_light)) then return end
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
    self._op_u2_data = nil
    return done(self,...)
end
function W:unload_packages(...)
    release(self)
    self._op_u2_id, self._op_u2_cover, self._op_u2_data = nil,nil,nil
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
