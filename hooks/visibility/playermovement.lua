-- Update 2 local attention semantics. Modern perk weight multipliers and
-- starting HUD risk offsets did not exist in this version.
function PlayerMovement:_apply_attention_setting_modifications(setting)
	setting.detection = self._unit:base():detection_settings()
end

function PlayerMovement:_feed_suspicion_to_hud()
	-- 0 is a freshly initialized accumulator, not a detection event.
	local ratio = self._suspicion_ratio
	if type(ratio) == "number" and ratio <= 0 then ratio = false end
	managers.hud:set_suspicion(ratio)
end

-- Native 250.1 drops numeric suspicion from non-cool observers. During
-- the restored Rats day 2 casing case, retain native HUD visibility and
-- peer sync, but accept suspicion from the relevant gangster.
local native_on_suspicion = PlayerMovement.on_suspicion
function PlayerMovement:on_suspicion(observer, status)
    if Global and Global.game_settings and Global.game_settings.level_id == "alex_2"
        and Network:is_server() and (type(status) == "number" or status == true)
        and alive(observer) and observer.brain
        and CopLogicBase and CopLogicBase.u2_is_rats2_casing_suspicion then
        local brain = observer:brain()
        local data = brain and brain._logic_data
        if CopLogicBase.u2_is_rats2_casing_suspicion(data, self._unit)
            and data.attention_obj.verified
            and not managers.groupai:state():stealth_hud_disabled() then
            local key = observer:key()
            self._suspicion_debug = self._suspicion_debug or {}
            self._suspicion_debug[key] = {unit = observer, name = observer:name(), status = status}
            self._suspicion = self._suspicion or {}
            if status == true then
                self._suspicion[key] = nil
                if not next(self._suspicion) then self._suspicion = nil end
            else
                self._suspicion[key] = status
            end
            self:_calc_suspicion_ratio_and_sync(observer, status)
            self:_feed_suspicion_to_hud()
            return
        end
    end
    return native_on_suspicion(self, observer, status)
end
