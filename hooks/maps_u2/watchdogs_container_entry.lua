-- Register additive aliases before native packages load. No vanilla unit,
-- model, material or sequence-manager entry is replaced by this module.
if not Setup or Setup._op_u2_watchdogs_container_hook then return end
Setup._op_u2_watchdogs_container_hook=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/watchdogs_container_manifest.lua")
local entries=OriginalPackU2WatchdogsContainerManifest
local ready,failed=false,false
OriginalPackU2WatchdogsContainerReady=false
local function note(msg)
    if log then log("[Original Pack U2 Watchdogs containers] "..msg) end
end
dofile(root.."hooks/maps_u2/asset_validation.lua")
local validation=OriginalPackU2AssetValidation
local function register(final)
    if ready or failed then return ready end
    if not DB or not DB.create_entry or not Idstring then return false end
    if not entries or #entries~=22 then failed=true;note("DISABLED invalid manifest");return false end
    local typ=Idstring("unit")
    local dep="units/payday2/props/ind_prop_dock_box/ind_prop_dock_box_wall_open"
    for i=0,4 do
        local name=dep..(i==0 and "" or "_"..i)
        if not DB:has(typ,Idstring(name)) then
            if final then note("DISABLED native dependency absent "..name) end
            return false
        end
    end
    -- Preflight every input before the first mutation; aliases are inert
    -- until all 22 entries (including each zero-byte native physics marker)
    -- have been registered successfully.
    for _,r in ipairs(entries) do
        local name=r[2].."."..r[1]
        local ok,reason=validation.check(root.."assets/watchdogs_containers_u2/"..name,r)
        if not ok then failed=true;note("DISABLED "..reason.." "..name);return false end
        if reason then note("XML "..reason.." "..name) end
    end
    for i,r in ipairs(entries) do
        local k,n=Idstring(r[1]),Idstring(r[2])
        if not DB:has(k,n) then
            local ok,result=pcall(DB.create_entry,DB,k,n,root.."assets/watchdogs_containers_u2/"..r[2].."."..r[1])
            if not ok or result==false or not DB:has(k,n) then
                failed=true;note("FAILED "..i.."/"..#entries.." "..r[2].."."..r[1].."; native containers retained")
                return false
            end
        end
    end
    ready=true
    OriginalPackU2WatchdogsContainerReady=true
    note("READY 22/22 (DB entries; visual and physics test required)")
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
