-- The requested chronology starts native SWAT turret availability at Meltdown (Update 67).
-- Explicit level IDs, including variants and escape maps from before that contract.
local old = {}
for id in ([[
welcome_to_the_jungle_1 welcome_to_the_jungle_1_night welcome_to_the_jungle_2
framing_frame_1 framing_frame_2 framing_frame_3 election_day_1 election_day_2
election_day_3 election_day_3_skip1 election_day_3_skip2 watchdogs_1 watchdogs_2
watchdogs_1_night watchdogs_2_day alex_1 alex_2 alex_3 firestarter_1 firestarter_2
firestarter_3 ukrainian_job jewelry_store four_stores mallcrasher nightclub branchbank
escape_cafe escape_park escape_cafe_day escape_park_day escape_street escape_overpass
escape_garage escape_overpass_night safehouse arm_fac arm_par arm_hcm arm_cro arm_und
arm_for family big roberts mia_1 mia_2 mia2_new kosugi gallery hox_1 hox_2 hox_1_xmas
hox_2_xmas pines cage hox_3 mus crojob2 crojob3 crojob3_night rat
]]):gmatch("%S+") do old[id] = true end
function OriginalPackU2NoTurrets()
    local id = Global and ((Global.level_data and Global.level_data.level_id)
        or (Global.game_settings and Global.game_settings.level_id))
    if not id and managers and managers.job and managers.job.current_level_id then
        id = managers.job:current_level_id()
    end
    return old[id] == true
end
local modules = {}
for _, name in ipairs({
    "units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret",
    "units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret_hard",
    "units/pd2_dlc_berry/vehicles/gen_turret_ceiling/gen_turret_ceiling",
    "units/pd2_dlc_berry/vehicles/gen_turret_ceiling/gen_turret_ceiling_hard",
    "units/pd2_dlc_drive/vehicles/gen_vehicle_turret_npc/gen_vehicle_turret_npc",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_turret_ceiling",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_turret_ceiling_hard",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_vehicle_turret",
    "units/pd2_dlc_dah/vehicles/dah_turret_ceiling/dah_vehicle_turret_hard",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_turret_ceiling",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_turret_ceiling_hard",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_vehicle_turret",
    "units/pd2_dlc_friend/vehicles/sfm_turret_ceiling/sfm_vehicle_turret_hard",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_turret_ceiling",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_turret_ceiling_hard",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_vehicle_turret",
    "units/pd2_dlc_mad/vehicles/mad_turret_ceiling/mad_vehicle_turret_hard",
    "units/pd2_dlc_bph/vehicles/bph_turret/bph_turret",
    "units/pd2_dlc_bph/vehicles/bph_turret/bph_turret_hard",
    "units/pd2_dlc_vit/vehicles/vit_turret/vit_turret",
    "units/pd2_dlc_vit/vehicles/vit_turret/vit_turret_hard",
    "units/pd2_dlc_corp/vehicles/corp_turret/corp_turret",
}) do
    modules[Idstring(name):key()] = true
end

function OriginalPackU2ExcludedTurret(name)
    return name and OriginalPackU2NoTurrets() and modules[Idstring(name):key()] == true
end
