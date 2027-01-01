-- Disabled in all contracts, with native save structures left intact.
function GageAssignmentManager:can_progress()
    return false
end

function GageAssignmentManager:queue_spawn()
    return nil
end

function GageAssignmentManager:do_spawn()
    return nil
end

function GageAssignmentManager:on_unit_interact()
    return false
end

-- The 250.1 native GageAssignmentBase deletes over-limit packages on host.
-- On drop-in clients use the native hide/deactivation pattern instead of
-- deleting a network-owned unit or ever allowing the package to be picked up.
local native_spawned = GageAssignmentManager.on_unit_spawned
function GageAssignmentManager:on_unit_spawned(unit, ...)
    if not alive(unit) then return false end
    if Network:is_server() or Global.game_settings.single_player then
        return native_spawned(self, unit, ...)
    end
    unit:set_visible(false)
    local interaction = unit:interaction()
    if interaction then interaction:set_active(false) end
    unit:set_enabled(false)
    return false
end

function GageAssignmentManager:get_current_experience_multiplier()
    return 1
end
