-- Update 2's ObjectInteractionManager:_update_targeted selected objects by
-- interaction distance, camera dot (>0.9), and interaction axis. Its actual
-- source never raycast for visibility. 250.1 adds _raycheck_ok with
-- interaction_obstruction and the "bag body" ray type.
--
-- Restore only dropped bag/painting pickup visibility. Keep modern native
-- targeting, distance, facing, CarryInteractionExt:can_select, active state,
-- cooldown, zipline checks, timers and multiplayer carry validation. Framed
-- pictures, unbagged loot, doors, deposit points and other objects retain LOS.
local M = ObjectInteractionManager
if not M or type(M._raycheck_ok) ~= "function" or M._op_u2_bag_los then return end
M._op_u2_bag_los = true
local native_raycheck = M._raycheck_ok
local dropped = {carry_drop = true, painting_carry_drop = true}

local function is_carry_interaction(interaction)
    -- Diesel CoreClass.class creates a Lua table whose metatable is its
    -- class; superclass links are ordinary .super tables. Match the actual
    -- pickup class (or a compatible subclass), not just a tweak ID string.
    local carry = _G.CarryInteractionExt
    if not carry or type(interaction) ~= "table" then return false end
    local cls = getmetatable(interaction)
    for _ = 1, 16 do
        if cls == carry then return true end
        if type(cls) ~= "table" then return false end
        cls = rawget(cls, "super")
    end
    return false
end

function M:_raycheck_ok(unit, camera_pos, locator, ...)
    -- VR was not present in U2; preserve native hand/locator safety there.
    if not _G.IS_VR and not locator and alive(unit) then
        local interaction = unit:interaction()
        if interaction and dropped[interaction.tweak_data]
            and is_carry_interaction(interaction) then
            local carry_data = unit:carry_data()
            local carry_id = carry_data and carry_data:carry_id()
            if carry_id and carry_id ~= "" then
                return true
            end
        end
    end
    return native_raycheck(self, unit, camera_pos, locator, ...)
end
