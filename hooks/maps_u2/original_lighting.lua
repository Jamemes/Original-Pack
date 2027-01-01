-- Capture authored projection records before a native world merge can
-- replace/clear their renderer fields. Only restore maps on matching
-- original unit identity and placement; NEVER touch geometry, portals,
-- native occluder, lighting state, materials, or mission scripts.
OriginalPackU2Maps=OriginalPackU2Maps or {}
local M={}
local aliases={
    branchbank="firestarter_3",escape_overpass_night="escape_overpass",
    watchdogs_1_night="watchdogs_1",watchdogs_2_day="watchdogs_2",
    welcome_to_the_jungle_1_night="welcome_to_the_jungle_1"
}
local stages={
    firestarter_1=true,firestarter_2=true,firestarter_3=true,
    alex_1=true,alex_2=true,alex_3=true,
    watchdogs_1=true,watchdogs_2=true,
    welcome_to_the_jungle_1=true,welcome_to_the_jungle_2=true,
    framing_frame_1=true,framing_frame_2=true,framing_frame_3=true,
    four_stores=true,escape_cafe=true,escape_garage=true,escape_overpass=true,escape_park=true,escape_street=true,nightclub=true,mallcrasher=true,jewelry_store=true,ukrainian_job=true
}
local function key(id)return aliases[id] or id end
local function texture(path)
    return path and DB and DB:has(Idstring("texture"),Idstring(path))
end
local function registered(snapshot,id)
    local all=OriginalPackU2LightRegistry
    local r=all and all[snapshot.stage]
    local path=r and r[tostring(id)]
    return texture(path) and path or nil
end
local function copy(t)local o={} for k,v in pairs(t or {}) do o[k]=v end return o end
local function close(a,b,e)
    return a==b or a and b and math.abs(a.x-b.x)<=e and math.abs(a.y-b.y)<=e and math.abs(a.z-b.z)<=e
end
local function rotation_close(a,b)
    if a==b then return true end
    if not a or not b then return false end
    -- Test fixtures represent rotations as plain quaternion arrays.
    if type(a)=="table" and type(b)=="table" and #a==4 and #b==4 then
        local dot=0;for i=1,4 do dot=dot+a[i]*b[i] end
        return math.abs(dot)>0.99999
    end
    if a.x and b.x and type(a.x)=="function" and type(b.x)=="function" then
        return close(a:x(),b:x(),0.0001) and close(a:y(),b:y(),0.0001) and close(a:z(),b:z(),0.0001)
    end
    return false
end
function M.capture(map,id)
    local stage=key(id)
    if not stages[stage] then return nil end
    local snapshot={stage=stage,records={},seen={},stats={baked=0,spot=0,missing=0,modern_only=0,mismatch=0,object_missing=0,type_mismatch=0}}
    local function store(rows)
        for _,row in ipairs(rows or {}) do
            local u=row.unit_data
            if u and u.unit_id then
                local explicit=u.projection_light and u.projection_textures and u.projection_textures[u.projection_light]
                snapshot.records[u.unit_id]={
                    name=u.name,position=u.position,rotation=u.rotation,
                    light=u.projection_light,explicit=explicit
                }
            end
        end
    end
    for name,meta in pairs(map["continents.continents"] or {}) do
        if type(meta)=="table" and not meta.editor_only then
            local layer=map[name.."/"..name..".continent"]
            if layer then
                for _,kind in ipairs({"statics","dynamics","wires"}) do store(layer[kind]) end
            end
        end
    end
    local world=map["world.world"]
    if world then
        store(world.wires)
        local env=world.environment
        snapshot.dome=env and env.dome_occ_shapes and env.dome_occ_shapes[1]
    end
    return snapshot
end
-- true,nil = this source placement has no usable historical projection.
-- false = not an identical original placement, preserve native handling.
local function count(s,id,k)
    if s.seen[id] then return end
    s.seen[id]=true
    s.stats[k]=s.stats[k]+1
end
function M.projection(snapshot,data,unit)
    if not snapshot or not data then return false end
    local id=data.unit_id
    local old=id and snapshot.records[id]
    if not old then return false end
    if old.name~=data.name or not close(old.position,data.position,0.05) or not rotation_close(old.rotation,data.rotation) then
        if old.light or data.projection_light then count(snapshot,id,"mismatch") end
        return false
    end
    if not old.light then
        if data.projection_light then count(snapshot,id,"modern_only") end
        return true,nil
    end
    local light=unit:get_object(Idstring(old.light))
    if not light or not light.properties or not light.set_projection_texture then
        count(snapshot,id,"object_missing");return true,nil
    end
    local path,expected_cube
    if old.explicit then
        if texture(old.explicit) then path=old.explicit;expected_cube=false end
    else
        path=registered(snapshot,id)
        local all=OriginalPackU2LightCube
        local shapes=all and all[snapshot.stage]
        if shapes then expected_cube=shapes[tostring(id)] end
    end
    if not path then count(snapshot,id,"missing");return true,nil end
    local properties=light:properties()
    local actual_cube=type(properties)=="string" and properties:find("omni",1,true)~=nil
    if expected_cube==nil or actual_cube~=expected_cube then
        -- A renamed/revised unit may expose a light by the same name but
        -- with different geometry type. Never feed a cube map to a spot.
        count(snapshot,id,"type_mismatch");return true,nil
    end
    count(snapshot,id,old.explicit and "spot" or "baked")
    local out=copy(data)
    out.projection_light=old.light
    out.projection_textures={[old.light]=path}
    return true,out
end
function M.dome(snapshot)
    if not snapshot or not snapshot.dome then return end
    local path=registered(snapshot,"dome_occlusion")
    if path then return snapshot.dome,path end
end
OriginalPackU2Maps.original_lighting=M
