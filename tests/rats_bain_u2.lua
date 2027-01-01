local base=arg[1] or "../game"
function class() return {} end
function alive(u) return u~=nil end
local played,subtitles,stops={},{},0
local drama={}
function drama:play_sound(sound,source) played[#played+1]={sound,source} end
function drama:play_subtitle(id) subtitles[#subtitles+1]=id end
function drama:stop_cue() stops=stops+1 end
local unit={drama=function()return drama end}
Global={level_data={level_id="alex_1"}}
managers={dialog={_bain_unit=unit},platform={presence=function()return "Playing" end}}
ModPath="./"
dofile(base.."/lib/managers/dialogmanager.lua")
dofile("hooks/audio_u2/dialogmanager.lua")
local D=setmetatable({_dialog_list={},_current_dialog=nil},{__index=DialogManager})
local done=0
for _,stage in ipairs({"alex_1","nail","rat","alex_2","alex_3","firestarter_1"}) do
    Global.level_data.level_id=stage
    for _,suffix in ipairs({20,22,24}) do
        for _,stem in ipairs({"Play_pln_rt1_","Play_pln_rat_stage1_"}) do
            local sound=stem..suffix
            D._dialog_list.test={id="test",sound=sound,sound_source="a",string_id="sub",priority=1}
            assert(D:queue_dialog("test",{done_cbk=function(reason)assert(reason=="done");done=done+1 end}))
            local expect=(stage=="alex_1" or stage=="rat") and "originalpack_u2_rats_"..sound:lower() or sound
            assert(played[#played][1]==expect and played[#played][2]=="a")
            assert(D._dialog_list.test.sound==sound)
            assert(subtitles[#subtitles]=="sub")
            D:finished()
            assert(D._current_dialog==nil)
        end
    end
end
assert(done==36 and stops==36)
for _,stage in ipairs({"alex_1","rat"}) do
Global.level_data.level_id=stage
D._dialog_list.test={id="test",sounds={"Play_pln_rt1_20","Play_unrelated"},priority=1}
assert(D:queue_dialog("test",{}))
assert(played[#played][1]=="originalpack_u2_rats_play_pln_rt1_20")
D:finished()
assert(played[#played][1]=="Play_unrelated")
D:finished()
assert(D._current_dialog==nil and D._dialog_list.test.sounds[1]=="Play_pln_rt1_20")
end
for _,stage in ipairs({"alex_1","rat","nail"}) do
    Global.level_data.level_id=stage
    for _,sound in ipairs({"Play_pln_rt1b_intro_01","Play_pln_nai_intro_01","Play_pln_rat_stage1_intro_a","Play_pln_rt1_21"}) do
        D._dialog_list.test={id="test",sound=sound,priority=1}
        assert(D:queue_dialog("test",{}))
        assert(played[#played][1]==sound)
        D:finished()
    end
end
print("PASS: native DialogManager queue/finish, 36 cooking cases + 12 unrelated VO; Rats and Cook Off historical, Lab Rats native")
