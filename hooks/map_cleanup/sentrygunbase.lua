-- Use the native module deactivation path rather than removing mission
-- references or disabling player-deployed sentries. SWAT/ceiling/crate
-- modules are later-era automatic enemy turrets. Leave dedicated AA and
-- manned objective turrets intact, including the normal escape/armored van.
local excluded = {
    swat_van_turret_module = true,
    ceiling_turret_module = true,
    crate_turret_module = true,
}
local native_activate = SentryGunBase.activate_as_module
function SentryGunBase:activate_as_module(team_type, tweak_table_id, ...)
    if not excluded[tweak_table_id] or team_type == "player" then
        return native_activate(self, team_type, tweak_table_id, ...)
    end
    if self._u2_module_removed then
        if alive(self._unit) then self._unit:set_visible(false) end
        return
    end
    -- Native setup establishes the actual turret registration, health and
    -- parent callback. Disable immediately in the same Lua invocation,
    -- before the next AI update. This preserves turret_destroyed and the
    -- native done_turret_disabled parent sequence without a player kill.
    native_activate(self, team_type, tweak_table_id, ...)
    self._u2_module_removed = true
    local unit = self._unit
    if alive(unit) then
        local damage = unit:character_damage()
        if damage and not damage:dead() then
            damage:disable(unit, "explosion")
        end
        if alive(unit) then unit:set_visible(false) end
    end
end

-- Some map-placed modules begin visible before their activation sequence.
-- Hide the exact SWAT vehicle/ceiling turret models on load; do not remove
-- the van, crate shells, parent hatches, or any manned/AA objective unit.
local modules = {}
for _, name in ipairs({
    "units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret",
    "units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret_hard",
    "units/pd2_dlc_berry/vehicles/gen_turret_ceiling/gen_turret_ceiling",
    "units/pd2_dlc_berry/vehicles/gen_turret_ceiling/gen_turret_ceiling_hard",
    "units/pd2_dlc_drive/vehicles/gen_vehicle_turret_npc/gen_vehicle_turret_npc",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_turret_ceiling",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_turret_ceiling_hard",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_vehicle_turret",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_vehicle_turret_hard",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_turret_ceiling",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_turret_ceiling_hard",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_vehicle_turret",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_vehicle_turret_hard",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_turret_ceiling",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_turret_ceiling_hard",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_vehicle_turret",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_vehicle_turret_hard",
    "units/pd2_dlc_bph/vehicles/bph_turret/bph_turret",
    "units/pd2_dlc_bph/vehicles/bph_turret/bph_turret_hard",
    "units/pd2_dlc_vit/vehicles/vit_turret/vit_turret",
    "units/pd2_dlc_vit/vehicles/vit_turret/vit_turret_hard",
    "units/pd2_dlc_corp/vehicles/corp_turret/corp_turret",
}) do
    modules[Idstring(name):key()] = true
end
local native_post_init = SentryGunBase.post_init
function SentryGunBase:post_init(...)
    native_post_init(self, ...)
    if alive(self._unit) and modules[self._unit:name():key()] then
        self._unit:set_visible(false)
    end
end
