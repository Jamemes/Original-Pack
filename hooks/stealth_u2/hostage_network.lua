-- Reject the original movement RPC without renumbering or replacing any
-- modern messages. IntimitateInteractionExt and CivilianBrain provide
-- separate host-side checks even if a packet lies about the tweak ID.
local native = UnitNetworkHandler and UnitNetworkHandler.sync_interacted
if type(native) == "function" then
    function UnitNetworkHandler:sync_interacted(unit, unit_id, tweak_setting, status, sender, ...)
        if tweak_setting == "hostage_move" or tweak_setting == "hostage_stay" then return end
        return native(self, unit, unit_id, tweak_setting, status, sender, ...)
    end
end
