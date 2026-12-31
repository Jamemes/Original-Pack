-- Original U2 Firestarter asset definitions already exist in 250.1.
-- Filter stage membership, not definitions or global asset/RPC indices.
OriginalPackU2Firestarter = OriginalPackU2Firestarter or {}
local F = OriginalPackU2Firestarter
F.cards = {
    firestarter_1 = {firestarter_1_ammo=true,firestarter_1_health=true},
    firestarter_2 = {firestarter_2_cam=true},
    firestarter_3 = {firestarter_3_map_basic=true,firestarter_3_insiderinfo=true}
}
function F.current()
    local job = managers and managers.job
    local id = job and job.current_level_id and job:current_level_id()
    local world = managers and managers.worlddefinition
    -- Native fallback must retain normal planning, rather than being
    -- forced through a briefing with absent historical asset triggers.
    if world and world._op_u2_firestarter_fallback == id then return nil end
    return F.cards[id],id
end
