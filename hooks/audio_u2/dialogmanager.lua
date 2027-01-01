-- The original recordings live in additive Wwise events. All native event
-- names, native queue handling, priority and completion callbacks are retained.
-- Rats day 1 and Cook Off share narr_alex1; Lab Rats stays native.
local enabled_levels={alex_1=true,rat=true}
if not DialogManager or DialogManager._op_u2_rats_audio then return end
DialogManager._op_u2_rats_audio=true
local root=ModPath or ""
local disabled=io.open(root.."disable_rats_bain.txt","rb")
if disabled then disabled:close(); return end
local bank=io.open(root.."assets/soundbanks/job_h_rat_stage1.bnk","rb")
if not bank then return end
local hdr=bank:read(12)
local size=bank:seek("end")
bank:close()
if not hdr or hdr:sub(1,4)~="BKHD" or hdr:sub(9,12)~=string.char(145,0,0,0) or size~=2964150 then
    if log then log("[Original Pack U2 Bain] Missing/invalid merged bank; leaving native dialog") end
    return
end
local replacements={}
for _,i in ipairs({20,22,24}) do
    for _,stem in ipairs({"play_pln_rt1_","play_pln_rat_stage1_"}) do
        local event=stem..i
        replacements[event]="originalpack_u2_rats_"..event
    end
end
local original=DialogManager._play_dialog
if type(original)~="function" then return end
local function replace(sound)
    if type(sound)=="string" then return replacements[sound:lower()] or sound end
    return sound
end
function DialogManager:_play_dialog(dialog,params,line,...)
    local level=Global and Global.level_data and Global.level_data.level_id
    if not enabled_levels[level] or type(dialog)~="table" then
        return original(self,dialog,params,line,...)
    end
    local sound=replace(dialog.sound)
    local sounds=dialog.sounds
    local changed=sound~=dialog.sound
    if sounds then
        local new={}
        for k,s in pairs(sounds) do
            new[k]=replace(s)
            changed=changed or new[k]~=s
        end
        if changed then sounds=new end
    end
    if not changed then return original(self,dialog,params,line,...) end
    local copy={}
    for k,v in pairs(dialog) do copy[k]=v end
    copy.sound=sound
    copy.sounds=sounds
    if log then log("[Original Pack U2 Bain] "..level.." "..tostring(sound or sounds and sounds[line or 1])) end
    return original(self,copy,params,line,...)
end
