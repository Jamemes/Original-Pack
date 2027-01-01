-- Firestarter day 3 and standalone Bank Heist: merge original authored
-- placements into the current native world. Never spawn the current occluder at its old origin.
-- The user-supplied 250.1 comparison identified the exact mismatched
-- occluder: U2 ID 104496 (-2798,-11,-347) versus current ID 104326
-- (-3200,2800,-350). Neither is mission- or portal-referenced.
OriginalPackU2Maps = OriginalPackU2Maps or {}
local B={}
local OCC="units/payday2/mockup/occluder_branchbank"
local RECORDING_HELPER=105651
B.recording_helper="units/world/props/gym/stn_prop_camera/stn_int_take_camera"
local function copy(t)
    local out={}
    for k,v in pairs(t or {}) do out[k]=v end
    return out
end
local function close(a,b,epsilon)
    return a and b and math.abs(a.x-b.x)<=epsilon and math.abs(a.y-b.y)<=epsilon and math.abs(a.z-b.z)<=epsilon
end
local function rotation_close(a,b)
    if not (a and b) then return a==b end
    -- Test harness uses plain quaternion arrays; engine Rotation objects
    -- expose three basis vectors. Compare both signs equivalently.
    if type(a)=="table" and type(b)=="table" and #a==4 and #b==4 then
        local dot=0
        for i=1,4 do dot=dot+a[i]*b[i] end
        return math.abs(dot)>0.99999
    end
    return close(a:x(),b:x(),0.0001) and close(a:y(),b:y(),0.0001) and close(a:z(),b:z(),0.0001)
end
local function same(a,b)
    return a.name==b.name and close(a.position,b.position,0.05) and rotation_close(a.rotation,b.rotation)
end
local function near(u,x,y,z)
    return u and u.name==OCC and close(u.position,{x=x,y=y,z=z},0.1)
end
local function index(records)
    local out={}
    for _,r in ipairs(records or {}) do
        if not r.unit_data or not r.unit_data.unit_id or out[r.unit_data.unit_id] then return nil end
        out[r.unit_data.unit_id]=r
    end
    return out
end
-- Keep original authored interaction/trigger data. For an unchanged
-- native placement use its renderer/light flags and current projection
-- maps (no legacy cubemap files). Relocated historical projectors must
-- not acquire a projection belonging to a different modern position.
local render_fields={"disable_shadows","hide_on_projection_light","disable_on_ai_graph",
    "lights","projection_light","projection_lights","projection_textures"}
local function merge_record(old,native,stats)
    local u=copy(old.unit_data)
    if native and same(u,native.unit_data) then
        local r=copy(native)
        for _,k in ipairs(render_fields) do u[k]=native.unit_data[k] end
        r.unit_data=u
        stats.same=stats.same+1
        return r
    end
    if u.projection_light then
        u.projection_light=nil;u.projection_lights=nil;u.projection_textures=nil
        stats.projections=stats.projections+1
    end
    local r=copy(old);r.unit_data=u
    stats.changed=stats.changed+1
    return r
end
-- On current Diesel 3 the camera model no longer owns the take-recording
-- interaction. The current mission places a separate interaction unit
-- 105651, enables it from 102146, and listens to its interact sequence in
-- 102149. Restore exactly this compatibility edge without changing the
-- historical 90-second delay, objectives, or completion/escape branches.
local function prepare_recording(map,native,old)
    local helper=native[RECORDING_HELPER]
    local u=helper and helper.unit_data
    if not u or old[RECORDING_HELPER] or u.name~=B.recording_helper
        or u.mesh_variation~="interaction_disable" or not close(u.position,{x=-2300,y=2400,z=100},0.1) then
        return nil,"native recording interaction helper mismatch"
    end
    local mission=map["world/world.mission"]
    local default=mission and mission.default
    local enable,complete
    for _,e in ipairs(default and default.elements or {}) do
        if e.id==102146 then enable=e
        elseif e.id==102149 then complete=e end
    end
    if not enable or enable.class~="ElementUnitSequence" or enable.editor_name~="takeRecording"
        or not complete or complete.class~="ElementUnitSequenceTrigger" or complete.editor_name~="tookRecording" then
        return nil,"historical recording mission elements mismatch"
    end
    local t=enable.values.trigger_list
    local l=complete.values.sequence_list
    if not t or #t~=1 or t[1].notify_unit_id~=100785 or t[1].notify_unit_sequence~="state_materaial_outlined"
        or not l or #l~=1 or l[1].unit_id~=100785 or l[1].sequence~="interact" then
        return nil,"historical recording trigger mismatch"
    end
    return {helper=helper,enable=enable,complete=complete}
