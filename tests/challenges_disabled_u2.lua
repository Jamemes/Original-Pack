-- Exercise the same entry points used by 250.1 achievement, mission and
-- UI code; saved completions, claimed unlocks and mission graph stay alive.
local function noop() end
local side_effects = {progress=0, popup=0, coins=0, achievements=0, mission=0}
local function effect()
    side_effects.progress=side_effects.progress+1
    return true
end
local function make_class(names)
    local cls = {}
    cls.__index=cls
    for _, name in ipairs(names) do cls[name] = effect end
    cls.save=function(self, out) out.saved = self._global.record end
    cls.load=function(self, data) self._global.record = data.saved end
    cls.has_completed_and_claimed_rewards=function(self) return self._global.record.claimed end
    return cls
end

ChallengeManager = make_class({
    "award", "award_progress", "on_achievement_awarded", "on_achievement_progressed",
    "fetch_challenges", "_fetch_challenges", "_fetch_done_clbk", "activate_challenge",
    "_check_challenge_completed", "on_give_reward", "set_as_rewarded", "_give_reward",
    "on_give_all_rewards", "can_progress_challenges", "can_give_reward",
    "is_choose_weapon_unrewarded", "any_challenge_completed", "any_challenge_rewarded",
    "is_retrieving"
})
ChallengeManager.check_equipped_team = function() return true end
ChallengeManager.check_equipped = function() return true end
ChallengeManager.check_equipped_outfit = function() return true end
ChallengeManager.mission_set_value=function(self, key, v) self._global[key]=v end
ChallengeManager.mission_value=function(self, key) return self._global[key] end
GenericSideJobsManager = make_class({"award"})
SideJobGenericDLCManager = make_class({
    "award", "_update_challenge_progress", "completed_challenge",
    "claim_reward", "_award_reward", "any_challenge_completed"
})
SideJobGenericDLCManager.can_progress = function()return true end
RaidJobsManager = setmetatable({}, SideJobGenericDLCManager)
RaidJobsManager.__index = RaidJobsManager
TangoManager = make_class({
    "award", "_update_challenge_progress", "completed_challenge",
    "claim_reward", "attempt_announce_tango_weapon", "announce_tango_weapon",
    "any_challenge_completed"
})
TangoManager.can_progress = function()return true end
TangoManager.has_unlocked_arbiter = function(self)return self._global.record.claimed end
SideJobEventManager = make_class({
    "award", "register_award_on_mission_end", "award_on_mission_end",
    "_update_challenge_progress", "_update_challenge_collective",
    "_update_challenge_tracking", "_update_challenge_stages", "_update_challenge_choice",
    "completed_challenge", "claim_reward", "_award_reward", "_fetch_community_challenges",
    "_fetch_done_clbk", "_apply_fetched_event_data", "set_event_stage", "any_challenge_completed"
})
SideJobEventManager.get_event_stage = function(self, id) return self._global.event_stage[id] end
SideJobEventManager.aquire_claimed_upgrades = function(self) return self._global.record.claimed end
CustomSafehouseManager = make_class({
    "award", "award_progress", "on_achievement_awarded", "on_achievement_progressed",
    "update_progress", "_update_trophy_progress", "complete_trophy", "complete_daily",
    "reward_daily", "complete_and_reward_daily", "set_active_daily", "accept_daily",
    "can_progress_trophies", "check_if_new_daily_available", "completed_any_trophies",
    "has_completed_daily", "is_daily_new", "completed_trophies"
})
CustomSafehouseManager.add_coins = function(self, n) side_effects.coins=side_effects.coins+n end
HUDManager = make_class({"challenge_popup","safe_house_challenge_popup"})
HUDManager.achievement_popup = function() side_effects.achievements=side_effects.achievements+1 end
HUDManager.custom_ingame_popup = function() side_effects.popup=side_effects.popup+1 end
HUDManager.post_event = function() side_effects.popup=side_effects.popup+1 end

-- Check the hook file itself, not a duplicate policy; repeated requires
-- (native classes are loaded at different boundaries) are supported.
dofile("hooks/challenges_u2/disable.lua")
dofile("hooks/challenges_u2/disable.lua")
dofile("hooks/challenges_u2/hud.lua")
local function instance(c)
    return setmetatable({_global={record={completed=true, claimed=true, progress=4},event_stage={evt=1},award_on_mission_end={"item"}}}, c)
