-- Restore the original non-instanced 4x1 wall family on Watchdogs day 2.
-- The source placements match retail; the current object uses instancing
-- and ind_instanced instead of the old ind material. Restore only this
-- exact wall family using an additive alias and keep read-only diagnostics.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local M={}
local levels={watchdogs_2=true,watchdogs_2_day=true}
local base="units/payday2/architecture/ind/ind_ext_dock_bld/"
local targets={
    {id=100821,name=base.."ind_ext_dock_bld_4x2_indoor_door",x=2550,y=550},
    {id=100822,name=base.."ind_ext_dock_bld_4x1_indoor_wall",x=2750,y=550},
    {id=100825,name=base.."ind_ext_dock_bld_4x4_indoor_window",x=2850,y=550}
}
local native=base.."ind_ext_dock_bld_4x1_indoor_wall"
local alias=base.."op_u2_ind_ext_dock_bld_4x1_indoor_wall"
local expected={
    [100812]=true,[100814]=true,[100820]=true,[100822]=true,[100828]=true,
    [100294]=true,[100315]=true,[100803]=true,[101543]=true
}
local function log_note(s)
    if log then log("[Original Pack U2 Watchdogs wall] "..s) end
end
function M.apply(world,map,level)
    if not levels[level] then return false end
    if not OriginalPackU2WatchdogsWallReady then log_note("Native wall retained: additive entries unavailable");return false end
    local layer=map["world/world.continent"]
    local rows={}
    local seen={}
    if not layer or not layer.statics or not map.dependencies or not map.dependencies[native]
        or map.brush and map.brush[native] then return false end
    for _,r in ipairs(layer.statics) do
        local u=r.unit_data
        if u.name==native then
            if not expected[u.unit_id] or seen[u.unit_id] then
                log_note("Native wall retained: placement fingerprint mismatch")
                return false
            end
            seen[u.unit_id]=true
            rows[#rows+1]=u
        end
    end
    local kind,name=Idstring("unit"),Idstring(alias)
    if #rows~=9 or not DB:has(kind,name) then
        log_note("Native wall retained: resource or placement missing")
        return false
    end
    if not PackageManager:has(kind,name) then
        local ok,result=pcall(managers.dyn_resource.load,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
        if not ok or result==false or not PackageManager:has(kind,name) then
            if ok and result~=false then
                pcall(managers.dyn_resource.unload,managers.dyn_resource,kind,name,"packages/dyn_resources",false)
            end
            log_note("Native wall retained: additive unit could not load")
            return false
        end
        world._op_u2_resources[#world._op_u2_resources+1]=name
    end
    for _,u in ipairs(rows) do u.name=alias end
    map.dependencies[native]=nil
    map.dependencies[alias]=true
    log_note("WATCHDOGS_WALL_RESTORE non-instanced wall 9/9 (includes breaker wall 100822)")
    return true
end
local function query(object,method,...)
    if not object then return nil end
    -- Both lookup and invocation are protected; no setter is ever called.
    local ok,fn=pcall(function() return object[method] end)
    if not ok or type(fn)~="function" then return nil end
    local success,value=pcall(fn,object,...)
    if success then return value end
end
local function show(v)
    if v==nil then return "n/a" end
    local ok,s=pcall(tostring,v)
    return ok and s or "n/a"
end
local function position(v)
    if v then
        local ok,s=pcall(function()return string.format("%.2f,%.2f,%.2f",v.x,v.y,v.z) end)
        if ok then return s end
    end
    return "n/a"
end
local function exists(u)
    if not u then return false end
    if type(alive)~="function" then return false end
    local ok,result=pcall(alive,u)
    return ok and result or false
end
function M.report(world,level,note)
    if not levels[level] or not world or type(note)~="function" then return end
    local occlusion=managers and managers.occlusion
    for _,t in ipairs(targets) do
        local u=query(world,"get_unit",t.id)
        local prefix="WATCHDOGS_WALL "..t.id.." expected="..t.name
            .." expected_pos="..t.x..","..t.y..",0"
        if not exists(u) then
            note(prefix.." unit=missing")
        else
            local key=query(u,"key")
            local skips=query(occlusion,"skip_units")
            local skip=type(skips)=="table" and key and (skips[key]~=nil) or nil
            -- Explicit false would be lost by a Lua and/or expression.
            if type(skips)=="table" and key then skip=skips[key]~=nil end
            note(prefix.." unit=present actual_name="..show(query(u,"name"))
                .." position="..position(query(u,"position"))
                .." visible="..show(query(u,"visible"))
                .." enabled="..show(query(u,"enabled"))
                .." raw_occluded="..show(query(u,"occluded"))
                .." manager_occluded="..show(query(occlusion,"is_occluded",u))
                .." manager_skip="..show(skip))
            local model_type=Idstring("model")
            local models=query(u,"get_objects_by_type",model_type)
            if type(models)~="table" then
                note("WATCHDOGS_WALL_MODEL "..t.id.." count=n/a")
            else
                local count=0
                for _,obj in pairs(models) do
                    count=count+1
                    note("WATCHDOGS_WALL_MODEL "..t.id.." name="..show(query(obj,"name"))
                        .." visible="..show(query(obj,"visibility"))
                        .." position="..position(query(obj,"position")))
                end
                note("WATCHDOGS_WALL_MODEL "..t.id.." count="..count)
            end
        end
    end
end
OriginalPackU2Maps.watchdogs2_wall=M
