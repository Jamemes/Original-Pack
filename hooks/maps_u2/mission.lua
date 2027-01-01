-- Keep MissionManager:parse, :_load_mission_file and :_activate_mission native.
-- Their file table and per-continent scripts must come from the same world.
if not MissionManager or MissionManager._op_u2_mission then return end
local serialize = MissionManager._serialize_to_script
MissionManager._op_u2_mission = true

local function copy(t)
    local result = {}
    for k,v in pairs(t) do result[k] = v end
    return result
end

-- U2 CopMovement:_post_init left new enemies cool until weapons_hot,
-- even while the initial GroupAI whisper flag was false. Diesel 3's
-- native CopMovement:_post_init instead immediately uncools them in that
-- situation, emitting an alerted mission event and a red suspicion mark.
-- The original 101133 player-spawn trigger spawns the gangsters through
-- 104228 BEFORE its third link enables whisper (102187). Match 250.1's
-- exact compatibility ordering: whisper ON at script startup, not after
-- spawning those units. Preserve the original alarm/whisper OFF graph.
local function rats2_startup(scripts)
    for name,script in pairs(scripts) do
        if type(script)=="table" and type(script.elements)=="table" then
            local spawn_index,on_index
            for i,e in ipairs(script.elements) do
                if e.id==101133 and e.class=="ElementAreaTrigger" and e.editor_name=="player_spawned_trigger" then
                    spawn_index=i
                elseif e.id==102187 and e.class=="ElementWhisperState" and e.editor_name=="whisperStateON" then
                    on_index=i
                end
            end
            if spawn_index and on_index then
                local spawn,on=script.elements[spawn_index],script.elements[on_index]
                local links=spawn.values.on_executed
                if on.values.state~=true or on.values.execute_on_startup~=false
                    or #links~=3 or links[1].id~=101134 or links[2].id~=104228 or links[3].id~=102187 then
                    return scripts
                end
                local result,changed=copy(scripts),copy(script)
                changed.elements=copy(script.elements)
                result[name]=changed
                local new_spawn,new_on=copy(spawn),copy(on)
                new_spawn.values,new_on.values=copy(spawn.values),copy(on.values)
                new_spawn.values.on_executed={links[1],links[2]}
                new_on.values.execute_on_startup=true
                new_on.values.disable_hud=false
                changed.elements[spawn_index],changed.elements[on_index]=new_spawn,new_on
                if type(log)=="function" then log("[Original Pack U2 maps] RATS_ATTENTION whisper enabled at mission startup before gangster spawn") end
                return result
            end
        end
    end
    return scripts
end
-- Update 2 predates Mute Contractor VO. The native 250.1 Rats mission marks
-- precisely these six original ingredient instruction elements non-mutable.
-- Copy those compatibility flags onto the historical script before instantiation.
-- No global dialog whitelist or alteration to Lab Rats/other contracts.
local rats1_essential_dialogue={
    [100315]="pln_rt1_20", [100316]="pln_rt1_20",
    [100317]="pln_rt1_22", [100318]="pln_rt1_22",
    [100319]="pln_rt1_24", [100320]="pln_rt1_24"
}
local function rats1_cooking_dialogue(scripts)
    local src=scripts.default
    if type(src)~="table" or type(src.elements)~="table" then return scripts end
    local result,script,elements=copy(scripts),copy(src),copy(src.elements)
    local changed=0
    for i,e in ipairs(src.elements) do
        local expected=rats1_essential_dialogue[e.id]
        if expected and e.class=="ElementDialogue" and e.values.dialogue==expected
            and e.values.can_not_be_muted~=true then
            local patched=copy(e)
            patched.values=copy(e.values)
            patched.values.can_not_be_muted=true
            elements[i]=patched
            changed=changed+1
        end
    end
    if changed==0 then return scripts end
    script.elements=elements
    result.default=script
    if type(log)=="function" then
        log("[Original Pack U2 maps] RATS_COOKING_VO non-mutable instructions "..changed.."/6")
    end
    return result
end

