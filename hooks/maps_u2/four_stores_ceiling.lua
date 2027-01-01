-- Four exactly audited holes on Four Stores are baked into the modern
-- store meshes. Replace their full original model/collision families
-- using additive unit aliases, not filler planes or global asset edits.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local M={}
OriginalPackU2Maps.four_stores_ceiling=M
local base="units/payday2/architecture/lcm_int_stores/"
local specs={
    [100156]=2,[100034]=3,[100225]=4,[100074]=5
}
local function note(s)if log then log("[Original Pack U2 Four Stores ceiling] "..s) end end
function M.apply(world,map,level)
    if level~="four_stores" then return false end
    if not OriginalPackU2FourStoresCeilingReady then note("Native interiors retained: original entries unavailable");return false end
    local layer=map["world/world.continent"]
    if not layer or not layer.statics or not map.dependencies then return false end
    local rows={}
    local kind=Idstring("unit")
    for _,r in ipairs(layer.statics)do
        local u=r.unit_data;local i=specs[u.unit_id]
        if i then
            local old=base.."lcm_store_"..i
            local alias=base.."op_u2_lcm_store_"..i
            if rows[i] or u.name~=old or not map.dependencies[old]
                or (map.brush and map.brush[old]) or not DB:has(kind,Idstring(alias)) then
                note("Native interiors retained: placement fingerprint or DB mismatch")
                return false
            end
            rows[i]={u=u,old=old,alias=alias}
        end
    end
    for i=2,5 do if not rows[i] then note("Native interiors retained: missing original placement");return false end end
    for i=2,5 do
        local name=Idstring(rows[i].alias)
        if not PackageManager:has(kind,name) then
            local ok,result=pcall(managers.dyn_resource.load,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
            if not ok or result==false or not PackageManager:has(kind,name) then
                if ok and result~=false then
                    pcall(managers.dyn_resource.unload,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
                end
                note("Native interiors retained: unable to load "..rows[i].alias)
                return false
            end
            world._op_u2_resources[#world._op_u2_resources+1]=name
        end
    end
    for i=2,5 do
        local r=rows[i]
        r.u.name=r.alias
        map.dependencies[r.old]=nil
        map.dependencies[r.alias]=true
    end
    note("FOUR_STORES_CEILINGS 4/4 original solid interiors (100156,100034,100225,100074)")
    return true
end
