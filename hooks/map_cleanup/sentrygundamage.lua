-- A drop-in client restores native destroyed-module data through damage:load.
-- Preserve the native dead state and hide the corresponding disabled model.
local native_load = SentryGunDamage.load
function SentryGunDamage:load(save_data, ...)
    native_load(self, save_data, ...)
    if not alive(self._unit) or not self:dead() then return end
    local base = self._unit:base()
    local id = base and base:get_name_id()
    if id == "swat_van_turret_module" or id == "ceiling_turret_module" or id == "crate_turret_module" then
        self._unit:set_visible(false)
    end
end
