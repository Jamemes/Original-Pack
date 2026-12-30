-- Keep all native definitions and stored completion records for save loading.
-- No Gage packages, including per-heist quantity overrides, are generated.
function GageAssignmentTweakData:get_num_assignment_units()
    return 0
end

function GageAssignmentTweakData:fetch_new_assignments()
    return {}
end
