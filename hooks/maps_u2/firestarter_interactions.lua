-- Scoped to successfully selected authored Firestarter worlds. The
-- original values are retained from Update 2's TweakData interaction
-- definitions; never replace the whole modern interaction class/table.
OriginalPackU2Maps = OriginalPackU2Maps or {}
local F={}
local lock={category="player",upgrade="pick_lock_easy_speed_multiplier"}
local changes={
    pick_lock_easy={upgrade_timer_multiplier=lock,sound_done="bar_pick_lock_finished"},
    pick_lock_easy_no_skill={upgrade_timer_multiplier=lock},
    pick_lock_hard_no_skill={upgrade_timer_multiplier=lock},
    pick_lock_hard={interact_distance=100},
    open_trunk={timer=0.5},
    pickup_keycard={sound_event="ammo_bag_drop"},
    doctor_bag={upgrade_timer_multiplier={category="doctor_bag",upgrade="interaction_speed_multiplier"}},
    c4_bag={timer=2,icon="equipment_c4"}
}
local clear={
    pick_lock_easy={"is_lockpicking","upgrade_timer_multipliers"},
    pick_lock_easy_no_skill={"is_lockpicking","upgrade_timer_multipliers"},
    pick_lock_hard_no_skill={"is_lockpicking","upgrade_timer_multipliers"},
    pick_lock_hard={"is_lockpicking"},
    open_trunk={"start_active","interact_distance"},
    open_slash_close={"axis","interact_distance"},
    pickup_keycard={"sound_done","requires_mask_off_upgrade","blocked_hint"},
    money_wrap_single_bundle={"requires_mask_off_upgrade"},
    diamond_pickup={"requires_mask_off_upgrade"},
    safe_loot_pickup={"requires_mask_off_upgrade"},
    stash_server_pickup={"interact_distance"},
    take_confidential_folder_event={"timer"},
    transformer_box={"sound_start","sound_interupt","sound_done"},
    thermite={"timer"},
    drill_jammed={"block_upgrade"},
    lance_jammed={"block_upgrade"},
    corpse_alarm_pager={"interact_dont_interupt_on_distance","upgrade_timer_multiplier","contour_preset","contour_preset_selected","contour_flash_interval","cancel_text_add"},
    corpse_dispose={"no_contour","upgrade_timer_multiplier"},
    ammo_bag={"upgrade_timer_multiplier"},
    doctor_bag={"upgrade_timer_multipliers"},
    c4_bag={}
}
function F.activate(world)
    if not (tweak_data and tweak_data.interaction) or world._op_fire_interactions then return end
    local settings=tweak_data.interaction
    local saved={}
    for id,keys in pairs(clear) do
        local old=settings[id]
        if type(old)=="table" then
            local active={}
            for k,v in pairs(old) do active[k]=v end
            for _,k in ipairs(keys) do active[k]=nil end
            for k,v in pairs(changes[id] or {}) do active[k]=v end
            if id=="open_slash_close" and managers.localization and managers.localization.exists
                and managers.localization:exists("hud_int_open_slash_close") then
                active.text_id="hud_int_open_slash_close"
            end
            saved[id]={old=old,active=active}
        end
    end
    world._op_fire_interactions=saved
    for id,row in pairs(saved) do settings[id]=row.active end
end
function F.restore(world)
    local settings=tweak_data and tweak_data.interaction
    for id,row in pairs(world._op_fire_interactions or {}) do
        if settings and settings[id]==row.active then settings[id]=row.old end
    end
    world._op_fire_interactions=nil
end
OriginalPackU2Maps.firestarter_interactions=F
