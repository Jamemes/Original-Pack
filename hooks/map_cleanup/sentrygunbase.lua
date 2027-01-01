-- Final guard for old contracts only. No activation, destruction or hiding.
dofile(ModPath .. "hooks/map_cleanup/turret_policy.lua")
local excluded = { swat_van_turret_module = true, ceiling_turret_module = true, crate_turret_module = true }
local native_activate = SentryGunBase.activate_as_module
function SentryGunBase:activate_as_module(team_type, tweak_table_id, ...)
    if team_type ~= "player" and excluded[tweak_table_id] and OriginalPackU2NoTurrets() then
        return
    end
    return native_activate(self, team_type, tweak_table_id, ...)
end
