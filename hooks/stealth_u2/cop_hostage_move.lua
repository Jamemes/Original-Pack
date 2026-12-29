-- Stock U250.1 surrendered cops use hostage_convert, not hostage_move.
-- Preserve intimidation, cuffs, conversion/trade and release; guard a
-- move method if another supported game build supplies it.
local native = CopBrain and CopBrain.on_hostage_move_interaction
if type(native) == "function" then
    function CopBrain:on_hostage_move_interaction(instigator_unit, command, ...)
        if command == "move" then return false end
        return native(self, instigator_unit, command, ...)
    end
end
