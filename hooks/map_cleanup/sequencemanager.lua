-- Native sequence-spawned optional collectibles must be filtered too. Do not
-- replace World:spawn_unit globally; the normal sequence links remain intact.
dofile(ModPath .. "hooks/map_cleanup/unit_policy.lua")
dofile(ModPath .. "hooks/map_cleanup/turret_policy.lua")
local function blocked(name)
    return OriginalPackU2ExcludedCollectible(name) or OriginalPackU2ExcludedTurret(name)
end
local module = core:import("CoreSequenceManager")
local cls = module.SpawnUnitElement
local native_activate = cls.activate_callback
function cls:activate_callback(env, ...)
    if Application:editor() or not self._name then
        return native_activate(self, env, ...)
    end
    local parsed = self._name
    local name = self:run_parsed_func(env, parsed)
    if blocked(name) then
        return nil
    end
    -- Native activate_callback evaluates _name on its very first line.
    -- Reuse the result once (it may be a random/dynamic expression) and
    -- restore the original expression before any nested sequence executes.
    self._name = function()
        self._name = parsed
        return name
    end
    return native_activate(self, env, ...)
end
