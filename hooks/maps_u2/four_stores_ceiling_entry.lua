-- Register original store interiors as independent native aliases before
-- package loading. The unchanged native lcm_int_stores material is shared.
if not Setup or Setup._op_u2_four_stores_ceiling_hook then return end
Setup._op_u2_four_stores_ceiling_hook=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/four_stores_ceiling_manifest.lua")
dofile(root.."hooks/maps_u2/asset_validation.lua")
local manifest=OriginalPackU2FourStoresCeilingManifest
local validation=OriginalPackU2AssetValidation
local ready,failed=false,false
OriginalPackU2FourStoresCeilingReady=false
local function note(s)
    if log then log("[Original Pack U2 Four Stores ceiling] "..s) end
end
local function register(final)
    if ready or failed then return ready end
    if not DB or not DB.has or not DB.create_entry or not Idstring then return false end
    if not manifest or #manifest~=16 then failed=true;note("DISABLED invalid manifest");return false end
    if not DB:has(Idstring("material_config"),Idstring("units/payday2/architecture/lcm_int_stores/lcm_int_stores")) then
        if final then note("DISABLED native material not present") end
        return false
    end
    for _,r in ipairs(manifest) do
        local path=root.."assets/four_stores_ceiling_u2/"..r[2].."."..r[1]
        local okay,why=validation.check(path,r)
        if not okay then failed=true;note("DISABLED "..r[1].." "..why);return false end
        if r[1]=="cooked_physics" then
            -- Exact nonempty U2 cooked mesh; same NXS/MESH v9 stream as
            -- the user's native 250.1 counterpart, with original vertices.
            local f=io.open(path,"rb")
            if not f then failed=true;return false end
            local header=f:read(27) or "";f:close()
            if header:sub(1,11)~="c_meshmopp\0" or header:sub(16,27)~="NXS\1MESH\9\0\0\0" then
                failed=true;note("DISABLED unrecognized cooked mesh header");return false
            end
        end
    end
    for i,r in ipairs(manifest) do
        local k,n=Idstring(r[1]),Idstring(r[2])
        if not DB:has(k,n) then
            local ok,result=pcall(DB.create_entry,DB,k,n,root.."assets/four_stores_ceiling_u2/"..r[2].."."..r[1])
            if not ok or result==false or not DB:has(k,n) then
                failed=true;note("FAILED "..i.."/"..#manifest.." "..r[2].."."..r[1]);return false
            end
        end
    end
    ready=true;OriginalPackU2FourStoresCeilingReady=true
    note("READY 16/16 (four original ceiling meshes and cooked geometry; game test required)")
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
