-- Preserve mission event/AI setup and all native spawn bookkeeping.
-- Both fixed mission enemies and group-parametric requests use the verified
-- replacement at the final native mission spawn entry point.
dofile(ModPath .. "hooks/no_cloakers/unit_map.lua")
local replace = OriginalPackU2NoCloakerReplace
local native_init = ElementSpawnEnemyDummy.init
local native_value = ElementSpawnEnemyDummy.value
local native_produce = ElementSpawnEnemyDummy.produce

function ElementSpawnEnemyDummy:init(...)
    native_init(self, ...)
    self._enemy_name = replace(self._enemy_name)
end

function ElementSpawnEnemyDummy:value(name, ...)
    local value = native_value(self, name, ...)
    if name == "enemy" then
        return (replace(value))
    end
    return value
end

function ElementSpawnEnemyDummy:produce(params, ...)
    if params and params.name then
        local name, changed = replace(params.name)
        if changed then
            local copy = {}
            for k, v in pairs(params) do copy[k] = v end
            copy.name = name
            params = copy
        end
    end
    return native_produce(self, params, ...)
end
