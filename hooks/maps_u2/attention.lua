-- Translate the old override locally. Adding new global attention indices
-- would shift the indices used by the player movement network messages.
if not ElementAIAttention or ElementAIAttention._op_u2_attention then return end
local native = ElementAIAttention._create_override_attention_settings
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
local function descriptor(movement,preset,inside)
    local settings = PlayerMovement._create_attention_setting_from_descriptor(
        movement, inside and suspicious or quiet, preset)
    settings.op_u2_peaceful = true
    settings.op_u2_apartment = inside
    return settings
end
function ElementAIAttention:_create_override_attention_settings(unit)
    local world = managers.worlddefinition
    if world and world._op_u2_id and self._values.override=="pl_enemy_cur_peaceful" then
        return descriptor(unit:movement(),self._values.preset,false)
    end
    return native(self,unit)
end

-- U2 starts Rats 2 already masked. Use the authored apartment volumes
-- independently of their one-shot objective triggers and respect betrayal.
local function in_apartment(mission,pos)
    for id=103883,103886 do
        local area = mission:get_element_by_id(id)
        if area and area:is_inside(pos) then return true end
    end
    return false
end
local update = MissionManager.update
function MissionManager:update(t,dt)
    update(self,t,dt)
    local world = managers.worlddefinition
    if not world or world._op_u2_id ~= "alex_2" or not Network:is_server() then return end
    if world._op_attention_t and t < world._op_attention_t then return end
    world._op_attention_t = t+0.1
    local ai = managers.groupai:state()
    local whisper = ai:whisper_mode()
    for _,player in pairs(ai:all_player_criminals()) do
        local unit = player.unit
        local move = alive(unit) and unit:movement()
        local handler = move and move:attention_handler()
        if handler and handler._overrides then
            local inside = whisper and in_apartment(self,unit:position())
            for id,s in pairs(handler._overrides) do
                if s.op_u2_peaceful then
                    if not whisper then
                        handler:override_attention(id,nil)
                    elseif inside ~= s.op_u2_apartment then
                        handler:override_attention(id,descriptor(move,id,inside))
                    end
                end
            end
        end
    end
end
ElementAIAttention._op_u2_attention = true