end
local challenge = instance(ChallengeManager)
local generic = instance(GenericSideJobsManager)
local side_job = instance(SideJobGenericDLCManager)
local raid = instance(RaidJobsManager)
local tango = instance(TangoManager)
local event = instance(SideJobEventManager)
local safehouse = instance(CustomSafehouseManager)
local hud = instance(HUDManager)
local managers = { challenge=challenge, generic_side_jobs=generic, event_jobs=event, tango=tango, custom_safehouse=safehouse, hud=hud }

-- Same direct callbacks as AchievmentManager, plus loot/money award paths.
local function real_achievement(id)
    managers.challenge:on_achievement_awarded(id)
    managers.generic_side_jobs:award(id)
    managers.event_jobs:award(id)
    managers.custom_safehouse:on_achievement_awarded(id)
    managers.hud:achievement_popup(id)
end
real_achievement("native_steam_achievement")
managers.challenge:on_achievement_progressed("native_stat", 1)
managers.custom_safehouse:on_achievement_progressed("native_stat", 1)
managers.challenge:award_progress("earn_cash", 12000)
managers.challenge:award_progress("earn_offshore_cash", 10000)
managers.challenge:award("mission_award")
-- Mission graph calls award and then continues to super.on_executed.
local function mission_element(m)
    m:award("collect")
    side_effects.mission=side_effects.mission+1
end
mission_element(generic);mission_element(tango);mission_element(event)
event:register_award_on_mission_end("new")
event:award_on_mission_end()
assert(#event._global.award_on_mission_end==0)
-- Online activation and stage callback are frozen; stage metadata survives
-- and existing claimed upgrade acquisition/lookup isn't intercepted.
challenge:fetch_challenges();challenge:_fetch_challenges()
challenge:_fetch_done_clbk(true,"remote")
local activated, reason=challenge:activate_challenge("new")
assert(activated==false and reason=="disabled")
event:_fetch_community_challenges();event:_fetch_done_clbk("evt",true,{})
event:_apply_fetched_event_data()
event:set_event_stage("evt", 4)
assert(event:get_event_stage("evt")==4)
assert(event:aquire_claimed_upgrades())
for _, m in ipairs({side_job,raid,tango,event}) do
    assert(m:award("test")==nil)
    m:_update_challenge_progress()
    m:completed_challenge()
    m:claim_reward("done", 1)
    assert(m:any_challenge_completed()==false)
    assert(m:has_completed_and_claimed_rewards("done"))
end
event:_update_challenge_collective();event:_update_challenge_tracking()
event:_update_challenge_stages();event:_update_challenge_choice()
assert(tango:has_unlocked_arbiter())
assert(tango:can_progress() and side_job:can_progress())
tango:attempt_announce_tango_weapon();tango:announce_tango_weapon()
challenge:_check_challenge_completed("test")
challenge:on_give_reward();challenge:set_as_rewarded();challenge:on_give_all_rewards()
assert(not challenge:can_give_reward() and not challenge:can_progress_challenges())
assert(not challenge:any_challenge_completed() and not challenge:any_challenge_rewarded())
assert(challenge:check_equipped_team({}) and challenge:check_equipped({}))
challenge:mission_set_value("ordinary_map_flag",true)
assert(challenge:mission_value("ordinary_map_flag"))
-- Safehouse optional challenge completion only; ordinary coin rewards intact.
safehouse:award("daily");safehouse:award_progress("daily",1)
safehouse:update_progress();safehouse:_update_trophy_progress()
safehouse:complete_trophy();safehouse:complete_daily();safehouse:reward_daily()
safehouse:complete_and_reward_daily();safehouse:set_active_daily()
assert(not safehouse:check_if_new_daily_available())
assert(not safehouse:has_completed_daily() and #safehouse:completed_trophies()==0)
safehouse:add_coins(5)
hud:challenge_popup();hud:safe_house_challenge_popup()
hud:custom_ingame_popup()
for _, m in ipairs({challenge,generic,side_job,raid,tango,event,safehouse}) do
    local out = {}
    m:save(out)
    assert(out.saved.completed and out.saved.claimed and out.saved.progress==4)
    m:load(out)
    assert(m._global.record==out.saved)
end
assert(side_effects.progress==0)
assert(side_effects.achievements==1 and side_effects.popup==1 and side_effects.coins==5)
assert(side_effects.mission==3)
print("PASS: modern challenges, Tango/DLC/event awards/claims, daily/trophy progression and challenge popup disabled; native achievement, mission flow, coin income, stage metadata and saved claims preserved")
