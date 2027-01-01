-- Rats day 2 uses the original per-player attention override graph, not
-- 250.1's neutral-team startup element (the native element 104059 occupies
-- the same ID as U2's standing attention override). Install that override
-- before the first AI query, even before the old 0.1s area poll runs.
if not MissionManager or MissionManager._op_u2_rats_attention then return end
MissionManager._op_u2_rats_attention = true

local presets = {
    "pl_mask_on_foe_combatant_whisper_mode_stand",
    "pl_mask_on_foe_combatant_whisper_mode_crouch"
}
local quiet = {
    reaction="REACT_CURIOUS", filter="all_enemy", max_range=600,
    notice_delay_mul=0.5, verification_interval=2, release_delay=1,
    duration={1.5,3.5}, pause={25,50}, notice_requires_FOV=true
}
local suspicious = {
    reaction="REACT_SUSPICIOUS", filter="gangster", max_range=600,
    suspicion_range=500, suspicion_duration=5.5, turn_around_range=250,
    uncover_range=90, notice_delay_mul=0.3, verification_interval=0.02,
    release_delay=2, notice_requires_FOV=true
}
local function active_world()
    local world = managers and managers.worlddefinition
    return world and world._op_u2_id == "alex_2" and Network:is_server() and world or nil
end
local function descriptor(movement,preset,inside)
    local settings = PlayerMovement._create_attention_setting_from_descriptor(
        movement, inside and suspicious or quiet, preset)
    settings.op_u2_peaceful = true
    settings.op_u2_apartment = inside
    return settings
end
local function in_apartment(mission,pos)
    if not mission or not pos then return false end
    for id=103883,103886 do
        local area = mission:get_element_by_id(id)
        if area and area.is_inside and area:is_inside(pos) then return true end
    end
    return false
end
local function state_for(world, unit)
    world._op_rats_attention = world._op_rats_attention or setmetatable({}, {__mode="k"})
    local state = world._op_rats_attention[unit]
    if not state then
        state = {}
        world._op_rats_attention[unit] = state
    end
    return state
end
local function native_hostility(mission)
    if not mission then return false end
    -- The original global hostile area is enabled by the authored scared/
    -- betrayal graph. Do not wait for its next per-player area poll.
    local area = mission:get_element_by_id(104058)
    return area and area.enabled and area:enabled() or false
end
local function apply(unit, mission, world, whisper)
    if not alive(unit) or not unit.movement then return end
    local move = unit:movement()
    local handler = move and move:attention_handler()
    if not handler or not handler.override_attention then return end
    local state = state_for(world,unit)
    if not whisper or native_hostility(mission) or state.released then
        if state.handler then
            for _,preset in ipairs(presets) do state.handler:override_attention(preset,nil) end
        end
        state.handler,state.inside = nil,nil
        return
    end
    local inside = in_apartment(mission,unit:position())
    if state.handler == handler and state.inside == inside then return end
    state.handler,state.inside = handler,inside
    for _,preset in ipairs(presets) do
        handler:override_attention(preset,descriptor(move,preset,inside))
    end
end
local function update_attention(mission, ai)
    local world = active_world()
    if not world or not ai or not ai.all_player_criminals then return end
    local whisper = ai:whisper_mode()
    for _,player in pairs(ai:all_player_criminals()) do
        apply(player.unit,mission,world,whisper)
    end
end
-- Called synchronously by CopLogicBase before obtaining AI attention
-- candidates. This closes the gap at spawn, on a late join and after a
-- player state transition. No changes on native/fallback or other maps.
function OriginalPackU2RatsUpdateAttention(ai)
    update_attention(managers and managers.mission, ai)
end
local function install_element_hooks()
    local cls = ElementAIAttention
    if not cls or cls._op_u2_attention then return end
    local native = cls._create_override_attention_settings
    local native_apply = cls._apply_attention_on_unit
    function cls:_create_override_attention_settings(unit)
        if active_world() and self._values.override=="pl_enemy_cur_peaceful" then
            return descriptor(unit:movement(),self._values.preset,
                in_apartment(managers.mission,unit:position()))
        end
        return native(self,unit)
    end
    function cls:_apply_attention_on_unit(unit,handler)
        local world = active_world()
        if world and alive(unit) and self._values.operation=="override" then
            -- The two original restricted/hostile nodes remove the
            -- overrides. Record this so the early gate cannot restore
            -- them after a legitimate authored breach or betrayal.
            if self._id == 104066 or self._id == 104067 then
                state_for(world,unit).released = true
            elseif self._id == 104059 or self._id == 104060 then
                local state = state_for(world,unit)
                if state.released then return end
            end
        end
        return native_apply(self,unit,handler)
    end
    cls._op_u2_attention = true
end
-- Some builds load the authored element class during parse; don't make
-- mission-wide update/early gate conditional on that class already existing.
install_element_hooks()
local native_parse = MissionManager.parse
if native_parse then
    function MissionManager:parse(...)
        if active_world() and not ElementAIAttention then
            require("lib/managers/mission/elementaiattention")
        end
        install_element_hooks()
        local result = native_parse(self,...)
        install_element_hooks()
        return result
    end
end
local update = MissionManager.update
function MissionManager:update(t,dt)
    install_element_hooks()
    update(self,t,dt)
    update_attention(self, managers.groupai and managers.groupai:state())
end