-- U2 and 250.1 TeamAIMovement:_post_init both leave bots unmasked
-- only if whisper mode is already active. Framing Frame 2 originally
-- enabled whisper when a player entered 101687; modern team AI can spawn
-- before that first area update. Run the original whisper element at
-- mission activation (before GameSetup's player/team-AI spawn).
-- Keep the original link but make the initial enable one-shot: it must
-- not turn stealth back on after the authored alarm/ambush.
local function framing2_casing(scripts)
    local src=scripts.default
    if type(src)~="table" or type(src.elements)~="table" then return scripts end
    local area,whisper,index
    for i,e in ipairs(src.elements) do
        if e.id==101687 then area=e
        elseif e.id==102989 then whisper,index=e,i end
    end
    if not area or area.class~="ElementAreaTrigger" or area.editor_name~="trigger_area_001"
        or not whisper or whisper.class~="ElementWhisperState" or whisper.editor_name~="func_whisper_state_003" then return scripts end
    local v=whisper.values
    local links=area.values.on_executed
    if area.values.instigator~="player" or #links~=12 or links[6].id~=102989 or links[6].delay~=0
        or v.state~=true or v.enabled~=true or v.execute_on_startup~=false or v.trigger_times~=0 or #v.on_executed~=0 then return scripts end
    local result,script,new=copy(scripts),copy(src),copy(whisper)
    script.elements=copy(src.elements)
    new.values=copy(v)
    new.values.execute_on_startup=true
    new.values.trigger_times=1
    new.values.disable_hud=false
    script.elements[index]=new
    result.default=script
    if log then log("[Original Pack U2 maps] FRAMING_CASING original whisper enabled once at startup before team AI spawn") end
    return result
end

-- The original rooftop trade trigger samples every 2 seconds and disables
-- itself after one entry, then re-enables 0.5s later. In both U2 and 250.1
-- the current update loop can cache other entering bags while disabled;
-- they then never generate a second on_enter. Use the engine's native
-- while_inside mode for this exact trigger with the original shape, one
-- trade per activation, and the original re-arm / counter / money links.
local function framing2_trade(scripts)
    local src=scripts.default
    if type(src)~="table" or type(src.elements)~="table" then return scripts end
    local trigger,index,rearm,carry
    for i,e in ipairs(src.elements) do
        if e.id==101764 then trigger,index=e,i
        elseif e.id==102907 then rearm=e
        elseif e.id==101770 then carry=e end
    end
    if not trigger or trigger.class~="ElementAreaTrigger" or trigger.editor_name~="trigger_area_003"
        or not rearm or rearm.class~="ElementToggle" or not carry or carry.class~="ElementCarry" then return scripts end
    local v,r,c=trigger.values,rearm.values,carry.values
    if v.instigator~="loot" or v.trigger_on~="on_enter" or v.trigger_times~=1 or v.interval~=2
        or v.amount~="1" or v.shape_type~="box" or #v.on_executed~=2
        or v.on_executed[1].id~=102907 or v.on_executed[1].delay~=0.5
        or v.on_executed[2].id~=101770 or v.on_executed[2].delay~=0
        or r.toggle~="on" or r.set_trigger_times~=1 or #r.elements~=1 or r.elements[1]~=101764
        or c.operation~="remove" or c.type_filter~="painting" then return scripts end
    local result,script,new=copy(scripts),copy(src),copy(trigger)
    script.elements=copy(src.elements)
    new.values=copy(v)
    new.values.trigger_on="while_inside"
    new.values.interval=0.1
    script.elements[index]=new
    result.default=script
    if log then log("[Original Pack U2 maps] FRAMING_TRADE original zone / per-bag rearm and fast while-inside sampling") end
    return result
end

function MissionManager:_serialize_to_script(kind, path)
    local world = managers.worlddefinition
    local map = world and world._op_u2_data
    if map and kind == "mission" then
        local prefix = world:world_dir()
        if path:sub(1,#prefix) == prefix then
            local relative=path:sub(#prefix+1)
            local data=assert(map[relative..".mission"], "U2 missing mission "..path)
            if world._op_u2_id=="alex_1" and relative=="world/world" then
                return rats1_cooking_dialogue(data)
            elseif world._op_u2_id=="alex_2" and relative=="world/world" then
                return rats2_startup(data)
            elseif world._op_u2_id=="framing_frame_2" and relative=="world/world" then
                return framing2_trade(framing2_casing(data))
            end
            return data
        end
    end
    return serialize(self, kind, path)
end
