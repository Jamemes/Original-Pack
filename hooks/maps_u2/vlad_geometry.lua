OriginalPackU2Maps=OriginalPackU2Maps or {}
local R={}
OriginalPackU2Maps.vlad_geometry=R
local root=ModPath or ""
dofile(root.."hooks/maps_u2/vlad_geometry_manifest.lua")
local manifest=OriginalPackU2VladGeometryManifest
local jewelry={
    lcm_int_hallway_4x2m_c={100357},lcm_int_room_8x8m_c={100359,102420,103536},
    lcm_int_room_8x8m_c_blue={101653},res_corridor={101662},quick_diamond_shadow={100540},
    des_prop_str_electric_pole={100452,100974,101834,103239,101614,101620}
}
local stages={
    nightclub={com_int_nightclub_wall_2m_door_glow_trim={300057,300084},poster_01={104632}},
    mallcrasher={bnk_branch_security_office_v2={500594,500143},str_vehicle_van_mallcrasher_anim_1={100036}},
    jewelry_store=jewelry,ukrainian_job=jewelry
}
function R.apply(map,level)
    local spec=stages[level]
    if not spec then return true end
    local readies=OriginalPackU2VladGeometryReady or {}
    local wanted,found,count={},{},0
    for family,ids in pairs(spec)do
        local data=manifest[family]
        if not data or not readies[family] or not DB:has(Idstring("unit"),Idstring(data.alias)) then
            return nil,"original geometry not registered: "..family
        end
        for _,id in ipairs(ids)do wanted[id]=data;count=count+1 end
    end
    for name,meta in pairs(map["continents.continents"])do
        if not meta.editor_only then
            local layer=map[name.."/"..name..".continent"]
            for _,row in ipairs(layer.statics or {})do
                local u=row.unit_data;local data=wanted[u.unit_id]
                if data then
                    if found[u.unit_id] or u.name~=data.original then return nil,"geometry placement fingerprint mismatch "..u.unit_id end
                    found[u.unit_id]=u
                end
            end
        end
    end
    for id in pairs(wanted)do if not found[id]then return nil,"missing original placement "..id end end
    -- All required aliases are verified before any placement changes.
    for id,u in pairs(found)do
        local data=wanted[id]
        u.name=data.alias
        map.dependencies[data.original]=nil
        map.dependencies[data.alias]=true
    end
    if log then log("[Original Pack U2 Vlad geometry] VLAD_GEOMETRY "..level.." / "..count.."/"..count.." original placements remapped")end
    return true
end
