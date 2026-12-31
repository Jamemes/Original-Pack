-- Renderer compatibility for the authored Firestarter_3 map only.
-- Do not force visibility: missions may deliberately hide objects.
-- Old visibility volumes are tied to the original mesh extents.
OriginalPackU2Maps = OriginalPackU2Maps or {}
local B={}
-- The runtime report also reproduced distant roadway/sidewalk loss:
-- IDs 100552, 102698, 103318 etc use str, omitted by the first diagnostic.
local categories={bnk=true,lcm_b=true,lcm=true,hcm=true,res=true,com_ext_parking_garage=true,str=true}
local street_samples={[100000]=true,[100001]=true,[100552]=true,[102698]=true,[103318]=true}
local function exists(root,name)
    local f=io.open(root..name,"rb")
    if f then f:close(); return true end
    return false
end
function B.configure(world,defs,root,note)
    if world._op_u2_id~="firestarter_3" or exists(root,"disable_firestarter_bank_visibility_fix.txt") then return end
    local cfg={ids={},units={},portal=not exists(root,"firestarter_bank_occlusion_only.txt"),
        occlusion=not exists(root,"firestarter_bank_portal_only.txt"),removed=0,protected=0}
    for _,layer in pairs(defs) do
        for _,record in ipairs(layer.statics or {}) do
            local u=record.unit_data
            local cat=u.name:match("^units/payday2/architecture/([^/]+)")
            if categories[cat] then cfg.ids[u.unit_id]=u.name end
        end
    end
    world._op_u2_bank_visibility=cfg
    note("BANK_RENDER selected portal="..tostring(cfg.portal).." occlusion="..tostring(cfg.occlusion))
end
function B.portal_data(world,data,note)
    local cfg=world._op_u2_bank_visibility
    if not (cfg and cfg.portal and data and data.unit_groups) then return data end
    -- No Firestarter_3 mission element references these portal groups.
    -- Remove only static architectural members from their visibility
    -- optimization groups. Keep polygons, shapes, furniture/cars, etc.
    local copy={}
    for k,v in pairs(data) do copy[k]=v end
    copy.unit_groups={}
    local removed=0
    for name,group in pairs(data.unit_groups) do
        if name~="_meta" then
            local new={}
            for k,v in pairs(group) do new[k]=v end
            new.ids={}
            for id,active in pairs(group.ids or {}) do
                if active and cfg.ids[id] then removed=removed+1
                else new.ids[id]=active end
            end
            copy.unit_groups[name]=new
        end
    end
    cfg.removed=removed
    note("BANK_RENDER structural portal memberships bypassed "..removed)
    return copy
end
function B.assigned(world,unit,data)
    local cfg=world._op_u2_bank_visibility
    if not (cfg and cfg.occlusion and cfg.ids[data.unit_id] and alive(unit)) then return end
    local manager=managers and managers.occlusion
    if not (manager and manager.remove_occlusion and manager.add_occlusion) then return end
    if unit:unit_data().only_visible_in_editor then return end
    if cfg.units[data.unit_id] then return end
    -- Use the native counted API; never alter slots, collisions, or
    -- mission/script visibility, and never call set_visible(true).
    manager:remove_occlusion(unit)
    cfg.units[data.unit_id]=unit
    cfg.protected=cfg.protected+1
end
function B.report(world,note)
    local cfg=world._op_u2_bank_visibility
    if not cfg then return end
    local count,present,hidden,street,late=0,0,0,0,0
    local manager=managers and managers.occlusion
    -- GameSetup configures native world occlusion after create_world, and
    -- mission activation happens before init_done. Reapply the model flag
    -- once at that point using the same verified native API, without adding
    -- references to the manager's counted skip table.
    if cfg.occlusion and manager and manager.skip_units then
        local skips=manager:skip_units()
        for _,unit in pairs(cfg.units) do
            if alive(unit) and skips[unit:key()] then
                for _,obj in pairs(unit:get_objects_by_type(Idstring("model")) or {}) do
                    obj:set_skip_occlusion(true)
                    late=late+1
                end
            end
        end
    end
    for id,name in pairs(cfg.ids) do
        count=count+1
        if name:match("^units/payday2/architecture/str/") then street=street+1 end
        local unit=world._all_units and world._all_units[id]
        if alive(unit) then
            present=present+1
            if unit.visible and not unit:visible() then hidden=hidden+1 end
            if street_samples[id] then
                local managed=manager and manager.skip_units and manager:skip_units()[unit:key()] or false
                note("BANK_RENDER street "..id.." / manager skip "..tostring(managed~=false and managed~=nil)..
                    " / visible "..tostring(unit:visible()).." / raw occluded "..tostring(unit:occluded()))
            end
            -- Record the individual original ceiling-panel IDs, not
            -- lamps or trim. An existing unit with no visible model is
            -- distinct from portal/occlusion rejection.
            local ceiling=name:match("/bnk_int_ceiling$") or name:match("/bnk_int_ceiling2x2_a$") or name:match("/bnk_int_ceiling4x4_a$")
            if ceiling and unit.get_objects_by_type then
                local n,shown=0,0
                for _,obj in pairs(unit:get_objects_by_type(Idstring("model")) or {}) do
                    n=n+1
                    if not obj.visibility or obj:visibility() then shown=shown+1 end
                end
                note("BANK_RENDER ceiling "..tostring(id).." "..name.." models visible "..shown.."/"..n)
            end
        end
    end
    note("BANK_RENDER geometry IDs "..present.."/"..count.." / invisible at init "..hidden..
        " / portal bypass "..cfg.removed.." / native occlusion bypass "..cfg.protected..
        " / street IDs "..street.." / late model flags "..late.." (not visual validation)")
end
function B.restore(world)
    local cfg=world._op_u2_bank_visibility
    if not cfg then return end
    local manager=managers and managers.occlusion
    if manager and manager.add_occlusion then
        for _,unit in pairs(cfg.units) do if alive(unit) then manager:add_occlusion(unit) end end
    end
    world._op_u2_bank_visibility=nil
end
OriginalPackU2Maps.firestarter_bank_visibility=B
