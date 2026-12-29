-- Use the native networked flashbang unit and lifecycle. U2 had two
-- half-second flight stages, with no extra armed beep/light/countdown.
function QuickFlashGrenade:_state_bounced()
    if self._shoot_position then
        local bounce_point = Vector3()
        mvector3.lerp(bounce_point, self._shoot_position, self._unit:position(), 0.65)
        local sound_source = SoundDevice:create_source("grenade_bounce_source")
        sound_source:set_position(bounce_point)
        sound_source:post_event("grenade_gas_bounce", callback(self, self, "sound_playback_complete_clbk"), sound_source, "end_of_event")
    else
        self._unit:sound_source():post_event("grenade_gas_bounce")
    end
end

function QuickFlashGrenade:_state_armed()
    self._state = 4
    self:_state_detonated()
end

function QuickFlashGrenade:_state_detonated()
    self._beep_t = nil
    local detonate_pos = self._unit:position()
    local range = 1000
    self._unit:sound_source():post_event("flashbang_explosion")
    -- Keep current native visibility ray exclusions for the networked unit.
    local affected, line, travel, linear = self:_chk_dazzle_local_player(detonate_pos, range, {self._unit})
    if affected then
        managers.environment_controller:u2_set_police_flashbang(detonate_pos, line, travel, linear)
        local intensity = math.clamp(1 - (travel or linear) / range, 0.3, 1)
        -- Modern tinnitus duration is already identical; retain accessibility.
        managers.player:player_unit():character_damage():on_flashbanged(intensity, true)
    end
    if Network:is_server() then
        local state = managers.groupai:state()
        state:propagate_alert({"aggression", detonate_pos, 10000, state:get_unit_type_filter("civilians_enemies")})
    end
    self._unit:damage():run_sequence_simple("detonate")
    self:_handle_hiding_and_destroying(true, 7.5)
end

-- U2 had no armed destroyable grenade phase. The native unit can still be
-- cleaned up by preemptive_kill and the server's destruction callback.
function QuickFlashGrenade:on_flashbang_destroyed()
    return
end
