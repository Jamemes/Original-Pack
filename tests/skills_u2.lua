Application={digest_value=function(self,v) return v end}
tweak_data={upgrades={values={},definitions={
 cable_tie_quantity={upgrade={synced=true}},
 player_passive_suspicion_bonus={upgrade={}},
 player_suspicion_bonus={upgrade={}},
 player_camouflage_bonus={upgrade={}}
}},skilltree={}}
dofile("hooks/skills/tweakdata.lua")
local u=tweak_data.upgrades
assert(u.values.player.buy_cost_multiplier[2]==0.8)
assert(u.values.player.pick_up_ammo_multiplier[1]==1.75)
assert(u.values.temporary.overkill_damage_multiplier[1][1]==2 and u.values.temporary.overkill_damage_multiplier[1][2]==6)
assert(u.values.trip_mine.quantity_3[1]==3)
assert(u.values.team.stamina==nil) -- delegated movement overlay
assert(u.definitions.cable_tie_quantity.upgrade.synced)
assert(u.definitions.player_long_dis_revive.category=="cooldown")
assert(u.definitions.temporary_no_ammo_cost_2.upgrade.category=="temporary")
assert(u.values.cooldown.long_dis_revive[1][2]==0)
assert(u.ammo_bag_base==4)
local modern_ids={doctor_bag=true,ammo_bag=true,trip_mine=true,sentry_gun=true,ecm_jammer=true,saw=true,body_armor6=true,doctor_bag_amount_increase1=true,extra_ammo_multiplier1=true,ammo_bag_ammo_increase1=true}
local count=0
for _,id in ipairs({"doctor_bag","passive_doctor_bag_interaction_speed_multiplier","team_passive_stamina_multiplier_1","player_passive_intimidate_range_mul","player_passive_convert_enemies_health_multiplier","player_passive_convert_enemies_damage_multiplier","player_convert_enemies_interaction_speed_multiplier","player_passive_empowered_intimidation","passive_player_assets_cost_multiplier","ammo_bag","player_passive_suppression_bonus_1","player_passive_health_multiplier_1","player_passive_suppression_bonus_2","player_passive_health_multiplier_2","weapon_passive_damage_multiplier","player_passive_health_multiplier_3","trip_mine","player_passive_crafting_weapon_multiplier_1","player_passive_crafting_mask_multiplier_1","weapon_passive_recoil_multiplier_1","player_passive_crafting_weapon_multiplier_2","player_passive_crafting_mask_multiplier_2","weapon_passive_headshot_damage_multiplier","player_passive_crafting_weapon_multiplier_3","player_passive_crafting_mask_multiplier_3","weapon_passive_recoil_multiplier_2","player_passive_armor_multiplier_1","team_passive_armor_regen_time_multiplier","ecm_jammer","ecm_jammer_affects_cameras","player_passive_dodge_chance_1","weapon_passive_swap_speed_multiplier_1","player_passive_dodge_chance_2","player_passive_suspicion_bonus","weapon_passive_swap_speed_multiplier_2","player_passive_loot_drop_multiplier","player_buy_cost_multiplier_1","player_buy_cost_multiplier_2","player_sell_cost_multiplier_1","pistol_reload_speed_multiplier","pistol_damage_multiplier","temporary_combat_medic_damage_multiplier1","player_revive_health_boost","player_civ_calming_alerts","player_civ_intimidation_mul","team_pistol_recoil_multiplier","team_weapon_recoil_multiplier","player_assets_cost_multiplier","player_additional_assets","player_intimidate_enemies","player_intimidate_range_mul","player_intimidate_aura","player_xp_multiplier","team_xp_multiplier","player_civilian_reviver","player_civilian_gives_ammo","cable_tie_interact_speed_multiplier","cable_tie_quantity","player_corpse_alarm_pager_bluff","player_marked_enemy_extra_damage","player_stamina_multiplier","team_stamina_multiplier","assault_rifle_reload_speed_multiplier","assault_rifle_move_spread_multiplier","pistol_spread_multiplier","pistol_swap_speed_multiplier","pistol_fire_rate_multiplier","doctor_bag_quantity","doctor_bag_amount_increase1","player_convert_enemies","player_convert_enemies_max_minions_1","player_convert_enemies_health_multiplier","player_convert_enemies_damage_multiplier","player_revive_interaction_speed_multiplier","player_long_dis_revive","player_pistol_revive_from_bleed_out_1","player_pistol_revive_from_bleed_out_2","temporary_no_ammo_cost_1","temporary_no_ammo_cost_2","player_suppression_bonus","player_suppression_mul_2","player_non_special_melee_multiplier","player_melee_damage_multiplier","extra_ammo_multiplier1","player_pick_up_ammo_multiplier","carry_movement_speed_multiplier","carry_throw_distance_multiplier","shotgun_recoil_multiplier","shotgun_damage_multiplier","saw","saw_extra_ammo_multiplier","player_damage_shake_multiplier","player_bleed_out_health_multiplier","player_damage_multiplier_outnumbered","player_damage_dampener_outnumbered","body_armor6","player_shield_knock","shotgun_hip_fire_spread_multiplier","assault_rifle_hip_fire_spread_multiplier","saw_hip_fire_spread_multiplier","pistol_hip_fire_spread_multiplier","smg_hip_fire_spread_multiplier","shotgun_reload_speed_multiplier","shotgun_enter_steelsight_speed_multiplier","player_flashbang_multiplier_1","player_flashbang_multiplier_2","ammo_bag_quantity","ammo_bag_ammo_increase1","player_saw_speed_multiplier_1","saw_lock_damage_multiplier_1","player_saw_speed_multiplier_2","saw_lock_damage_multiplier_2","saw_enemy_slicer","player_primary_weapon_when_downed","player_armor_regen_timer_multiplier","player_melee_damage_health_ratio_multiplier","player_damage_health_ratio_multiplier","player_overkill_damage_multiplier","player_overkill_all_weapons","weapon_clip_ammo_increase_1","weapon_clip_ammo_increase_2","player_armor_multiplier","team_armor_regen_time_multiplier","assault_rifle_enter_steelsight_speed_multiplier","assault_rifle_zoom_increase","trip_mine_explosion_size_multiplier_1","trip_mine_explosion_size_multiplier_2","player_taser_malfunction","player_taser_self_shock","player_drill_fix_interaction_speed_multiplier","player_trip_mine_deploy_time_multiplier_2","player_drill_autorepair","player_sentry_gun_deploy_time_multiplier","trip_mine_can_switch_on_off","trip_mine_sensor_toggle","weapon_single_spread_multiplier","assault_rifle_recoil_multiplier","sentry_gun","sentry_gun_armor_multiplier","sentry_gun_spread_multiplier","sentry_gun_rot_speed_multiplier","sentry_gun_extra_ammo_multiplier_1","sentry_gun_shield","player_drill_speed_multiplier1","player_drill_speed_multiplier2","trip_mine_quantity_increase_2","player_dye_pack_chance_multiplier","player_dye_pack_cash_loss_multiplier","player_drill_alert","player_silent_drill","player_interacting_damage_multiplier","player_steelsight_when_downed","trip_mine_quantity_increase_1","player_trip_mine_deploy_time_multiplier","trip_mine_quantity_increase_3","player_trip_mine_shaped_charge","player_crafting_weapon_multiplier","player_crafting_mask_multiplier","sentry_gun_quantity_increase","sentry_gun_damage_multiplier","ecm_jammer_duration_multiplier","ecm_jammer_can_open_sec_doors","player_stamina_regen_timer_multiplier","player_stamina_regen_multiplier","player_run_dodge_chance","player_run_speed_multiplier","smg_reload_speed_multiplier","smg_recoil_multiplier","carry_interact_speed_multiplier_1","carry_interact_speed_multiplier_2","player_fall_damage_multiplier","player_fall_health_damage_multiplier","player_respawn_time_multiplier","player_suspicion_bonus","player_camouflage_bonus","weapon_special_damage_taken_multiplier","player_corpse_dispose","ecm_jammer_quantity_increase_1","ecm_jammer_duration_multiplier_2","ecm_jammer_feedback_duration_boost_2","player_walk_speed_multiplier","player_crouch_speed_multiplier","player_silent_kill","player_melee_knockdown_mul","player_damage_dampener","player_additional_lives_1","player_cheat_death_chance","ecm_jammer_can_activate_feedback","ecm_jammer_feedback_duration_boost","player_can_strafe_run","player_can_free_run","player_small_loot_multiplier1","player_small_loot_multiplier2","weapon_silencer_damage_multiplier_1","weapon_silencer_damage_multiplier_2","weapon_silencer_recoil_multiplier","weapon_silencer_enter_steelsight_speed_multiplier","weapon_silencer_spread_multiplier","player_loot_drop_multiplier_1","player_loot_drop_multiplier_2","player_pick_lock_easy","player_pick_lock_easy_speed_multiplier","player_pick_lock_hard"}) do
 assert(u.definitions[id] or modern_ids[id],id)
 count=count+1
