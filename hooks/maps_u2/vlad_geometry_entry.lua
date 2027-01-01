-- Each source family is independently validated/registered; no global overwrite.
if not Setup or Setup._op_u2_vlad_geometry then return end
Setup._op_u2_vlad_geometry=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/vlad_geometry_manifest.lua")
dofile(root.."hooks/maps_u2/asset_validation.lua")
local specs=OriginalPackU2VladGeometryManifest
local V=OriginalPackU2AssetValidation
OriginalPackU2VladGeometryReady=OriginalPackU2VladGeometryReady or {}
local ready=OriginalPackU2VladGeometryReady
local bad={}
local function note(s)if log then log("[Original Pack U2 Vlad geometry] "..s)end end
local function register(final)
    if not DB or not DB.create_entry or not specs then return end
    for name,spec in pairs(specs)do
        if not ready[name] and not bad[name] then
            local ok=true
            for _,req in ipairs(spec.requires)do
                if not DB:has(Idstring(req[1]),Idstring(req[2])) then
                    ok=false
                    if final then note(name.." dependency missing "..req[1].." "..req[2]) end
                end
            end
            if ok then
                for _,r in ipairs(spec.entries)do
                    local path=root.."assets/vlad_geometry_u2/"..r[2].."."..r[1]
                    local pass,reason=V.check(path,r)
                    if not pass then ok=false;bad[name]=true;note(name.." invalid "..r[1].." "..reason);break end
                end
            end
            if ok then
                for _,r in ipairs(spec.entries)do
                    local k,n=Idstring(r[1]),Idstring(r[2])
                    if not DB:has(k,n)then
                        local success,result=pcall(DB.create_entry,DB,k,n,root.."assets/vlad_geometry_u2/"..r[2].."."..r[1])
                        if not success or result==false or not DB:has(k,n)then
                            ok=false;bad[name]=true;note(name.." registration failed "..r[1]);break
                        end
                    end
                end
            end
            if ok then ready[name]=true;note(name.." READY "..#spec.entries.."/"..#spec.entries) end
        end
    end
end
local native=Setup.load_packages
if native then function Setup:load_packages(...) register(true);return native(self,...)end end
register(false)
