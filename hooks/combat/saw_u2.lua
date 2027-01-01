-- Update 2 saw lock damage / blade consumption.
-- Original source: 2090684dc27796d60f023a2ddd7d9ef0c1bb120b
-- Modern native raycast, collision, sound, statistics and lock netcode remain.
if not SawWeaponBase or not SawHit or SawWeaponBase._op_u2_saw then return end
SawWeaponBase._op_u2_saw = true

local unpack_values = table.unpack or unpack
local function pack(...) return {n=select("#",...),...} end

-- U2 multiplies only damage_lock by four (after the lock skill multiplier).
-- The modern SawHit callback retains the same upgrade query but dropped x4.
-- Scope the factor to that single callback so normal damage, HUD skill values,
-- and remote sync_body_damage_lock handling keep their native behavior.
local native_collision = SawHit.on_collision
function SawHit:on_collision(col_ray,weapon_unit,user_unit,damage,...)
    local player = managers and managers.player
    if not player or not player.upgrade_value then
        return native_collision(self,col_ray,weapon_unit,user_unit,damage,...)
    end
    local saved = rawget(player,"upgrade_value")
    local original = player.upgrade_value
    player.upgrade_value = function(ext,category,upgrade,...)
        local value = original(ext,category,upgrade,...)
        if category == "saw" and upgrade == "lock_damage_multiplier" then
            return value * 4
        end
        return value
    end
    local result = pack(pcall(native_collision,self,col_ray,weapon_unit,user_unit,damage,...))
    player.upgrade_value = saved
    if not result[1] then error(result[2],0) end
    return unpack_values(result,2,result.n)
end

-- The old saw spent 5 + ceil(random * 10) units on a lock/object,
-- and 15 (10 with the enemy slicer skill) + the same random roll on an NPC.
-- Use the current _fire_raycast result and all the original U2 cost rules.
function SawWeaponBase:fire(from_pos,direction,dmg_mul,shoot_player,spread_mul,autohit_mul,suppr_mul,target_unit)
    if self:get_ammo_remaining_in_clip() == 0 then return end
    local user_unit = self._setup.user_unit
    local ray_res,hit_something = self:_fire_raycast(user_unit,from_pos,direction,dmg_mul,shoot_player,
        spread_mul,autohit_mul,suppr_mul,target_unit)
    if hit_something then
        self:_start_sawing_effect()
        local ammo_usage = 5
        if ray_res.hit_enemy then
            ammo_usage = managers.player:has_category_upgrade("saw","enemy_slicer") and 10 or 15
        end
        ammo_usage = ammo_usage + math.ceil(math.random()*10)
        self:set_ammo_remaining_in_clip(math.max(self:get_ammo_remaining_in_clip()-ammo_usage,0))
        self:set_ammo_total(math.max(self:get_ammo_total()-ammo_usage,0))
        self:_check_ammo_total(user_unit)
    else
        self:_stop_sawing_effect()
    end
    if self._alert_events and ray_res.rays then
        self._alert_size = hit_something and self._hit_alert_size or self._no_hit_alert_size
        self._current_stats.alert_size = self._alert_size
        self:_check_alert(ray_res.rays,from_pos,direction,user_unit)
    end
    return ray_res
end
