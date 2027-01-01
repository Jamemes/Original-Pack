-- Five resource families removed from the current game. Direct native DB
-- entries before packages load, not asynchronous Wren asset replacements.
if not Setup or Setup._op_bigoil_asset_hook then return end
Setup._op_bigoil_asset_hook=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/bigoil_asset_manifest.lua")
local groups=OriginalPackU2BigOilAssets
OriginalPackU2BigOilUnavailable={}
local unavailable=OriginalPackU2BigOilUnavailable
local completed,failed={},{}
local function note(s)
    if log then log("[Original Pack U2 Big Oil assets] "..s) end
end
local function hex(s)
    return (s:gsub(".",function(c)return string.format("%02x",c:byte())end))
end
local function validate(group)
    for _,r in ipairs(group.entries) do
        local file=io.open(root.."assets/bigoil_u2/"..r[2].."."..r[1],"rb")
        if not file then return false,"missing file "..r[2].."."..r[1] end
        local h=file:read(4) or "";local size=file:seek("end");file:close()
        if size~=r[3] or hex(h)~=r[4] then return false,"invalid file "..r[2].."."..r[1] end
    end
    return true
end
local function register(final)
    if not DB or not DB.create_entry or not Idstring or not groups then return false end
    local ready=0
    for _,group in ipairs(groups) do
        local name=group.name
        if completed[name] then ready=ready+1
        elseif not failed[name] then
            if DB:has(Idstring("unit"),Idstring(name)) then
                -- Future vanilla builds that restore the unit need no replacement.
                completed[name]=true;unavailable[name]=nil;ready=ready+1
            else
                local ok,message=validate(group)
                if not ok then
                    failed[name]=true;unavailable[name]=message;note("FAILED "..name..": "..message)
                else
                    local dep
                    for _,r in ipairs(group.dependencies) do
                        if not DB:has(Idstring(r[1]),Idstring(r[2])) then dep=r[2].."."..r[1];break end
                    end
                    if dep then
                        unavailable[name]="native dependency missing: "..dep
                        if final then note("BLOCKED "..name..": "..unavailable[name]) end
                    else
                        for _,r in ipairs(group.entries) do
                            local kind,path=r[1],r[2]
                            local k,n=Idstring(kind),Idstring(path)
                            -- Register even an empty cooked_physics entry, matching
                            -- the current engine's standard custom-unit placeholder.
                            local success,result=pcall(DB.create_entry,DB,k,n,root.."assets/bigoil_u2/"..path.."."..kind)
                            if not success or result==false or not DB:has(k,n) then
                                ok=false;message="registration failed "..path.."."..kind
                                break
                            end
                        end
                        if ok then
                            completed[name]=true;unavailable[name]=nil;ready=ready+1
                            note("REGISTERED "..name.." ("..#group.entries.." entries)")
                        else
                            failed[name]=true;unavailable[name]=message
                            note("FAILED "..name..": "..message)
                        end
                    end
                end
            end
        end
    end
    if final or ready==#groups then note("READY "..ready.."/"..#groups.." (DB only; collision and rendering require game test)") end
    return ready==#groups
end
local load_packages=Setup.load_packages
if load_packages then
    function Setup:load_packages(...)
        register(true)
        return load_packages(self,...)
    end
end
register(false)
