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
