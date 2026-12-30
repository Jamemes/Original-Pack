-- Update 2 baseline: 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- Preserve the modern body_armor table layout; restore the old values.
local v = tweak_data.upgrades.values
local p = v.player
p.body_armor.movement = {1, 0.96, 0.92, 0.88, 0.84, 0.8, 0.76}
p.body_armor.dodge = {0, 0, 0, 0, 0, 0, 0}
p.body_armor.stamina = {1, 1, 1, 1, 1, 1, 1}
p.body_armor.armor = {0, 1, 2, 3, 4, 5, 10}
p.armor_movement_penalty = {0.96, 0.92, 0.88, 0.84, 0.8, 0.76}
p.run_speed_multiplier = {1.25}
p.walk_speed_multiplier = {1.25}
p.crouch_speed_multiplier = {1.25}
p.run_dodge_chance = {0.25}
p.passive_dodge_chance = {0.05, 0.15}
p.armor_multiplier = {1.5}
p.passive_armor_multiplier = {1.1, 1.25}
p.armor_regen_timer_multiplier = {0.85}
v.team.armor.regen_time_multiplier = {0.75}
v.team.armor.passive_regen_time_multiplier = {0.9}
p.stamina_multiplier = {2}
v.team.stamina.multiplier = {1.5}
v.team.stamina.passive_multiplier = {1.15, 1.3}
p.stamina_regen_timer_multiplier = {0.75}
p.stamina_regen_multiplier = {1.25}
v.carry.movement_speed_multiplier = {1.5}
local movement = tweak_data.player.movement_state
local speeds = movement.standard.movement.speed
speeds.STANDARD_MAX = 350
speeds.RUNNING_MAX = 575
speeds.CROUCHING_MAX = 225
speeds.STEELSIGHT_MAX = 185
speeds.INAIR_MAX = 185
local stamina = movement.stamina
stamina.STAMINA_INIT = 20
stamina.STAMINA_REGEN_RATE = 3
stamina.STAMINA_DRAIN_RATE = 2
stamina.REGENERATE_TIME = 1
stamina.MIN_STAMINA_THRESHOLD = 4
stamina.JUMP_STAMINA_DRAIN = 2
tweak_data.player.damage.REGENERATE_TIME = SystemInfo:platform() == Idstring("WIN32") and 2.7 or 2

-- U2 default player interval was 0.35 seconds (250.1 defaults to 0.45).
tweak_data.player.damage.MIN_DAMAGE_INTERVAL = 0.35
