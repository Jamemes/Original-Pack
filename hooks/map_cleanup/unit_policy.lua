-- Exact resource names from 250.1's Gage assignment data and the
-- public Diesel hashlist (Luffyyy/PAYDAY-2-Hashlist b3323d56).
-- No substring matching: normal contract keys, cases, mission trophies,
-- player equipment and loot remain completely untouched.
local paths = {
    "units/pd2_dlc_eng/props/eng_prop_bullet/eng_prop_bullet",
    "units/pd2_dlc_eng/props/eng_prop_computer/eng_prop_computer",
    "units/pd2_dlc_eng/props/eng_prop_cultist/eng_prop_cultist",
    "units/pd2_dlc_eng/props/eng_prop_marine/eng_prop_marine",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_01",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_02",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_03",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_04",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_05",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_06",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_07",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_08",
    "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_items",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case_blue",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case_green",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case_purple",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case_red",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_case_yellow",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case_blue",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case_green",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case_purple",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case_red",
    "units/pd2_dlc_tng/equipment/gen_interactable_key_case/gen_interactable_key_case_yellow",
    "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_green/gen_pku_gage_green",
    "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_yellow/gen_pku_gage_yellow",
    "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_red/gen_pku_gage_red",
    "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_blue/gen_pku_gage_blue",
    "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_purple/gen_pku_gage_purple",
}
local excluded = {}
for _, path in ipairs(paths) do
    excluded[Idstring(path):key()] = true
end

function OriginalPackU2ExcludedCollectible(name)
    if not name then return false end
    return excluded[Idstring(name):key()] == true
end
