-- Native chance gates must never be raised above zero on old contracts.
-- Preserve the failed-roll branch and every other authored mission element.
dofile(ModPath .. "hooks/map_cleanup/turret_policy.lua")
if not MissionManager or MissionManager._u2_turret_mission then return end
MissionManager._u2_turret_mission = true
local native = MissionManager._serialize_to_script
local function copy(t)
    local result = {}
    for key, value in pairs(t) do result[key] = value end
    return result
end
local function turret_chance(element)
    if element.class ~= "ElementLogicChance" then return false end
    local name = string.lower(element.editor_name or "")
    return name:find("turret",1,true) and not name:find("aa_",1,true) and not name:find("manned",1,true)
end
local sequences = {turret_spawn=true,turret_activate=true,spawn_turret=true,main_turret_spawn=true}
function MissionManager:_serialize_to_script(kind, path, ...)
    local data = native(self, kind, path, ...)
    if kind ~= "mission" or type(data) ~= "table" or not OriginalPackU2NoTurrets()
        or (Application and Application:editor()) then return data end
    local result = copy(data)
    for name, script in pairs(data) do
        if type(script) == "table" and type(script.elements) == "table" then
            local blocked = {}
            for _, element in ipairs(script.elements) do
                if turret_chance(element) then blocked[element.id] = true end
            end
            local patched = copy(script)
            patched.elements = copy(script.elements)
            result[name] = patched
            for index, element in ipairs(script.elements) do
                local values = element.values
                if type(values) == "table" then
                    local next_values
                    if blocked[element.id] then
                        next_values = copy(values)
                        next_values.chance = 0
                    elseif element.class == "ElementLogicChanceOperator" and type(values.elements) == "table" then
                        local kept = {}
                        for _, id in ipairs(values.elements) do
                            if not blocked[id] then kept[#kept+1] = id end
                        end
                        if #kept ~= #values.elements then
                            next_values = copy(values)
                            next_values.elements = kept
                        end
                    elseif element.class == "ElementUnitSequence" and type(values.trigger_list) == "table" then
                        local kept = {}
                        for _, trigger in ipairs(values.trigger_list) do
                            if not sequences[trigger.notify_unit_sequence] then kept[#kept+1] = trigger end
                        end
                        if #kept ~= #values.trigger_list then
                            next_values = copy(values)
                            next_values.trigger_list = kept
                            if #kept == 0 then next_values.enabled = false end
                        end
                    elseif element.class == "ElementSpawnUnit" and OriginalPackU2ExcludedTurret(values.unit_name) then
                        next_values = copy(values)
                        next_values.unit_name = "none"
                    end
                    if next_values then
                        local next_element = copy(element)
                        next_element.values = next_values
                        patched.elements[index] = next_element
                    end
                end
            end
        end
    end
    return result
end
