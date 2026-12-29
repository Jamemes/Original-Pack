-- Preserve mission event/AI setup and all native spawn bookkeeping.
-- Both fixed mission enemies and group-parametric requests use the verified
-- replacement at the final native mission spawn entry point.
dofile(ModPath .. "hooks/no_cloakers/unit_map.lua")
local replace = OriginalPackU2NoCloakerReplace
dofile(ModPath .. "hooks/no_cloakers/vent_policy.lua")
local blocked = OriginalPackU2IsVentSpawn
local native_init = ElementSpawnEnemyDummy.init
local native_value = ElementSpawnEnemyDummy.value
local native_produce = ElementSpawnEnemyDummy.produce
local native_enabled = ElementSpawnEnemyDummy.enabled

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
    if blocked(self) then return end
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

-- Ambient per-unit queue checks enabled() before produce(), so a blocked
-- point is skipped and another eligible point can supply the same group.
function ElementSpawnEnemyDummy:enabled(...)
    if blocked(self) then return false end
    return native_enabled(self, ...)
end

-- Leave native on_executed intact, so the blocked spawn still runs the
-- authored element's linked outputs (with its native nil-instigator path).
