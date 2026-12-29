-- Modern assault movement randomly tries smoke or flash first. U2 always
-- tried flash first; keep native nav-link geometry and synchronization.
local native_smoke = GroupAIStateBesiege._chk_group_use_smoke_grenade
function GroupAIStateBesiege:_chk_group_use_smoke_grenade(group, task_data, detonate_pos)
    if self._tweak_data and self._tweak_data._u2_legacy_waves and task_data.use_smoke then
        if self:_chk_group_use_flash_grenade(group, task_data, detonate_pos) then
            return true
        end
    end
    return native_smoke(self, group, task_data, detonate_pos)
end
