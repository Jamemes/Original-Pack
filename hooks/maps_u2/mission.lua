-- Keep MissionManager:parse, :_load_mission_file and :_activate_mission native.
-- Their file table and per-continent scripts must come from the same world.
if not MissionManager or MissionManager._op_u2_mission then return end
local serialize = MissionManager._serialize_to_script
MissionManager._op_u2_mission = true
function MissionManager:_serialize_to_script(kind, path)
    local world = managers.worlddefinition
    local map = world and world._op_u2_data
    if map and kind == "mission" then
        local prefix = world:world_dir()
        if path:sub(1,#prefix) == prefix then
            return assert(map[path:sub(#prefix+1)..".mission"], "U2 missing mission "..path)
        end
    end
    return serialize(self, kind, path)
end
