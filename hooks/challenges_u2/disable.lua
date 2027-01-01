-- Disable post-U2 challenges and side jobs at their own manager boundaries.
-- Do not replace managers, challenge definitions, save/load, mission-value
-- flags, equipment checks, or claimed reward queries: modern maps and ordinary
-- achievements still rely on them.
local function noop() end
local function no() return false end
local function stop(class_table, names, replacement)
    if not class_table then return end
    for _, name in ipairs(names) do
        if type(class_table[name]) == "function" then
            class_table[name] = replacement or noop
        end
    end
end

if ChallengeManager then
    stop(ChallengeManager, {
        "award", "award_progress", "on_achievement_awarded", "on_achievement_progressed",
        "fetch_challenges", "_fetch_challenges", "_fetch_done_clbk",
        "on_give_reward", "set_as_rewarded", "on_give_all_rewards", "_give_reward"
    })
    stop(ChallengeManager, {
        "can_progress_challenges", "_check_challenge_completed", "can_give_reward",
        "is_choose_weapon_unrewarded", "any_challenge_completed", "any_challenge_rewarded",
        "is_retrieving"
    }, no)
    if type(ChallengeManager.activate_challenge) == "function" then
        function ChallengeManager:activate_challenge()
            return false, "disabled"
        end
    end
end

-- Generic DLC manager is also the base class of RaidJobsManager; its
-- subclasses inherit these hooks. Keep registered manager lists intact.
stop(GenericSideJobsManager, {"award"})
stop(SideJobGenericDLCManager, {
    "award", "_update_challenge_progress", "completed_challenge", "claim_reward", "_award_reward"
})
stop(SideJobGenericDLCManager, {"any_challenge_completed"}, no)

-- Arbiter/Tango has a separate native manager and distinct mission elements.
-- Do not change can_progress: native queries also use it for existing
-- unlocked/claimed weapon checks (not just awarding).
stop(TangoManager, {
    "award", "_update_challenge_progress", "completed_challenge", "claim_reward",
    "attempt_announce_tango_weapon", "announce_tango_weapon"
})
stop(TangoManager, {"any_challenge_completed"}, no)

if SideJobEventManager then
    stop(SideJobEventManager, {
        "award", "register_award_on_mission_end",
        "_update_challenge_progress", "_update_challenge_collective",
        "_update_challenge_tracking", "_update_challenge_stages", "_update_challenge_choice",
        "completed_challenge", "claim_reward", "_award_reward",
        -- Online event completion can mutate progress during boot and save
        -- load, even without an ordinary mission award.
        "_fetch_community_challenges", "_fetch_done_clbk", "_apply_fetched_event_data"
    })
    stop(SideJobEventManager, {"any_challenge_completed"}, no)
    if type(SideJobEventManager.award_on_mission_end) == "function" then
        function SideJobEventManager:award_on_mission_end()
            -- Existing pending awards are transient, not completed save data.
            if self._global then self._global.award_on_mission_end = {} end
        end
    end
    if type(SideJobEventManager.set_event_stage) == "function" then
        function SideJobEventManager:set_event_stage(event_id, stage)
            -- The native setter also completes objectives and revokes
            -- upgrades. Preserve stage metadata without those side effects.
            if self._global and self._global.event_stage then
                self._global.event_stage[event_id] = stage
            end
        end
    end
end

-- Safehouse daily/trophy completion uses separate achievement callbacks.
-- Freeze those optional modern rewards only, leaving normal coin income,
-- the safehouse map, trophy/room records, and the Uno story/ending logic.
stop(CustomSafehouseManager, {
    "award", "award_progress", "on_achievement_awarded", "on_achievement_progressed",
    "update_progress", "_update_trophy_progress", "complete_trophy",
    "complete_daily", "reward_daily", "complete_and_reward_daily",
    "set_active_daily", "accept_daily"
})
stop(CustomSafehouseManager, {
    "can_progress_trophies", "check_if_new_daily_available",
    "completed_any_trophies", "has_completed_daily", "is_daily_new"
}, no)
if CustomSafehouseManager and type(CustomSafehouseManager.completed_trophies) == "function" then
    function CustomSafehouseManager:completed_trophies() return {} end
end

