-- Additive registration of the original non-instanced wall. Reuse the
-- native non-instanced ind material still used by the other dock pieces.
if not Setup or Setup._op_u2_watchdogs_wall_hook then return end
Setup._op_u2_watchdogs_wall_hook=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/watchdogs2_wall_manifest.lua")
local entries=OriginalPackU2WatchdogsWallManifest
local ready,failed=false,false
OriginalPackU2WatchdogsWallReady=false
local function note(s)
    if log then log("[Original Pack U2 Watchdogs wall] "..s) end
end
dofile(root.."hooks/maps_u2/asset_validation.lua")
local validation=OriginalPackU2AssetValidation
local function register(final)
    if ready or failed then return ready end
    if not DB or not DB.create_entry or not Idstring then return false end
    if not entries or #entries~=4 then failed=true;note("DISABLED invalid manifest");return false end
    if not DB:has(Idstring("material_config"),Idstring("units/payday2/architecture/ind/ind")) then
        if final then note("DISABLED native non-instanced ind material absent") end
        return false
    end
    for _,r in ipairs(entries) do
        local name=r[2].."."..r[1]
        local ok,reason=validation.check(root.."assets/watchdogs_wall_u2/"..name,r)
        if not ok then failed=true;note("DISABLED "..reason.." "..name);return false end
        if reason then note("XML "..reason.." "..name) end
    end
    for i,r in ipairs(entries) do
        local k,n=Idstring(r[1]),Idstring(r[2])
        if not DB:has(k,n) then
            local ok,result=pcall(DB.create_entry,DB,k,n,root.."assets/watchdogs_wall_u2/"..r[2].."."..r[1])
            if not ok or result==false or not DB:has(k,n) then
                failed=true;note("FAILED "..i.."/"..#entries.." "..r[1]);return false
            end
        end
    end
    ready=true;OriginalPackU2WatchdogsWallReady=true
    note("READY 4/4 (original non-instanced wall; game visual test required)")
    return true
end
local native=Setup.load_packages
if native then
    function Setup:load_packages(...)
        register(true)
        return native(self,...)
    end
end
register(false)
