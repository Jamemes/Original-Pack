-- U2 player spread formula consumes the legacy spread/recoil lookup values.
-- Modern NewRaycastWeaponBase expects separate X/Y results; the original scalar
-- result is supplied to both axes. Unrelated weapons use the native methods.
local original_spread = NewRaycastWeaponBase._get_spread
local original_range = NewRaycastWeaponBase.weapon_range

function NewRaycastWeaponBase:_get_spread(user_unit, ...)
    local data = self:weapon_tweak_data()
    if not data or not data._u2_legacy_weapon_balance then
        return original_spread(self, user_unit, ...)
    end
    local player = managers.player
    local category = data._u2_legacy_category
    local movement = user_unit and user_unit:movement()
    local state = movement and movement._current_state
    local multiplier = 1
    local function apply(upgrade_category, upgrade)
        multiplier = multiplier + (1 - player:upgrade_value(upgrade_category, upgrade, 1))
    end
    apply("weapon", "spread_multiplier")
    apply(category, "spread_multiplier")
    apply("weapon", self:fire_mode() .. "_spread_multiplier")
    apply(self._name_id, "spread_multiplier")
    if self._silencer then
        apply("weapon", "silencer_spread_multiplier")
        apply(category, "silencer_spread_multiplier")
    end
    if state then
        if state._moving then
            apply(category, "move_spread_multiplier")
            multiplier = multiplier + (1 - (self._spread_moving or 1))
        end
        local spread = data.spread or {}
        local position
        if state.in_steelsight and state:in_steelsight() then
            position = state._moving and "moving_steelsight" or "steelsight"
        else
            apply(category, "hip_fire_spread_multiplier")
            local ducking = state._state_data and state._state_data.ducking
            if ducking then
                position = state._moving and "moving_crouching" or "crouching"
            else
                position = state._moving and "moving_standing" or "standing"
            end
        end
        multiplier = multiplier + (1 - (spread[position] or 1))
    end
    local value = math.max((self._spread or 1) * self:_convert_add_to_mul(multiplier), 0)
    return value, value
end

if original_range then
    function NewRaycastWeaponBase:weapon_range(...)
        local data = self:weapon_tweak_data()
        if data and data._u2_shotgun_range then
            return data._u2_shotgun_range
        end
        return original_range(self, ...)
    end
end


-- Fixed fire modes in the original U2 arsenal. Keep 250.1's firing and
-- network implementations; only remove changing the selected fire mode.
local function legacy_mode(self)
    local data = self:weapon_tweak_data()
    if data and data._u2_legacy_weapon_balance then
        return data.FIRE_MODE == "auto" and "auto" or "single"
    end
end

local function enforce_legacy_mode(self)
    local mode = legacy_mode(self)
    if mode then
        local fixed = Idstring(mode)
        self._fire_mode = fixed
        self._locked_fire_mode = fixed
        self._fire_mode_category = mode
        self._toggable_fire_modes = nil
        self._recorded_fire_modes = nil
    end
    return mode
end

-- Vanilla stat assembly can apply a forced-mode perk or a remembered mode.
-- Reset the finished weapon to its U2 mode, including each rebuild/equip.
Hooks:PostHook(NewRaycastWeaponBase, "init", "Update2.FixedMode.Init", function(self) enforce_legacy_mode(self) end)
Hooks:PostHook(NewRaycastWeaponBase, "_update_stats_values", "Update2.FixedMode.Stats", function(self) enforce_legacy_mode(self) end)

local vanilla_fire_mode = NewRaycastWeaponBase.fire_mode
function NewRaycastWeaponBase:fire_mode(...)
    return enforce_legacy_mode(self) or vanilla_fire_mode(self, ...)
end

local vanilla_can_toggle = NewRaycastWeaponBase.can_toggle_firemode
function NewRaycastWeaponBase:can_toggle_firemode(...)
    if legacy_mode(self) then return false end
    return vanilla_can_toggle(self, ...)
end

local vanilla_toggle = NewRaycastWeaponBase.toggle_firemode
function NewRaycastWeaponBase:toggle_firemode(...)
    if enforce_legacy_mode(self) then return false end
    return vanilla_toggle(self, ...)
end

local vanilla_record = NewRaycastWeaponBase.record_fire_mode
function NewRaycastWeaponBase:record_fire_mode(...)
    if enforce_legacy_mode(self) then return end
    return vanilla_record(self, ...)
end

local vanilla_recorded = NewRaycastWeaponBase.get_recorded_fire_mode
function NewRaycastWeaponBase:get_recorded_fire_mode(...)
    local mode = legacy_mode(self)
    if mode then return Idstring(mode) end
    return vanilla_recorded(self, ...)
end
