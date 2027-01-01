-- Update 2 CopLogicIdle.on_intimidated (2090684d):
-- police_hostage_count() < 1, a single shared police hostage slot.
-- Modern CopLogicIdle uses this GroupAIStateBase predicate instead.
-- Keep its native surrender/exit bookkeeping and skill checks. Civilians
-- and already-converted police are not part of this U2 limit.
function GroupAIStateBase:has_room_for_police_hostage()
    return self:police_hostage_count() < 1
end
