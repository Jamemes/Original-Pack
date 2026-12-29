-- Original Pack Update 2 shop prices. Historical values extracted from
-- PAYDAY 2 Update 2 commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- The historical MoneyTweakData curve is applied by hooks/economy/moneytweakdata.lua.
-- Keep catalogue/lootdrop metadata intact: these maps are pricing inputs only.
local legacy_values = {
    masks = {
        ["alienware"] = 3,
        ["anonymous"] = 6,
        ["babyrhino"] = 3,
        ["biglips"] = 3,
        ["brainiack"] = 6,
        ["buha"] = 5,
        ["bullet"] = 3,
        ["chains"] = 7,
        ["chains_clean"] = 9,
        ["character_locked"] = 1,
        ["clown_56"] = 3,
        ["clowncry"] = 4,
        ["cthulhu"] = 8,
        ["dallas"] = 7,
        ["dallas_clean"] = 10,
        ["dawn_of_the_dead"] = 2,
        ["day_of_the_dead"] = 3,
        ["demon"] = 10,
        ["demonictender"] = 3,
        ["dillinger_death_mask"] = 9,
        ["dripper"] = 8,
        ["gagball"] = 4,
        ["greek_tragedy"] = 7,
        ["grin"] = 8,
        ["hockey"] = 5,
        ["hog"] = 3,
        ["hoxton"] = 7,
        ["hoxton_clean"] = 9,
        ["jaw"] = 4,
        ["monkeybiss"] = 5,
        ["mr_sinister"] = 5,
        ["mummy"] = 3,
        ["oni"] = 4,
        ["outlandish_a"] = 2,
        ["outlandish_b"] = 3,
        ["outlandish_c"] = 4,
        ["scarecrow"] = 7,
        ["shogun"] = 6,
        ["shrunken"] = 3,
        ["skull"] = 1,
        ["stonekisses"] = 4,
        ["tounge"] = 2,
        ["troll"] = 3,
        ["vampire"] = 2,
        ["wolf"] = 7,
        ["wolf_clean"] = 9,
        ["zipper"] = 5,
        ["zombie"] = 3,
    },
    materials = {
        ["alligator"] = 6,
        ["bark1"] = 4,
        ["bark2"] = 3,
        ["bark3"] = 2,
        ["bismuth"] = 3,
        ["bloodred"] = 8,
        ["carbon"] = 6,
        ["concrete1"] = 2,
        ["cracks1"] = 2,
        ["deep_bronze"] = 5,
        ["denim"] = 2,
        ["finewood"] = 8,
        ["gold_clean"] = 10,
        ["greygloss"] = 5,
        ["leather"] = 6,
        ["magma"] = 6,
        ["matteblack"] = 9,
        ["mercury"] = 3,
        ["metal1"] = 6,
        ["oldbronze"] = 8,
        ["oxide_bronze"] = 4,
        ["pianoblack"] = 10,
        ["plastic"] = 1,
        ["radioactive"] = 7,
        ["rainbow"] = 3,
        ["rock1"] = 3,
        ["rock2"] = 2,
        ["rock3"] = 2,
        ["scales"] = 7,
        ["skin"] = 6,
        ["slime"] = 2,
        ["titanium"] = 5,
        ["twoblue"] = 6,
        ["waterblue"] = 4,
        ["whiterock"] = 3,
        ["wicker1"] = 3,
    },
    textures = {
        ["ace"] = 5,
        ["anarchy"] = 4,
        ["aperture"] = 5,
        ["arrow"] = 3,
        ["atom"] = 5,
        ["barbarian"] = 2,
        ["beast"] = 3,
        ["big_skull"] = 4,
        ["biohazard"] = 2,
        ["bite"] = 3,
        ["bloodsucker"] = 2,
        ["cake"] = 4,
        ["cat"] = 6,
        ["celtic1"] = 3,
        ["celtic2"] = 2,
        ["chains"] = 4,
        ["circuit"] = 3,
        ["clown"] = 2,
        ["cobrakai"] = 4,
        ["cogs"] = 4,
        ["companioncube"] = 6,
        ["compass"] = 2,
        ["daft_heart"] = 3,
        ["daniel"] = 2,
        ["diamond"] = 3,
        ["dragon_full"] = 9,
        ["dragon_split"] = 5,
        ["eightball"] = 8,
        ["electric"] = 3,
        ["emblem1"] = 1,
        ["emblem2"] = 2,
        ["emblem3"] = 3,
        ["emblem4"] = 2,
        ["fan"] = 1,
        ["fingerprint"] = 3,
        ["flag"] = 4,
        ["flames"] = 6,
        ["fleur"] = 7,
        ["fleur2"] = 3,
        ["foot"] = 7,
        ["gearhead"] = 6,
        ["girlsandboys"] = 4,
        ["gradient"] = 4,
        ["grayson"] = 2,
        ["hand"] = 4,
        ["hawk"] = 4,
        ["headshot"] = 5,
        ["hearts"] = 4,
        ["hexagon"] = 4,
        ["horizon_circle"] = 4,
        ["hypnotic"] = 3,
        ["illuminati"] = 7,
        ["japan"] = 7,
        ["kabuki1"] = 5,
        ["loverboy"] = 3,
        ["luchador"] = 1,
        ["magnet"] = 2,
        ["mantis"] = 7,
        ["marv"] = 5,
        ["maskedfalcon"] = 3,
        ["messatsu"] = 2,
        ["molecule"] = 3,
        ["no_color_full_material"] = 1,
        ["no_color_no_material"] = 0,
        ["nuclear"] = 7,
        ["ouro"] = 5,
        ["ouroboros"] = 7,
        ["overkill"] = 10,
        ["paint1"] = 2,
        ["paint2"] = 2,
        ["pd2"] = 4,
        ["pirate"] = 2,
        ["portal"] = 6,
        ["puzzle"] = 5,
        ["raster"] = 1,
        ["reaper"] = 4,
        ["rorschach"] = 6,
        ["scars"] = 3,
        ["shazam"] = 2,
        ["sidestripe"] = 5,
        ["skull"] = 8,
        ["solidfirst"] = 6,
        ["solidsecond"] = 6,
        ["spawn"] = 4,
        ["spider"] = 7,
        ["spikes"] = 3,
        ["star"] = 8,
        ["starbreeze"] = 3,
        ["striped"] = 3,
        ["swe_camo"] = 6,
        ["swirl"] = 4,
        ["target"] = 5,
        ["tf2"] = 3,
        ["trekronor"] = 2,
        ["tribal"] = 7,
        ["tribal2"] = 8,
        ["two"] = 5,
        ["ultimaterobber"] = 6,
        ["unionjack"] = 6,
        ["usa"] = 5,
        ["vertical"] = 4,
        ["whiner"] = 3,
        ["wtf"] = 4,
        ["yinyang"] = 6,
        ["zebra"] = 3,
        ["zipper"] = 2,
    },
    colors = {
        ["black_bright_yellow"] = 2,
        ["black_cobalt_blue"] = 2,
        ["black_coral_red"] = 3,
        ["black_leaf_green"] = 3,
        ["black_magenta"] = 4,
        ["black_orange"] = 4,
        ["black_solid"] = 10,
        ["black_white"] = 3,
        ["blood_red_solid"] = 9,
        ["blood_red_white"] = 6,
        ["blue_light_blue"] = 2,
        ["blue_solid"] = 8,
        ["bone_white_light_blue"] = 1,
        ["bone_white_magenta"] = 3,
        ["bone_white_navy_blue"] = 5,
        ["bone_white_purple"] = 4,
        ["bright_yellow_brown"] = 2,
        ["bright_yellow_dark_gray"] = 2,
        ["bright_yellow_olive_green"] = 1,
        ["bright_yellow_turquoise"] = 4,
        ["brown_solid"] = 8,
        ["cobalt_blue_navy_blue"] = 4,
        ["cobalt_blue_pink"] = 2,
        ["cobalt_blue_white"] = 4,
        ["coral_red_dark_red"] = 2,
        ["coral_red_gray_blue"] = 2,
        ["coral_red_lime_green"] = 3,
        ["coral_red_matte_blue"] = 3,
        ["cyan_blue"] = 5,
        ["cyan_orange"] = 3,
        ["cyan_purple"] = 5,
        ["cyan_solid"] = 8,
        ["dark_gray_orange"] = 2,
        ["dark_gray_solid"] = 8,
        ["dark_green_solid"] = 6,
        ["dark_red_orange"] = 3,
        ["dark_red_solid"] = 5,
        ["gray_black"] = 3,
        ["gray_solid"] = 6,
        ["green_blood_red"] = 4,
        ["green_olive_green"] = 4,
        ["green_red"] = 2,
        ["green_solid"] = 8,
        ["leaf_green_blood_red"] = 3,
        ["leaf_green_solid"] = 8,
        ["leaf_green_white"] = 2,
        ["light_blue_brown"] = 3,
        ["light_blue_cobalt_blue"] = 3,
        ["light_blue_gray_blue"] = 3,
        ["light_blue_solid"] = 5,
        ["light_brown_brown"] = 3,
        ["light_brown_matte_blue"] = 3,
        ["light_brown_navy_blue"] = 2,
        ["light_brown_solid"] = 6,
        ["light_gray_blood_red"] = 6,
        ["light_gray_dark_gray"] = 2,
        ["light_gray_solid"] = 7,
        ["magenta_cyan"] = 4,
        ["magenta_solid"] = 7,
        ["navy_blue_light_blue"] = 2,
        ["navy_blue_solid"] = 7,
        ["nothing"] = 0,
        ["orange_blue"] = 3,
        ["orange_gray_blue"] = 4,
        ["orange_matte_blue"] = 3,
        ["orange_purple"] = 2,
        ["orange_solid"] = 8,
        ["orange_white"] = 3,
        ["pink_matte_purple"] = 2,
        ["pink_solid"] = 7,
        ["purple_solid"] = 8,
        ["red_black"] = 1,
        ["red_blue"] = 2,
        ["red_dark_red"] = 2,
        ["red_solid"] = 5,
        ["red_white"] = 4,
        ["toxic_green_dark_green"] = 4,
        ["toxic_green_leaf_green"] = 2,
        ["toxic_green_matte_purple"] = 2,
        ["turquoise_pink"] = 1,
        ["turquoise_purple"] = 2,
        ["warm_yellow_bright_yellow"] = 3,
        ["warm_yellow_matte_purple"] = 3,
        ["warm_yellow_navy_blue"] = 3,
        ["warm_yellow_olive_green"] = 4,
        ["warm_yellow_solid"] = 6,
        ["warm_yellow_white"] = 3,
        ["white_black"] = 3,
        ["white_brown"] = 3,
        ["white_dark_gray"] = 6,
        ["white_magenta"] = 4,
        ["white_matte_blue"] = 4,
        ["white_navy_blue"] = 4,
        ["white_purple"] = 2,
        ["white_solid"] = 7,
        ["yellow_blue"] = 5,
        ["yellow_orange"] = 6,
        ["yellow_solid"] = 6,
    },
}
local legacy_parts = {
    ["wpn_fps_addon_ris"] = {value = 1},
    ["wpn_fps_ak_extra_ris"] = {value = 1},
    ["wpn_fps_amcar_uupg_body_upperreciever"] = {value = 1},
    ["wpn_fps_amcar_uupg_fg_amcar"] = {value = 1},
    ["wpn_fps_ass_74_b_standard"] = {value = 1},
    ["wpn_fps_ass_74_body_upperreceiver"] = {value = 1},
    ["wpn_fps_ass_74_m_standard"] = {value = 1},
    ["wpn_fps_ass_ak5_b_std"] = {value = 1},
    ["wpn_fps_ass_ak5_body_ak5"] = {value = 1},
    ["wpn_fps_ass_ak5_body_rail"] = {value = 1},
    ["wpn_fps_ass_ak5_fg_ak5a"] = {value = 1},
    ["wpn_fps_ass_ak5_fg_ak5c"] = {value = 7, sell_pc = 40},
    ["wpn_fps_ass_ak5_fg_fnc"] = {value = 10, sell_pc = 40},
    ["wpn_fps_ass_ak5_s_ak5a"] = {value = 1},
    ["wpn_fps_ass_ak5_s_ak5b"] = {value = 5, sell_pc = 40},
    ["wpn_fps_ass_ak5_s_ak5c"] = {value = 7, sell_pc = 40},
    ["wpn_fps_ass_ak_body_lowerreceiver"] = {value = 1},
    ["wpn_fps_ass_akm_b_standard"] = {value = 1},
    ["wpn_fps_ass_akm_body_upperreceiver"] = {value = 1},
    ["wpn_fps_ass_akm_body_upperreceiver_vanilla"] = {value = 1},
    ["wpn_fps_ass_g36_b_long"] = {value = 1},
    ["wpn_fps_ass_g36_b_short"] = {value = 1},
    ["wpn_fps_ass_g36_body_sl8"] = {value = 1},
    ["wpn_fps_ass_g36_body_standard"] = {value = 1},
    ["wpn_fps_ass_g36_fg_c"] = {value = 4, sell_pc = 20},
    ["wpn_fps_ass_g36_fg_k"] = {value = 1},
    ["wpn_fps_ass_g36_fg_ksk"] = {value = 5, sell_pc = 20},
    ["wpn_fps_ass_g36_g_standard"] = {value = 1},
    ["wpn_fps_ass_g36_m_standard"] = {value = 1},
    ["wpn_fps_ass_g36_s_kv"] = {value = 4, sell_pc = 20},
    ["wpn_fps_ass_g36_s_sl8"] = {value = 9, sell_pc = 20},
    ["wpn_fps_ass_g36_s_standard"] = {value = 1},
    ["wpn_fps_ass_m14_b_standard"] = {value = 1},
    ["wpn_fps_ass_m14_body_dmr"] = {value = 1},
    ["wpn_fps_ass_m14_body_ebr"] = {value = 6, sell_pc = 30},
    ["wpn_fps_ass_m14_body_jae"] = {value = 10, sell_pc = 30},
    ["wpn_fps_ass_m14_body_lower"] = {value = 1},
    ["wpn_fps_ass_m14_body_upper"] = {value = 1},
    ["wpn_fps_ass_m14_m_standard"] = {value = 1},
    ["wpn_fps_ass_m16_o_handle_sight"] = {value = 1},
    ["wpn_fps_ass_m16_os_frontsight"] = {value = 1},
    ["wpn_fps_aug_b_long"] = {value = 7, sell_pc = 10},
    ["wpn_fps_aug_b_medium"] = {value = 1},
    ["wpn_fps_aug_b_short"] = {value = 5, sell_pc = 10},
    ["wpn_fps_aug_body_aug"] = {value = 1},
    ["wpn_fps_aug_fg_a3"] = {value = 7, sell_pc = 10},
    ["wpn_fps_aug_m_pmag"] = {value = 1},
    ["wpn_fps_aug_ris_special"] = {value = 1},
    ["wpn_fps_m16_fg_railed"] = {value = 7, sell_pc = 40},
    ["wpn_fps_m16_fg_standard"] = {value = 1},
    ["wpn_fps_m16_fg_vietnam"] = {value = 10, sell_pc = 40},
    ["wpn_fps_m16_s_solid"] = {value = 1},
    ["wpn_fps_m16_s_solid_vanilla"] = {value = 1},
    ["wpn_fps_m4_lower_reciever"] = {value = 1},
    ["wpn_fps_m4_upper_reciever_edge"] = {value = 3, sell_pc = 10},
    ["wpn_fps_m4_upper_reciever_round"] = {value = 1},
    ["wpn_fps_m4_upper_reciever_round_vanilla"] = {value = 1},
    ["wpn_fps_m4_uupg_b_long"] = {value = 4, sell_pc = 10},
    ["wpn_fps_m4_uupg_b_medium"] = {value = 1, sell_pc = 10},
    ["wpn_fps_m4_uupg_b_medium_vanilla"] = {value = 1},
    ["wpn_fps_m4_uupg_b_sd"] = {value = 6, sell_pc = 20},
    ["wpn_fps_m4_uupg_b_short"] = {value = 5, sell_pc = 10},
    ["wpn_fps_m4_uupg_b_short_vanilla"] = {value = 1},
    ["wpn_fps_m4_uupg_draghandle"] = {value = 1},
    ["wpn_fps_m4_uupg_draghandle_vanilla"] = {value = 1},
    ["wpn_fps_m4_uupg_fg_lr300"] = {value = 5, sell_pc = 10},
    ["wpn_fps_m4_uupg_fg_rail"] = {value = 1},
    ["wpn_fps_m4_uupg_fg_rail_ext"] = {value = 1},
    ["wpn_fps_m4_uupg_m_std"] = {value = 1, sell_pc = 10},
    ["wpn_fps_m4_uupg_m_std_vanilla"] = {value = 1},
    ["wpn_fps_m4_uupg_o_flipup"] = {value = 1},
    ["wpn_fps_m4_uupg_s_fold"] = {value = 5, sell_pc = 10},
    ["wpn_fps_pis_1911_b_long"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_1911_b_standard"] = {value = 1},
    ["wpn_fps_pis_1911_b_vented"] = {value = 1, sell_pc = 10},
    ["wpn_fps_pis_1911_body_standard"] = {value = 1},
    ["wpn_fps_pis_1911_co_1"] = {value = 5, sell_pc = 10},
    ["wpn_fps_pis_1911_co_2"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_1911_g_bling"] = {value = 10, sell_pc = 10},
    ["wpn_fps_pis_1911_g_ergo"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_1911_g_standard"] = {value = 1},
    ["wpn_fps_pis_1911_m_extended"] = {value = 3, sell_pc = 10},
    ["wpn_fps_pis_1911_m_standard"] = {value = 1},
    ["wpn_fps_pis_1911_o_long"] = {value = 1},
    ["wpn_fps_pis_1911_o_standard"] = {value = 1},
    ["wpn_fps_pis_beretta_b_std"] = {value = 1},
    ["wpn_fps_pis_beretta_body_beretta"] = {value = 1},
    ["wpn_fps_pis_beretta_body_rail"] = {value = 1},
    ["wpn_fps_pis_beretta_co_co1"] = {value = 4, sell_pc = 10},
    ["wpn_fps_pis_beretta_co_co2"] = {value = 3, sell_pc = 10},
    ["wpn_fps_pis_beretta_g_ergo"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_beretta_g_std"] = {value = 1},
    ["wpn_fps_pis_beretta_m_extended"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_beretta_m_std"] = {value = 1},
    ["wpn_fps_pis_beretta_o_std"] = {value = 1},
    ["wpn_fps_pis_beretta_sl_brigadier"] = {value = 1, sell_pc = 10},
    ["wpn_fps_pis_beretta_sl_std"] = {value = 1},
    ["wpn_fps_pis_deagle_b_long"] = {value = 7, sell_pc = 40},
    ["wpn_fps_pis_deagle_b_standard"] = {value = 1},
    ["wpn_fps_pis_deagle_body_standard"] = {value = 1},
    ["wpn_fps_pis_deagle_co_long"] = {value = 8, sell_pc = 40},
    ["wpn_fps_pis_deagle_co_short"] = {value = 6, sell_pc = 40},
    ["wpn_fps_pis_deagle_fg_rail"] = {value = 1},
    ["wpn_fps_pis_deagle_g_bling"] = {value = 10, sell_pc = 40},
    ["wpn_fps_pis_deagle_g_ergo"] = {value = 6, sell_pc = 40},
    ["wpn_fps_pis_deagle_g_standard"] = {value = 1},
    ["wpn_fps_pis_deagle_m_extended"] = {value = 7, sell_pc = 40},
    ["wpn_fps_pis_deagle_m_standard"] = {value = 1},
    ["wpn_fps_pis_deagle_o_standard_front"] = {value = 1},
    ["wpn_fps_pis_deagle_o_standard_front_long"] = {value = 1},
    ["wpn_fps_pis_deagle_o_standard_rear"] = {value = 1},
    ["wpn_fps_pis_g17_b_standard"] = {value = 1},
    ["wpn_fps_pis_g17_body_standard"] = {value = 1},
    ["wpn_fps_pis_g17_m_standard"] = {value = 1},
    ["wpn_fps_pis_g18c_b_standard"] = {value = 1},
    ["wpn_fps_pis_g18c_body_frame"] = {value = 1},
    ["wpn_fps_pis_g18c_co_1"] = {value = 4, sell_pc = 30},
    ["wpn_fps_pis_g18c_co_comp_2"] = {value = 5, sell_pc = 30},
    ["wpn_fps_pis_g18c_g_ergo"] = {value = 4, sell_pc = 30},
    ["wpn_fps_pis_g18c_m_mag_17rnd"] = {value = 1},
    ["wpn_fps_pis_g18c_m_mag_33rnd"] = {value = 6, sell_pc = 30},
    ["wpn_fps_pis_g18c_s_stock"] = {value = 8, sell_pc = 30},
    ["wpn_fps_pis_rage_b_comp1"] = {value = 3, sell_pc = 10},
    ["wpn_fps_pis_rage_b_comp2"] = {value = 4, sell_pc = 10},
    ["wpn_fps_pis_rage_b_long"] = {value = 5, sell_pc = 10},
    ["wpn_fps_pis_rage_b_short"] = {value = 3, sell_pc = 10},
    ["wpn_fps_pis_rage_b_standard"] = {value = 1},
    ["wpn_fps_pis_rage_body_smooth"] = {value = 6, sell_pc = 10},
    ["wpn_fps_pis_rage_body_standard"] = {value = 1},
    ["wpn_fps_pis_rage_g_ergo"] = {value = 2, sell_pc = 10},
    ["wpn_fps_pis_rage_g_standard"] = {value = 1},
    ["wpn_fps_saw_b_normal"] = {value = 1},
    ["wpn_fps_saw_body_standard"] = {value = 1},
    ["wpn_fps_saw_m_blade"] = {value = 1},
    ["wpn_fps_shot_huntsman_b_long"] = {value = 1},
    ["wpn_fps_shot_huntsman_b_short"] = {value = 10, sell_pc = 40},
    ["wpn_fps_shot_huntsman_body_standard"] = {value = 1},
    ["wpn_fps_shot_huntsman_s_long"] = {value = 1},
    ["wpn_fps_shot_huntsman_s_short"] = {value = 10, sell_pc = 40},
    ["wpn_fps_shot_r870_b_long"] = {value = 1},
    ["wpn_fps_shot_r870_b_short"] = {value = 1},
    ["wpn_fps_shot_r870_body_rack"] = {value = 3, sell_pc = 10},
    ["wpn_fps_shot_r870_body_standard"] = {value = 1},
    ["wpn_fps_shot_r870_fg_big"] = {value = 1},
    ["wpn_fps_shot_r870_fg_railed"] = {value = 1},
    ["wpn_fps_shot_r870_fg_railed_vanilla"] = {value = 1},
    ["wpn_fps_shot_r870_fg_small"] = {value = 1},
    ["wpn_fps_shot_r870_fg_wood"] = {value = 2, sell_pc = 10},
    ["wpn_fps_shot_r870_gadget_rail"] = {value = 1},
    ["wpn_fps_shot_r870_m_extended"] = {value = 6, sell_pc = 10},
    ["wpn_fps_shot_r870_ris_special"] = {value = 1},
    ["wpn_fps_shot_r870_s_folding"] = {value = 9, sell_pc = 10},
    ["wpn_fps_shot_r870_s_m4"] = {value = 3},
    ["wpn_fps_shot_r870_s_nostock"] = {value = 2, sell_pc = 10},
    ["wpn_fps_shot_r870_s_nostock_big"] = {value = 4, sell_pc = 10},
    ["wpn_fps_shot_r870_s_nostock_single"] = {value = 3},
    ["wpn_fps_shot_r870_s_nostock_vanilla"] = {value = 1},
    ["wpn_fps_shot_r870_s_solid"] = {value = 2, sell_pc = 10},
    ["wpn_fps_shot_r870_s_solid_big"] = {value = 4, sell_pc = 10},
    ["wpn_fps_shot_r870_s_solid_single"] = {value = 3},
    ["wpn_fps_shot_r870_s_solid_vanilla"] = {value = 1},
    ["wpn_fps_shot_saiga_b_standard"] = {value = 1},
    ["wpn_fps_shot_saiga_m_5rnd"] = {value = 1},
    ["wpn_fps_shot_shorty_m_extended_short"] = {value = 1, sell_pc = 20},
    ["wpn_fps_shot_shorty_s_nostock_short"] = {value = 4, sell_pc = 20},
    ["wpn_fps_shot_shorty_s_solid_short"] = {value = 3, sell_pc = 20},
    ["wpn_fps_smg_akmsu_b_standard"] = {value = 1},
    ["wpn_fps_smg_akmsu_body_lowerreceiver"] = {value = 1},
    ["wpn_fps_smg_akmsu_fg_rail"] = {value = 5, sell_pc = 30},
    ["wpn_fps_smg_akmsu_fg_standard"] = {value = 1},
    ["wpn_fps_smg_mac10_b_dummy"] = {value = 1},
    ["wpn_fps_smg_mac10_body_mac10"] = {value = 1},
    ["wpn_fps_smg_mac10_body_ris"] = {value = 5, sell_pc = 10},
    ["wpn_fps_smg_mac10_body_ris_special"] = {value = 1},
    ["wpn_fps_smg_mac10_m_extended"] = {value = 2, sell_pc = 10},
    ["wpn_fps_smg_mac10_m_short"] = {value = 1},
    ["wpn_fps_smg_mac10_ris_dummy"] = {value = 1},
    ["wpn_fps_smg_mac10_s_fold"] = {value = 1},
    ["wpn_fps_smg_mac10_s_skel"] = {value = 1, sell_pc = 10},
    ["wpn_fps_smg_mp5_b_m5k"] = {value = 1},
    ["wpn_fps_smg_mp5_b_mp5a4"] = {value = 1},
    ["wpn_fps_smg_mp5_b_mp5a5"] = {value = 1},
    ["wpn_fps_smg_mp5_b_mp5sd"] = {value = 1},
    ["wpn_fps_smg_mp5_body_mp5"] = {value = 1},
    ["wpn_fps_smg_mp5_body_rail"] = {value = 1},
    ["wpn_fps_smg_mp5_fg_m5k"] = {value = 4, sell_pc = 20},
    ["wpn_fps_smg_mp5_fg_mp5a4"] = {value = 1},
    ["wpn_fps_smg_mp5_fg_mp5a5"] = {value = 5, sell_pc = 20},
    ["wpn_fps_smg_mp5_fg_mp5sd"] = {value = 10, sell_pc = 20},
    ["wpn_fps_smg_mp5_m_drum"] = {value = 5},
    ["wpn_fps_smg_mp5_m_std"] = {value = 1},
    ["wpn_fps_smg_mp5_s_adjust"] = {value = 3, sell_pc = 20},
    ["wpn_fps_smg_mp5_s_ring"] = {value = 3, sell_pc = 20},
    ["wpn_fps_smg_mp5_s_solid"] = {value = 1},
    ["wpn_fps_smg_mp9_b_dummy"] = {value = 1},
    ["wpn_fps_smg_mp9_body_mp9"] = {value = 1},
    ["wpn_fps_smg_mp9_m_extended"] = {value = 4, sell_pc = 20},
    ["wpn_fps_smg_mp9_m_short"] = {value = 1},
    ["wpn_fps_smg_mp9_s_fold"] = {value = 1},
    ["wpn_fps_smg_mp9_s_skel"] = {value = 5, sell_pc = 20},
    ["wpn_fps_smg_olympic_fg_olympic"] = {value = 1},
    ["wpn_fps_smg_olympic_fg_railed"] = {value = 4, sell_pc = 20},
    ["wpn_fps_smg_olympic_s_adjust"] = {value = 1},
    ["wpn_fps_smg_olympic_s_short"] = {value = 5, sell_pc = 20},
    ["wpn_fps_smg_p90_b_long"] = {value = 8, sell_pc = 40},
    ["wpn_fps_smg_p90_b_short"] = {value = 1},
    ["wpn_fps_smg_p90_body_p90"] = {value = 1},
    ["wpn_fps_smg_p90_m_std"] = {value = 1},
    ["wpn_fps_upg_fl_ass_smg_sho_peqbox"] = {value = 5, sell_pc = 20},
    ["wpn_fps_upg_fl_ass_smg_sho_surefire"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_fl_pis_laser"] = {value = 5, sell_pc = 20},
    ["wpn_fps_upg_fl_pis_tlr1"] = {value = 2, sell_pc = 10},
    ["wpn_fps_upg_m4_g_ergo"] = {value = 2, sell_pc = 10},
    ["wpn_fps_upg_m4_g_sniper"] = {value = 2, sell_pc = 10},
    ["wpn_fps_upg_m4_g_standard"] = {value = 1},
    ["wpn_fps_upg_m4_g_standard_vanilla"] = {value = 1},
    ["wpn_fps_upg_m4_m_drum"] = {value = 9},
    ["wpn_fps_upg_m4_m_pmag"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_m4_m_straight"] = {value = 2, sell_pc = 10},
    ["wpn_fps_upg_m4_m_straight_vanilla"] = {value = 1},
    ["wpn_fps_upg_m4_s_adapter"] = {value = 1},
    ["wpn_fps_upg_m4_s_pts"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_m4_s_standard"] = {value = 1, sell_pc = 10},
    ["wpn_fps_upg_m4_s_standard_vanilla"] = {value = 1},
    ["wpn_fps_upg_ns_ass_smg_firepig"] = {value = 5, sell_pc = 10},
    ["wpn_fps_upg_ns_ass_smg_large"] = {value = 5, sell_pc = 10},
    ["wpn_fps_upg_ns_ass_smg_medium"] = {value = 2, sell_pc = 10},
    ["wpn_fps_upg_ns_ass_smg_small"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_ns_ass_smg_stubby"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_ns_ass_smg_tank"] = {value = 4, sell_pc = 10},
    ["wpn_fps_upg_ns_pis_large"] = {value = 5, sell_pc = 10},
    ["wpn_fps_upg_ns_pis_medium"] = {value = 1, sell_pc = 10},
    ["wpn_fps_upg_ns_pis_small"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_ns_shot_shark"] = {value = 5, sell_pc = 10},
    ["wpn_fps_upg_ns_shot_thick"] = {value = 7, sell_pc = 10},
    ["wpn_fps_upg_o_aimpoint"] = {value = 8, sell_pc = 30},
    ["wpn_fps_upg_o_aimpoint_2"] = {value = 1, sell_pc = 10},
    ["wpn_fps_upg_o_docter"] = {value = 5, sell_pc = 20},
    ["wpn_fps_upg_o_eotech"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_o_specter"] = {value = 8, sell_pc = 30},
    ["wpn_fps_upg_o_t1micro"] = {value = 3, sell_pc = 10},
    ["wpn_fps_upg_vg_ass_smg_afg"] = {value = 2},
    ["wpn_fps_upg_vg_ass_smg_stubby"] = {value = 2},
    ["wpn_fps_upg_vg_ass_smg_verticalgrip"] = {value = 2},
    ["wpn_fps_upg_vg_ass_smg_verticalgrip_vanilla"] = {value = 1},
    ["wpn_upg_ak_fg_combo1"] = {value = 1},
    ["wpn_upg_ak_fg_combo2"] = {value = 3, sell_pc = 10},
    ["wpn_upg_ak_fg_combo3"] = {value = 5, sell_pc = 10},
    ["wpn_upg_ak_fg_combo4"] = {value = 1},
    ["wpn_upg_ak_fg_standard"] = {value = 1},
    ["wpn_upg_ak_g_standard"] = {value = 1},
    ["wpn_upg_ak_m_akm"] = {value = 1},
    ["wpn_upg_ak_m_drum"] = {value = 5},
    ["wpn_upg_ak_s_adapter"] = {value = 1},
    ["wpn_upg_ak_s_folding"] = {value = 3, sell_pc = 10},
    ["wpn_upg_ak_s_folding_vanilla"] = {value = 1},
    ["wpn_upg_ak_s_psl"] = {value = 5, sell_pc = 10},
    ["wpn_upg_ak_s_skfoldable"] = {value = 3, sell_pc = 10},
    ["wpn_upg_ak_s_skfoldable_vanilla"] = {value = 1},
    ["wpn_upg_o_marksmansight_front"] = {value = 1},
    ["wpn_upg_o_marksmansight_front_vanilla"] = {value = 1},
    ["wpn_upg_o_marksmansight_rear"] = {value = 3, sell_pc = 10},
    ["wpn_upg_o_marksmansight_rear_vanilla"] = {value = 1},
    ["wpn_upg_saiga_fg_lowerrail"] = {value = 5, sell_pc = 30},
    ["wpn_upg_saiga_fg_standard"] = {value = 1},
    ["wpn_upg_saiga_m_20rnd"] = {value = 1},
}

-- The U2 price lookup searched the original level tree, falling back to 1
-- for the starting AMCAR/Chimano and the skill-unlocked saw.
local legacy_weapon_levels = {
    amcar=1, glock_17=1, saw=1, ak74=1, colt_1911=2, mac10=2,
    new_m4=4, new_raging_bull=6, b92fs=6, r870=8, aug=8,
    new_mp5=13, serbu=13, akm=16, g36=16, olympic=19, mp9=19,
    new_m14=26, saiga=26, akmsu=29, glock_18c=29, ak5=33,
    p90=36, deagle=36, m16=39, huntsman=39
}

local historical_globals = {
    normal=true, superior=true, exceptional=true, infamous=true,
    preorder=true, overkill=true
}

-- TweakData digests money/experience scalars after init and difficulty changes.
-- Decode individual values at the read boundary; do not mutate native tables.
local function numeric(value)
 if type(value) == "string" then return Application:digest_value(value, false) end
 return value
end

local function money_data()
    return tweak_data.money_manager or {}
end

local function global_multiplier(global_value)
    local gv = global_value or "normal"
    local old = money_data().global_value_multipliers or {}
    local value = numeric(old[gv])
    if historical_globals[gv] and type(value) == "number" then
        return value
    end
    -- Later mask/DLC types are still usable in this recreation. Keep their
    -- native classification (not the old six-value table's nonexistent key).
    local loot = tweak_data.lootdrop and tweak_data.lootdrop.global_values
    local entry = loot and loot[gv]
    return entry and entry.value_multiplier or 1
end

local function bonus_multiplier(global_value)
    return numeric((money_data().global_value_bonus_multiplier or {})[global_value]) or 0
end

local function buy_multiplier()
    return managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
        * managers.player:upgrade_value("player", "crime_net_deal", 1)
end

local function weapon_crafting_multiplier()
    return managers.player:upgrade_value("player", "passive_crafting_weapon_multiplier", 1)
        * managers.player:upgrade_value("player", "crafting_weapon_multiplier", 1)
        * buy_multiplier()
end

local function historical_weapon_price(weapon_id)
    local level = legacy_weapon_levels[weapon_id]
    local costs = money_data().weapon_cost
    if level and costs then return numeric(costs[level] or costs[1]) end
end

local original_weapon_pc = MoneyManager._get_weapon_pc
function MoneyManager:_get_weapon_pc(weapon_id)
    return legacy_weapon_levels[weapon_id] or original_weapon_pc(self, weapon_id)
end

local original_weapon_price = MoneyManager.get_weapon_price
function MoneyManager:get_weapon_price(weapon_id)
    local price = historical_weapon_price(weapon_id)
    if price ~= nil then return price end
    return original_weapon_price(self, weapon_id)
end

local original_weapon_price_modified = MoneyManager.get_weapon_price_modified
function MoneyManager:get_weapon_price_modified(weapon_id)
    local price = historical_weapon_price(weapon_id)
    if price ~= nil then return math.round(price * buy_multiplier()) end
    return original_weapon_price_modified(self, weapon_id)
end

-- The current MoneyManager's transaction methods call these same getters.
-- This also keeps native telemetry, inventory bookkeeping and affordability
-- checks unchanged. The old sale formula does not include equipped part value,
-- since mounted parts are returned to inventory upon sale.
local function historical_part_cost(part_id)
    local data = legacy_parts[part_id]
    local costs = money_data().modify_weapon_cost
    if data and costs then return numeric(costs[data.value] or costs[1]) end
end

local original_modify_price = MoneyManager.get_weapon_modify_price
function MoneyManager:get_weapon_modify_price(weapon_id, part_id, global_value)
    local base = historical_part_cost(part_id)
    if base ~= nil and legacy_weapon_levels[weapon_id] then
        return math.round(base * weapon_crafting_multiplier() * global_multiplier(global_value))
    end
    return original_modify_price(self, weapon_id, part_id, global_value)
end

local original_part_sell = MoneyManager.get_weapon_part_sell_value
function MoneyManager:get_weapon_part_sell_value(part_id, global_value)
    local data = legacy_parts[part_id]
    if data then
        local base = 1000
        local costs = money_data().modify_weapon_cost or {}
        if data.sell_pc then
            base = numeric(costs[math.ceil(data.sell_pc / 10)]) or base
        end
        local lookup = tweak_data.weapon.stats.value
        local index = math.clamp(data.value, 1, #lookup)
        local value = lookup[index] or index
        -- U2 part resale intentionally did not apply a global-value surcharge.
        return math.round(base * value * (numeric(money_data().sell_weapon_multiplier) or 0.25)
            * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
    end
    return original_part_sell(self, part_id, global_value)
end

local original_refund = MoneyManager.refund_weapon_part
function MoneyManager:refund_weapon_part(weapon_id, part_id, global_value)
    local base = historical_part_cost(part_id)
    if base ~= nil and legacy_weapon_levels[weapon_id] then
        local origin = TelemetryConst and TelemetryConst.economy_origin
        local event = origin and origin.refund_weapon_part
        self:_add_to_total(math.round(base * global_multiplier(global_value)),
            {no_offshore = true}, event and (event .. weapon_id .. "_" .. part_id) or nil)
        return
    end
    return original_refund(self, weapon_id, part_id, global_value)
end

-- Historical item values are consulted without editing item rarity, item drop
-- classes or availability. Later masks/materials/patterns use their own native
-- value index, clamped to the historical ten-entry price curve; zero stays free.
local price_categories = {
    masks = "mask_value", colors = "color_value",
    textures = "pattern_value", materials = "material_value"
}

local function legacy_item_value(category, id)
    local prices = legacy_values[category]
    if prices and prices[id] ~= nil then return prices[id] end
    local items = tweak_data.blackmarket and tweak_data.blackmarket[category]
    local item = items and items[id]
    if item then return item.value or 1 end
end

local function raw_mask_item_price(category, id, global_value)
    local value = legacy_item_value(category, id)
    if type(value) ~= "number" or value <= 0 then return 0 end
    local lookup = money_data().masks and money_data().masks[price_categories[category]]
    if not lookup then return nil end
    local index = math.clamp(math.ceil(value), 1, 10)
    return (numeric(lookup[index] or lookup[1]) or 0) * global_multiplier(global_value)
end

local original_mask_part_price = MoneyManager.get_mask_part_price
function MoneyManager:get_mask_part_price(category, id, global_value, mask_id)
    if price_categories[category] and category ~= "masks" then
        local value = raw_mask_item_price(category, id, global_value)
        if value ~= nil then return math.round(value) end
    end
    -- Single-channel modern color categories still follow the modern API.
    return original_mask_part_price(self, category, id, global_value, mask_id)
end

local original_mask_base_value = MoneyManager.get_mask_base_value
function MoneyManager:get_mask_base_value(mask_id, global_value)
    local base = raw_mask_item_price("masks", mask_id, global_value)
    if base ~= nil then return base end
    return original_mask_base_value(self, mask_id, global_value)
end

local function original_default_blueprint()
    return {
        color = {id = "nothing", global_value = "normal"},
        pattern = {id = "no_color_no_material", global_value = "normal"},
        material = {id = "plastic", global_value = "normal"}
    }
end

local function is_split_blueprint(blueprint)
    return blueprint and not blueprint.color
        and (blueprint.color_a or blueprint.color_b or blueprint.color_c)
end

local original_mask_crafting_price = MoneyManager.get_mask_crafting_price
function MoneyManager:get_mask_crafting_price(mask_id, global_value, blueprint, default_blueprint)
    -- Unlike modern 250.1, the classic UI creates a single two-color entry
    -- under blueprint.color. Ignoring it would undercharge and misprice resale.
    -- Native split-color blueprints are left on the native calculation path.
    if is_split_blueprint(blueprint) or (not blueprint and is_split_blueprint(default_blueprint)) then
        return original_mask_crafting_price(self, mask_id, global_value, blueprint, default_blueprint)
    end
    local gv = global_value or "normal"
    blueprint = blueprint or original_default_blueprint()
    local base = raw_mask_item_price("masks", mask_id, gv)
    if base == nil then
        return original_mask_crafting_price(self, mask_id, global_value, blueprint, default_blueprint)
    end
    local price = base
    local bonuses = {normal=0, superior=0, exceptional=0, infamous=0}
    bonuses[gv] = (bonuses[gv] or 0) + 1
    local categories = {material = "materials", pattern = "textures", color = "colors"}
    -- Exact U2 arithmetic rounds the complete raw sum, not each item first.
    for field, category in pairs(categories) do
        local entry = blueprint[field]
        if entry and entry.id then
            local part_gv = entry.global_value or "normal"
            local amount = raw_mask_item_price(category, entry.id, part_gv)
            price = price + (amount or 0)
            bonuses[part_gv] = (bonuses[part_gv] or 0) + 1
        end
    end
    return math.round(price), bonuses
end

function MoneyManager:get_mask_sell_value(mask_id, global_value, blueprint)
    local sell_value, bonuses = self:get_mask_crafting_price(mask_id, global_value, blueprint)
    if sell_value == 0 then return 0 end
    for gv, amount in pairs(bonuses or {}) do
        sell_value = sell_value + sell_value * bonus_multiplier(gv) * math.max(amount - 1, 0)
    end
    return math.round(sell_value * (numeric(money_data().sell_mask_multiplier) or 0.25)
        * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

-- U2 did not sell individual slot unlocks: the classic nine positions are
-- available by default, as in 250.1. Keep native paid expansion for any
-- modern-only UI or save that uses later slots instead of fabricating a price.
