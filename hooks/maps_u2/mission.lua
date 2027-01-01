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
            end
            return data
        end
    end
    return serialize(self, kind, path)
end
