-- Ultimate authority for both host and client-originated commands.
-- "stay" and "release" remain usable by native cleanup/rescue code (e.g.
-- a pre-existing objective), never by a player's disabled move/stay UI.
local native = CivilianBrain and CivilianBrain.on_hostage_move_interaction
if type(native) == "function" then
    function CivilianBrain:on_hostage_move_interaction(instigator_unit, command, ...)
        if command == "move" then return false end
        return native(self, instigator_unit, command, ...)
    end
end
