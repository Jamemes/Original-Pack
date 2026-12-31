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

-- Player weapon methods only. Preserve the native entry point for other
-- classes and equipment that is still loaded internally by the modern game.
local function classic_method(name, fn)
    local native = NewRaycastWeaponBase[name]
    NewRaycastWeaponBase[name] = function(self, ...)
        local data = self:weapon_tweak_data()
        if data and data._u2_legacy_weapon_balance then
            return fn(self, data, native, ...)
        end
        return native(self, ...)
    end
end

classic_method("add_ammo", function(self, data, native, ratio, amount)
    if amount ~= nil or (ratio ~= nil and ratio ~= 1) then
        return native(self, ratio, amount)
    end
    local total, limit = self:get_ammo_total(), self:get_ammo_max()
    if total == limit then return false, 0 end
    local pickup = data.AMMO_PICKUP
    local mul = managers.player:upgrade_value("player", "pick_up_ammo_multiplier", 1)
    local gain = math.max(0, math.round(math.lerp(pickup[1] * mul, pickup[2] * mul, math.random())))
    local updated = math.clamp(total + gain, 0, limit)
    self:set_ammo_total(updated)
    -- U2 used success for every non-full weapon, even a zero roll.
    return true, updated - total
end)

classic_method("calculate_ammo_max_per_clip", function(self, data)
    local p = managers.player
    local clip = data.CLIP_AMMO_MAX + p:upgrade_value(self._name_id, "clip_ammo_increase", 0)
    if not self:upgrade_blocked("weapon", "clip_ammo_increase") then
        clip = clip + p:upgrade_value("weapon", "clip_ammo_increase", 0)
    end
    return clip + (self._extra_ammo or 0)
end)

classic_method("replenish", function(self, data)
    local p = managers.player
    local clip = self:calculate_ammo_max_per_clip()
    local mul = p:upgrade_value("player", "extra_ammo_multiplier", 1)
        * p:upgrade_value(data._u2_legacy_category, "extra_ammo_multiplier", 1)
    local total = math.round((data.AMMO_MAX + p:upgrade_value(self._name_id, "clip_amount_increase", 0) * clip) * mul)
    self:set_ammo_max_per_clip(clip)
    self:set_ammo_max(total)
    self:set_ammo_total(total)
    self:set_ammo_remaining_in_clip(clip)
    self._ammo_pickup = data.AMMO_PICKUP
    self:update_damage()
end)

local function delta(category, key)
    return 1 - managers.player:upgrade_value(category, key, 1)
end

local function zero() return 0 end
classic_method("damage_addend", zero)
classic_method("recoil_addend", zero)
classic_method("damage_multiplier", function(self, data)
    local mul = 1 + delta(data._u2_legacy_category, "damage_multiplier") + delta(self._name_id, "damage_multiplier")
    if self._silencer then mul = mul + delta("weapon", "silencer_damage_multiplier") end
    return self:_convert_add_to_mul(mul)
end)

classic_method("recoil_multiplier", function(self, data)
    local cat, p = data._u2_legacy_category, managers.player
    local player = p:player_unit()
    local key = player and player:character_damage():is_suppressed() and "suppression_recoil_multiplier" or "recoil_multiplier"
    local mul = 1 + delta(cat, "recoil_multiplier")
    if p:has_team_category_upgrade(cat, key) then mul = mul + (1 - p:team_upgrade_value(cat, key, 1)) end
    if p:has_team_category_upgrade("weapon", key) then mul = mul + (1 - p:team_upgrade_value("weapon", key, 1)) end
    mul = mul + delta(self._name_id, "recoil_multiplier") + delta("weapon", "passive_recoil_multiplier") + delta("player", "recoil_multiplier")
    if self._silencer then
        mul = mul + delta("weapon", "silencer_recoil_multiplier") + delta(cat, "silencer_recoil_multiplier")
    end
    return self:_convert_add_to_mul(mul)
end)

classic_method("enter_steelsight_speed_multiplier", function(self, data)
    local cat = data._u2_legacy_category
    local mul = 1 + delta(cat, "enter_steelsight_speed_multiplier")
        + (1 - managers.player:temporary_upgrade_value("temporary", "combat_medic_enter_steelsight_speed_multiplier", 1))
        + delta(self._name_id, "enter_steelsight_speed_multiplier")
    if self._silencer then
        mul = mul + delta("weapon", "silencer_enter_steelsight_speed_multiplier") + delta(cat, "silencer_enter_steelsight_speed_multiplier")
    end
    return self:_convert_add_to_mul(mul)
end)

classic_method("reload_speed_multiplier", function(self, data)
    return self:_convert_add_to_mul(1 + delta(data._u2_legacy_category, "reload_speed_multiplier")
        + delta("weapon", "passive_reload_speed_multiplier") + delta(self._name_id, "reload_speed_multiplier"))
end)

local function classic_rate(self, data)
    return self:_convert_add_to_mul(1 + delta(data._u2_legacy_category, "fire_rate_multiplier")
        + delta(self._name_id, "fire_rate_multiplier") + delta("weapon", "fire_rate_multiplier"))
end
classic_method("fire_rate_multiplier", classic_rate)
-- ShotgunBase reads this field directly.
local function cache_rate(self)
    local data = self:weapon_tweak_data()
    if data and data._u2_legacy_weapon_balance and data._u2_legacy_category and managers and managers.player then
        self._fire_rate_multiplier = classic_rate(self, data)
    end
end
Hooks:PostHook(NewRaycastWeaponBase, "_update_stats_values", "Update2.Weapon.Rate", cache_rate)
