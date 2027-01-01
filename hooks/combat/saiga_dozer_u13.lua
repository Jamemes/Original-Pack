-- U13 Saiga-equipped tanks, without a new character tweak ID.
-- Source: Payday-2-Pre-Update-153 c1b99cd83aa529ee7990fcf8d5a0d32b967a2a25.
-- The original tank ID, spawn groups, native unit and network IDs are unchanged.
if CopMovement._op_u13_saiga_hook then return end
CopMovement._op_u13_saiga_hook = true

local function shallow(t)
    local copy = {}
    for k,v in pairs(t) do copy[k] = v end
    return copy
end

local function saiga_usage(native)
    local row = shallow(native)
    row.aim_delay = {0.1, 0.1}
    row.focus_delay, row.focus_dis = 5, 200
    row.spread, row.miss_dis = 20, 40
    row.RELOAD_SPEED, row.melee_speed, row.melee_dmg = 0.5, 0.7, 6
    row.range = {close=1000, optimal=2000, far=5000}
    row.autofire_rounds = {6, 11}
    row.FALLOFF = {
        {r=500, acc={0.6,0.9}, dmg_mul=1.75, recoil={0.4,0.7}, mode={0,3/7,6/7,1}},
        {r=1000, acc={0.4,0.8}, dmg_mul=1.5, recoil={0.45,0.8}, mode={1/5,3/5,1,1}},
        {r=2000, acc={0.4,0.55}, dmg_mul=1.25, recoil={0.45,0.8}, mode={3/7,5/7,1,1}},
        {r=3000, acc={0.1,0.35}, dmg_mul=1, recoil={1,1.2}, mode={3/5,4/5,1,1}},
        normalized=true
    }
    return row
end

local function patch_weapon(w)
    if w._op_u13_saiga_weapon then return end
    local native = w:weapon_tweak_data()
    local row = shallow(native)
    row.DAMAGE, row.CLIP_AMMO_MAX, row.NR_CLIPS_MAX, row.AMMO_MAX = 5,20,4,80
    row.alert_size, row.suppression = 4500,1.8
    row.auto = shallow(native.auto or {})
    row.auto.fire_rate = 0.14 -- native NPC trigger routines already use this exact rate.
    local old_max, old_total = w:get_ammo_max(), w:get_ammo_total()
    local old_clip_max, old_clip = w:get_ammo_max_per_clip(), w:get_ammo_remaining_in_clip()
    w:set_ammo_max(80)
    w:set_ammo_total(old_total == old_max and 80 or math.min(old_total,80))
    w:set_ammo_max_per_clip(20)
    w:set_ammo_remaining_in_clip(math.min(old_total == old_max and old_clip == old_clip_max and 20 or old_clip,w:get_ammo_total()))
    w._damage, w._alert_size, w._suppression = 5,4500,1.8
    w.weapon_tweak_data = function() return row end
    w._op_u13_saiga_weapon = true
end

local function apply(movement, refresh)
    local unit = movement._unit
    if not alive(unit) then return end
    local base = unit:base()
    if not base or base._tweak_table ~= "tank" then return end
    local inventory = movement._ext_inventory
    local equipped = inventory and inventory:equipped_unit()
    local w = alive(equipped) and equipped:base()
    local is_saiga = w and w._name_id == "saiga_npc"
    local tagged = movement._op_u13_saiga_profile
    if not is_saiga and not tagged then return end

    local damage = movement._ext_damage
    local global = tweak_data.character.tank
    if not damage or not global or not global.weapon then return end
    local native_usage = is_saiga and w:weapon_tweak_data().usage or movement._op_u13_saiga_usage
    if not native_usage or not global.weapon[native_usage] then return end
    if not tagged or refresh then
        local profile = tagged or {}
        for k in pairs(profile) do profile[k] = nil end
        for k,v in pairs(global) do profile[k] = v end
        profile._op_u13_saiga = true
        profile.HEALTH_INIT, profile.headshot_dmg_mul = 275, 275/24
        profile.player_health_scaling_mul = nil
        profile.ecm_vulnerability, profile.deathguard = 0.85, false
        -- Use the engine's real very_slow preset for Saiga tanks only.
        profile.move_speed = deep_clone(tweak_data.character.presets.move_speed.very_slow)
        profile.damage = shallow(global.damage)
        profile.damage.explosion_damage_mul = 1
        profile.weapon = shallow(global.weapon)
        -- Keep modern mandatory usage fields, not a separate tweak-data archetype.
        movement._op_u13_saiga_row = saiga_usage(global.weapon[native_usage])
        movement._op_u13_saiga_usage = native_usage
        local melee = base:melee_weapon()
        local melee_td = tweak_data.weapon.npc_melee and tweak_data.weapon.npc_melee[melee]
        if melee_td and melee_td.damage and melee_td.damage > 0 then
            profile.melee_weapon_dmg_multiplier = 6 / melee_td.damage
        end
        movement._op_u13_saiga_profile = profile
        if not damage._dead then
            local ratio = damage._health / damage._HEALTH_INIT
            ratio = math.max(0,math.min(1,ratio))
            damage._HEALTH_INIT = 275
            damage._HEALTH_INIT_PRECENT = 275 / damage._HEALTH_GRANULARITY
            damage._health, damage._health_ratio = 275 * ratio, ratio
        end
        if not tagged and log then
            log("[Original Pack U13] SAIGA_DOZER_U13 tank/saiga_npc HP=2750 clip=20 move_speed=very_slow")
        end
    end
    local profile = movement._op_u13_saiga_profile
    -- The unit remains a Saiga tank through disarm/unequip. Only the Saiga
    -- weapon uses its historical firing row; other equipped weapons stay U2.
    profile.weapon[native_usage] = is_saiga and movement._op_u13_saiga_row or global.weapon[native_usage]
    base._char_tweak, movement._tweak_data, damage._char_tweak = profile, profile, profile
    if movement._action_common_data then
        movement._action_common_data.char_tweak = profile
    end
    if is_saiga then
        patch_weapon(w)
        movement._reload_speed_multiplier = 0.5
    end
end

local old_inventory = CopMovement.clbk_inventory
function CopMovement:clbk_inventory(unit,event,...)
    if event ~= "shield_equip" and event ~= "shield_unequip" then
        apply(self)
    end
    return old_inventory(self,unit,event,...)
end

local old_post_init = CopMovement.post_init
function CopMovement:post_init(...)
    local result = old_post_init(self,...)
    apply(self)
    return result
end

local old_reload = CopMovement.tweak_data_clbk_reload
function CopMovement:tweak_data_clbk_reload(...)
    local result = old_reload(self,...)
    apply(self,true)
    return result
end
