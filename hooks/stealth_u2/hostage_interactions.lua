-- Update 2 tied hostages stay in place. Keep the modern interaction IDs
-- for the network and mission scripts, but never expose a move/stay action.
local function movement_id(id)
    return id == "hostage_move" or id == "hostage_stay"
end

local class = IntimitateInteractionExt
if class then
    -- The subclass inherits these methods in U250.1. Restrict only the two
    -- exact hostage commands; intimidate/tie, trade, convert, pager and
    -- rescue machinery retain their native logic.
    for _, method in ipairs({"can_select", "can_interact", "interact_start", "interact", "sync_interacted"}) do
        local native = class[method]
        if type(native) == "function" then
            class[method] = function(self, ...)
                if movement_id(self.tweak_data) then return false end
                return native(self, ...)
            end
        end
    end

    local native_blocked = class._interact_blocked
    if type(native_blocked) == "function" then
        function class:_interact_blocked(...)
            if movement_id(self.tweak_data) then return true end
            return native_blocked(self, ...)
        end
    end

    local native_active = class.set_active
    if type(native_active) == "function" then
        function class:set_active(active, ...)
            if movement_id(self.tweak_data) then active = false end
            return native_active(self, active, ...)
        end
    end

    local native_tweak = class.set_tweak_data
    if type(native_tweak) == "function" then
        function class:set_tweak_data(id, ...)
            local result = native_tweak(self, id, ...)
            -- CivilianLogicSurrender can set this between tie and activation.
            -- Also clear an already-active prompt when its ID changes.
            if movement_id(id) and self._active and type(native_active) == "function" then
                native_active(self, false, Network:is_server())
            end
            return result
        end
    end
end
