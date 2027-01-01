-- Scope the additive container models to the two Watchdogs day-2 variants.
-- A static placement retains its original ID, transform, variation, mission
-- links, network unit extension, and portal memberships. Native names in
-- other heists and all fallback worlds stay untouched.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local C={}
OriginalPackU2Maps.watchdogs_containers=C
local specs={
    {name="units/payday2/props/gen_prop_container/gen_prop_container",
        alias="units/payday2/props/gen_prop_container/op_u2_gen_prop_container",count=155},
    {name="units/world/props/container_backdrop/container_backdrop_single_blue",
        alias="units/world/props/container_backdrop/op_u2_container_backdrop_single_blue",count=16},
    {name="units/world/props/container_backdrop/container_backdrop_single_red",
        alias="units/world/props/container_backdrop/op_u2_container_backdrop_single_red",count=14},
}
local function note(s)
    if log then log("[Original Pack U2 Watchdogs containers] "..s) end
end
function C.apply(world,map,level)
    if level~="watchdogs_2" and level~="watchdogs_2_day" then return false end
    if not OriginalPackU2WatchdogsContainerReady then note("Native containers retained: additive entries unavailable");return false end
    local layer=map["world/world.continent"]
    if not layer or not layer.statics or not map.dependencies then return false end
    local records,lookup={},{}
    for _,spec in ipairs(specs) do records[spec.name]={};lookup[spec.name]=spec end
    for _,r in ipairs(layer.statics) do
        local u=r.unit_data
        if records[u.name] then local t=records[u.name];t[#t+1]=u end
    end
    -- Confirm the exact U2 map variant and all three resources before
    -- editing any placement. There are no brush or explicit mission
    -- resource references to these families on the original stage.
    local kind=Idstring("unit")
    for _,spec in ipairs(specs) do
        if #records[spec.name]~=spec.count or not map.dependencies[spec.name]
            or map.brush and map.brush[spec.name] or not DB:has(kind,Idstring(spec.alias)) then
            note("Native containers retained: original resource/placement mismatch "..spec.name)
            return false
        end
    end
    -- Load only aliases now so a missing custom resource does not cause
    -- the entire historical map to fall back to vanilla. The ordinary
    -- WorldDefinition release path unloads these alongside other extras.
    for _,spec in ipairs(specs) do
        local name=Idstring(spec.alias)
        if not PackageManager:has(kind,name) then
            local ok,result=pcall(managers.dyn_resource.load,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
            if not ok or result==false or not PackageManager:has(kind,name) then
                if ok and result~=false then
                    pcall(managers.dyn_resource.unload,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
                end
                note("Native containers retained: could not load "..spec.alias)
                return false
            end
            world._op_u2_resources[#world._op_u2_resources+1]=name
        end
    end
    for _,spec in ipairs(specs) do
        for _,u in ipairs(records[spec.name]) do u.name=spec.alias end
        map.dependencies[spec.name]=nil
        map.dependencies[spec.alias]=true
    end
    note("WATCHDOGS_CONTAINERS 155 ordinary / 30 backdrop original model placements (185/185)")
    return true
end