end
SkillTreeManager={unlock_tree=function(self,t) self.tree_calls=(self.tree_calls or 0)+1 end,unlock=function(self,t,id) self.skill_calls=(self.skill_calls or 0)+1 end}
dofile("hooks/skills/skilltreemanager.lua")
tweak_data.skilltree.tier_unlocks={1,5,10,20,30,40}
tweak_data.skilltree.skills={root={{cost=1}},early={{cost=1},{cost=3}},late={{cost=4}}}
tweak_data.skilltree.trees={{skill="root",tiers={{"early"},{"late"}}}}
local st=setmetatable({_global={trees={{unlocked=false}}},point_count=10,spent=1},{__index=SkillTreeManager})
function st:next_skill_step() return 1 end
function st:points() return self.point_count end
function st:tree_unlocked() return self._global.trees[1].unlocked end
function st:tier_unlocked(tree,tier) return self.spent>=self:tier_cost(tree,tier) end
local affordable=true
managers={money={can_afford_spend_skillpoint=function() return affordable end}}
st:unlock_tree(1);assert(st.tree_calls==1)
st._global.trees[1].unlocked=true
st:unlock(1,"late");assert(not st.skill_calls)
st:unlock(1,"early");assert(st.skill_calls==1)
affordable=false;st:unlock(1,"early");assert(st.skill_calls==1)
PlayerManager={equiptment_upgrade_value=function() return 42 end}
dofile("hooks/skills/playermanager.lua")
local player=setmetatable({},{__index=PlayerManager})
function player:upgrade_value(category,key,default) return ({quantity_1=1,quantity_2=2,quantity_3=3})[key] or default end
assert(player:equiptment_upgrade_value("trip_mine","quantity")==6)
assert(player:equiptment_upgrade_value("ammo_bag","quantity")==42)
PlayerEquipment={use_ammo_bag=function() return true end}
dofile("hooks/skills/playerequipment.lua")
local duration
managers.player={has_category_upgrade=function() return true end,activate_temporary_upgrade=function() end,upgrade_level=function() return 2 end,activate_temporary_property=function(self,key,time) duration=time end}
PlayerEquipment:use_ammo_bag();assert(duration==10)
ECMJammerBase={}
dofile("hooks/skills/ecmjammerbase.lua")
assert(ECMJammerBase.battery_life_multiplier[3]==1.25*1.25)
print("Validated "..count.." old upgrade IDs and skill gates, deployables, legacy effect adapters")

assert(u.ecm_jammer_base_range==1000 and u.ecm_feedback_retrigger_chance==0)
AmmoBagBase={setup=function(self,ammo,level) self._bullet_storm_level=level end,load=function(self,data) self._bullet_storm_level=data.AmmoBagBase.bullet_storm_level end,take_ammo=function(self) return true,self._bullet_storm_level*10 end}
dofile("hooks/skills/ammobagbase.lua")
local bag=setmetatable({},{__index=AmmoBagBase})
bag:setup(1,2);assert(bag._bullet_storm_level==0)
bag:load({AmmoBagBase={bullet_storm_level=3}});assert(bag._bullet_storm_level==0)
bag._bullet_storm_level=2
local taken,storm=bag:take_ammo();assert(taken and storm==false and bag._bullet_storm_level==0)
print("Verified ECM feedback values and no pickup Bulletstorm from local, synced or loaded ammo bags")
