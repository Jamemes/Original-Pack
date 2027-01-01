-- Original Update 2 baked DDS files, registered before native package loads.
-- Separate paths per stage, no replacement of vanilla texture IDs.
if not Setup or Setup._op_u2_gallery_light_hook then return end
Setup._op_u2_gallery_light_hook=true
local root=ModPath or ""
dofile(root.."hooks/maps_u2/gallery_light_manifest.lua")
local manifest=OriginalPackU2LightManifest
OriginalPackU2LightRegistry=OriginalPackU2LightRegistry or {}
local stages=OriginalPackU2LightRegistry
OriginalPackU2LightCube=OriginalPackU2LightCube or {}
local cube=OriginalPackU2LightCube
local function register(final)
    if not DB or not DB.create_entry or not Idstring or not manifest then return end
    for stage,spec in pairs(manifest) do
        stages[stage]=stages[stage] or {}
        local ready=stages[stage]
        cube[stage]=cube[stage] or {}
        local shapes=cube[stage]
        local prefix="originalpack_u2/"..stage.."/cube_lights/"
        local folder=root..spec.folder
        local n,total=0,0
        for id,size in pairs(spec.entries) do
            total=total+1
            if ready[id] and not DB:has(Idstring("texture"),Idstring(ready[id])) then ready[id]=nil;shapes[id]=nil end
            if not ready[id] then
                local file=folder..id..".texture"
                local f=io.open(file,"rb")
                if f then
                    local header=f:read(116) or ""
                    local actual=f:seek("end")
                    f:close()
                    local fmt=header:sub(85,88)
                    if #header==116 and header:sub(1,4)=="DDS " and actual==size and (fmt=="DXT1" or fmt=="DXT5") then
                        -- DDSCAPS2_CUBEMAP is bit 9 of the caps2 little-endian word.
                        local is_cube=math.floor(header:byte(114)/2)%2==1
                        local kind,path=Idstring("texture"),Idstring(prefix..id)
                        local ok,result=pcall(DB.create_entry,DB,kind,path,file)
                        if ok and result~=false and DB:has(kind,path) then ready[id]=prefix..id;shapes[id]=is_cube end
                    end
                end
            end
            if ready[id] then n=n+1
            elseif final and log then log("[Original Pack U2 lighting] "..stage.." unavailable original "..id) end
        end
        if log and (final or n==total) then log("[Original Pack U2 lighting] "..stage.." READY "..n.."/"..total.." (DB only; visual test required)") end
    end
end
local load=Setup.load_packages
if load then
    function Setup:load_packages(...)
        register(true)
        return load(self,...)
    end
end
register(false)