end
local function apply_recording(r)
    local enable=r.enable.values
    local complete=r.complete.values
    enable.trigger_list={enable.trigger_list[1],
        {id=2,name="run_sequence",notify_unit_id=RECORDING_HELPER,notify_unit_sequence="interaction_enable",time=0}}
    complete.sequence_list={{guis_id=2,sequence="interact",unit_id=RECORDING_HELPER}}
end
function B.prepare(world,map,defs,level)
    local native=world._continent_definitions or {}
    local nw,np=native.world,native.pc_only
    local ow,op=defs.world,defs.pc_only
    if not (nw and np and ow and op) then return nil,"native bank continents unavailable" end
    if #nw.statics~=3315 or #np.statics~=421 or #ow.statics~=3106 or #op.statics~=412 then
        return nil,"native bank layout differs from compared 250.1 source"
    end
    local ni,oi=index(nw.statics),index(ow.statics)
    if not ni or not oi or not ni[104326] or not oi[104496]
        or not near(ni[104326].unit_data,-3200,2800,-350)
        or not near(oi[104496].unit_data,-2798,-11,-347) or oi[104326] then
        return nil,"native/historical bank occluder fingerprint mismatch"
    end
    if not (world._definition and world._definition.portal and map["world.world"].portal) then
        return nil,"bank portal data unavailable"
    end
    local recording
    if level=="firestarter_3" then
        local err
        recording,err=prepare_recording(map,ni,oi)
        if not recording then return nil,err end
    end
    local merged=copy(native)
    local stats={same=0,changed=0,projections=0,occluders=0,removed=0,recording_helper=0}
    for _,layer in ipairs({"world","pc_only"}) do
        local old,current=defs[layer],native[layer]
        local byid=index(old.statics)
        local ni=index(current.statics)
        if not byid or not ni or next(current.instances or {}) then return nil,"unexpected bank instances" end
        local used,rows={},{}
        for _,r in ipairs(current.statics) do
            local id=r.unit_data.unit_id
            if layer=="world" and id==104326 then
                rows[#rows+1]=r; stats.occluders=stats.occluders+1
            elseif layer=="world" and recording and id==RECORDING_HELPER then
                rows[#rows+1]=recording.helper; stats.recording_helper=stats.recording_helper+1
            elseif byid[id] and not (layer=="world" and id==104496) then
                rows[#rows+1]=merge_record(byid[id],r,stats);used[id]=true
            else
                stats.removed=stats.removed+1
            end
        end
        for _,r in ipairs(old.statics) do
            local id=r.unit_data.unit_id
            if not used[id] and not (layer=="world" and id==104496) then
                rows[#rows+1]=merge_record(r,nil,stats)
            end
        end
        local extras=layer=="world" and recording and 1 or 0
        if #rows~=#old.statics+extras then return nil,"bank static merge count mismatch" end
        local layer_data=copy(current);layer_data.statics=rows
        -- Both source layers have no dynamic/wire/instance records.
        if next(old.dynamics or {}) or next(old.wires or {}) or next(old.instances or {})
            or next(current.dynamics or {}) or next(current.wires or {}) then
            return nil,"unexpected bank dynamic or wire placements"
        end
        merged[layer]=layer_data
    end
    if stats.occluders~=1 or stats.same<3200 then return nil,"bank native merge fingerprint mismatch" end
    -- Source comparison: all eight group shapes are equal. Retain the
    -- native shapes/polygons, restore only the original group membership.
    -- No renderer bypass; the moved native occluder is in no group.
    local portal=copy(world._definition.portal)
    local og=map["world.world"].portal.unit_groups or {}
    local ng=portal.unit_groups or {}
    local groups=copy(ng)
    local count=0
    for k,g in pairs(og) do
        if k~="_meta" then
            if not ng[k] then return nil,"bank native group missing "..tostring(k) end
            local c=copy(ng[k]);c.ids=g.ids;groups[k]=c;count=count+1
        end
    end
    if count~=8 then return nil,"unexpected bank portal groups" end
    for k in pairs(ng) do
        if k~="_meta" and not og[k] then return nil,"unexpected native bank group "..tostring(k) end
    end
    portal.unit_groups=groups
    if recording then
        if stats.recording_helper~=1 then return nil,"recording helper not retained" end
        apply_recording(recording)
    end
    return merged,portal,stats
end
OriginalPackU2Maps.firestarter3_native=B
