-- Standalone shop regression fixture.
-- Historical price curves and item values are independently evaluated from
-- steam-test1/Payday-2-Pre-Update-153 commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- The selected reference MoneyManager methods below are from that commit.
-- Native transaction entry-point fixtures are from PAYDAY 2 250.1:
-- steam-test1/Payday-2-LuaJIT-Complete commit f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6.
-- Run from the mod repository root: lua tests/shop_u2.lua (or texlua).
function class() return {} end
local dummy=setmetatable({}, {__div=function(a,b) return a end})
Color=setmetatable({}, {__call=function() return dummy end,__index=function() return dummy end})
function Vector3(...) return {...} end
function deep_clone(t) if type(t)~="table" then return t end local r={} for k,v in pairs(t) do r[k]=deep_clone(v) end return r end
math.lerp=function(a,b,t) return a+(b-a)*t end
math.round=function(n) return math.floor(n+0.5) end
math.clamp=function(v,lo,hi) return math.max(lo,math.min(v,hi)) end
math.pow=math.pow or function(a,b) return a^b end
Application={production_build=function() return false end,error=function() end,debug=function() end,stack_dump=function() end}
-- Simulate the engine's opaque scalar digest, preserving exact numbers.
local digest_values, digest_count = {}, 0
Application = Application or {}
function Application:digest_value(value, encode)
 if encode then
  digest_count = digest_count + 1
  local token = "encoded:" .. digest_count
  digest_values[token] = value
  return token
 end
 return assert(digest_values[value], "invalid digest token: " .. tostring(value))
end
local function digest_copy(t)
 if type(t) == "number" then return Application:digest_value(t, true) end
 if type(t) ~= "table" then return t end
 local out = {}
 for k,v in pairs(t) do out[k] = digest_copy(v) end
 return setmetatable(out, getmetatable(t))
end
local function read_number(v)
 return type(v) == "string" and Application:digest_value(v, false) or v
end
function Idstring(s) return {key=function() return s end} end
inspect=tostring
TelemetryConst={economy_origin=setmetatable({}, {__index=function(_,k) return k..":" end})}
-- Independent fixture metadata: the original price input, not the hook's maps.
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
local money = {["global_value_bonus_multiplier"]={["exceptional"]=0.2,["infamous"]=1,["normal"]=0,["overkill"]=20,["preorder"]=0,["superior"]=0.1},["global_value_multipliers"]={["exceptional"]=1,["infamous"]=5,["normal"]=1,["overkill"]=0.01,["preorder"]=1,["superior"]=1},["masks"]={["color_value"]={[1]=6000,[10]=87000,[2]=15000,[3]=24000,[4]=33000,[5]=42000,[6]=51000,[7]=60000,[8]=69000,[9]=78000},["mask_value"]={[1]=8000,[10]=23000,[2]=8000,[3]=9000,[4]=9000,[5]=11000,[6]=12000,[7]=14000,[8]=17000,[9]=19000},["material_value"]={[1]=7000,[10]=87000,[2]=13000,[3]=20000,[4]=29000,[5]=37000,[6]=47000,[7]=56000,[8]=66000,[9]=77000},["pattern_value"]={[1]=6000,[10]=87000,[2]=14000,[3]=22000,[4]=31000,[5]=40000,[6]=49000,[7]=58000,[8]=68000,[9]=77000}},["modify_weapon_cost"]={[1]=14000,[10]=325000,[2]=36000,[3]=65000,[4]=97000,[5]=132000,[6]=168000,[7]=205000,[8]=244000,[9]=284000},["sell_mask_multiplier"]=0.25,["sell_weapon_multiplier"]=0.25,["weapon_cost"]={[1]=12000,[10]=134000,[11]=149000,[12]=164000,[13]=180000,[14]=195000,[15]=211000,[16]=226000,[17]=242000,[18]=258000,[19]=274000,[2]=23000,[20]=290000,[21]=306000,[22]=322000,[23]=339000,[24]=355000,[25]=372000,[26]=388000,[27]=405000,[28]=421000,[29]=438000,[3]=35000,[30]=455000,[31]=472000,[32]=489000,[33]=505000,[34]=522000,[35]=540000,[36]=557000,[37]=574000,[38]=591000,[39]=608000,[4]=48000,[40]=625000,[5]=62000,[6]=76000,[7]=90000,[8]=105000,[9]=119000}}
local bm={weapon_mods={}}
local factory={parts={}}
for category,rows in pairs(legacy_values) do
 bm[category]={}
 for id,value in pairs(rows) do bm[category][id]={value=value,pc=100} end
end
for id,data in pairs(legacy_parts) do
 factory.parts[id]={stats={value=data.value},pc=data.sell_pc}
 bm.weapon_mods[id]={value=data.value,pc=data.sell_pc}
end
local td={money_manager=digest_copy(money),blackmarket=bm,weapon={factory=factory,stats={value={1,2,3,4,5,6,7,8,9,10}}},upgrades={level_tree={},weapon_cost_multiplier={assault_rifle=2}},lootdrop={global_values={normal={value_multiplier=1},infamous={value_multiplier=5},future_dlc={value_multiplier=1.5}}}}
function td:get_value(...) local v=self for _,key in ipairs({...}) do v=type(v)=="table" and v[key] or nil end return read_number(v) end
local levels={amcar=1,glock_17=1,saw=1,ak74=1,colt_1911=2,mac10=2,new_m4=4,new_raging_bull=6,b92fs=6,r870=8,aug=8,new_mp5=13,serbu=13,akm=16,g36=16,olympic=19,mp9=19,new_m14=26,saiga=26,akmsu=29,glock_18c=29,ak5=33,p90=36,deagle=36,m16=39,huntsman=39}
for id,lvl in pairs(levels) do
 td.weapon[id]={categories={"assault_rifle"}}
 td.upgrades.level_tree[lvl]=td.upgrades.level_tree[lvl] or {upgrades={}}
 table.insert(td.upgrades.level_tree[lvl].upgrades,id)
end
td.weapon.future={categories={"assault_rifle"}}
tweak_data=td
local basic_bp={color={id="nothing",global_value="normal"},pattern={id="no_color_no_material",global_value="normal"},material={id="plastic",global_value="normal"}}
local upgrades={buy_cost_multiplier=0.8,crime_net_deal=0.95,sell_cost_multiplier=1.2,crafting_weapon_multiplier=0.8,passive_crafting_weapon_multiplier=0.95,crafting_mask_multiplier=0.9,passive_crafting_mask_multiplier=0.95}
managers={player={upgrade_value=function(_,_,key,default) return upgrades[key] or default or 0 end},
blackmarket={get_weapon_data=function() return {level=40} end,get_default_mask_blueprint=function() return deep_clone(basic_bp) end,get_mask_default_blueprint=function() return {material=basic_bp.material,materials=basic_bp.material,pattern=basic_bp.pattern,textures=basic_bp.pattern,color_a={id="nothing"},color_b={id="nothing"},color_c={id="nothing"}} end,get_crafted_category_slot=function(_,cat,slot) return {weapon_id="new_m4",blueprint={}} end}}
-- Direct old/new reference methods: exact relevant pricing and transaction
-- behavior, intentionally not imported from the mod under test.
MoneyManager={}
function MoneyManager:_get_pc_entry(entry)
	if not entry then
		Application:error("MoneyManager:_get_pc_entry. No entry")
		return 5
	end
	local pcs = entry.pcs
	local pc_value
	if not pcs then
		local pc = entry.pc
		if not pc then
		else
			pc_value = pc
		end
	else
		pc_value = pcs[1]
		for _, pcv in ipairs(pcs) do
			pc_value = math.min(pc_value, pcv)
		end
	end
	return pc_value
end

function MoneyManager:_get_weapon_pc(weapon_id)
	local weapon_level
	for level, level_data in pairs(tweak_data.upgrades.level_tree) do
		for _, upgrade in ipairs(level_data.upgrades) do
			if upgrade == weapon_id then
				weapon_level = level
				break
			end
		end
	end
	if not weapon_level then
		Application:error("DIDN'T FIND LEVEL FOR", weapon_id)
		weapon_level = 1
	end
	local pc = math.ceil(weapon_level)
	return pc
end

function MoneyManager:get_weapon_price(weapon_id)
	local pc = self:_get_weapon_pc(weapon_id)
	if not tweak_data.money_manager.weapon_cost[pc] then
		pc = 1
	end
	return tweak_data:get_value("money_manager", "weapon_cost", pc)
end

function MoneyManager:get_weapon_price_modified(weapon_id)
	local pc = self:_get_weapon_pc(weapon_id)
	if not tweak_data.money_manager.weapon_cost[pc] then
		pc = 1
	end
	return math.round(tweak_data:get_value("money_manager", "weapon_cost", pc) * managers.player:upgrade_value("player", "buy_cost_multiplier", 1) * managers.player:upgrade_value("player", "crime_net_deal", 1))
end

function MoneyManager:get_weapon_sell_value(weapon_id)
	return math.round(self:get_weapon_price(weapon_id) * tweak_data:get_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:get_weapon_slot_sell_value(category, slot)
	local crafted_item = managers.blackmarket:get_crafted_category_slot(category, slot)
	if not crafted_item then
		return 0
	end
	local weapon_id = crafted_item.weapon_id
	local blueprint = crafted_item.blueprint
	local base_value = self:get_weapon_price(weapon_id)
	local parts_value = 0
	return math.round((base_value + parts_value) * tweak_data:get_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:get_weapon_modify_price(weapon_id, part_id, global_value)
	local star_value
	local pc_value = tweak_data.blackmarket.weapon_mods[part_id].value or 1
	local mod_price = tweak_data:get_value("money_manager", "modify_weapon_cost", pc_value)
	local global_value_multiplier = tweak_data:get_value("money_manager", "global_value_multipliers", global_value or "normal")
	local crafting_multiplier = managers.player:upgrade_value("player", "passive_crafting_weapon_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crafting_weapon_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crime_net_deal", 1)
	local total_price = mod_price * crafting_multiplier * global_value_multiplier
	return math.round(total_price)
end

function MoneyManager:get_weapon_part_sell_value(part_id, global_value)
	local part = tweak_data.weapon.factory.parts[part_id]
	local mod_price = 1000
	if part then
		local pc_value = self:_get_pc_entry(part)
		if pc_value then
			local star_value = math.ceil(pc_value / 10)
			mod_price = tweak_data:get_value("money_manager", "modify_weapon_cost", star_value)
		end
		local stats_value = part.stats
		stats_value = stats_value and stats_value.value or 1
		mod_price = mod_price * tweak_data.weapon.stats.value[math.clamp(stats_value, 1, #tweak_data.weapon.stats.value)]
	end
	return math.round(mod_price * tweak_data:get_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:get_mask_part_price(category, id, global_value)
	local part_pc = self:_get_pc_entry(tweak_data.blackmarket[category][id]) or 0
	local star_value = part_pc == 0 and part_pc or math.ceil(part_pc / 10)
	local part_name_converter = {
		textures = "pattern",
		materials = "material",
		colors = "color"
	}
	local gv_multiplier = tweak_data:get_value("money_manager", "global_value_multipliers", global_value)
	local value = tweak_data.blackmarket[category][id].value or 1
	local pv = tweak_data:get_value("money_manager", "masks", part_name_converter[category] .. "_value", value) or 0
	return math.round(pv * gv_multiplier)
end

function MoneyManager:get_mask_crafting_price(mask_id, global_value, blueprint)
	local bonus_global_values = {
		normal = 0,
		superior = 0,
		exceptional = 0,
		infamous = 0
	}
	local pc_value = tweak_data.blackmarket.masks[mask_id].value or 1
	local star_value = pc_value and math.ceil(pc_value) or 1
	local base_value = tweak_data:get_value("money_manager", "masks", "mask_value", star_value) * tweak_data:get_value("money_manager", "global_value_multipliers", global_value)
	local parts_value = 0
	local part_name_converter = {
		pattern = "textures",
		material = "materials",
		color = "colors"
	}
	bonus_global_values[global_value] = (bonus_global_values[global_value] or 0) + 1
	blueprint = blueprint or managers.blackmarket:get_default_mask_blueprint()
	for id, data in pairs(blueprint) do
		local part_pc = self:_get_pc_entry(tweak_data.blackmarket[part_name_converter[id]][data.id]) or 0
		star_value = tweak_data.blackmarket[part_name_converter[id]][data.id].value or 1
		local gv_multiplier = tweak_data:get_value("money_manager", "global_value_multipliers", data.global_value)
		bonus_global_values[data.global_value] = (bonus_global_values[data.global_value] or 0) + 1
		local pv = tweak_data:get_value("money_manager", "masks", id .. "_value", star_value) or 0
		parts_value = parts_value + pv * gv_multiplier
	end
	return math.round(base_value + parts_value), bonus_global_values
end

function MoneyManager:get_mask_crafting_price_modified(mask_id, global_value, blueprint)
	local mask_price = self:get_mask_crafting_price(mask_id, global_value, blueprint)
	local crafting_multiplier = managers.player:upgrade_value("player", "passive_crafting_mask_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crafting_mask_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crime_net_deal", 1)
	local total_price = mask_price * crafting_multiplier
	return math.round(total_price)
end

function MoneyManager:get_mask_sell_value(mask_id, global_value, blueprint)
	local sell_value, bonuses = self:get_mask_crafting_price(mask_id, global_value, blueprint)
	local bonus_multiplier
	for gv, amount in pairs(bonuses) do
		bonus_multiplier = tweak_data:get_value("money_manager", "global_value_bonus_multiplier", gv) * math.max(amount - 1, 0)
		sell_value = sell_value + sell_value * bonus_multiplier
	end
	return math.round(sell_value * tweak_data:get_value("money_manager", "sell_mask_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

local old_class=MoneyManager; MoneyManager={}
function MoneyManager:_get_pc_entry(entry)
	if not entry then
		Application:error("MoneyManager:_get_pc_entry. No entry")

		return 5
	end

	local pcs = entry.pcs
	local pc_value

	if not pcs then
		local pc = entry.pc

		if not pc then
			-- Nothing
		else
			pc_value = pc
		end
	else
		pc_value = pcs[1]

		for _, pcv in ipairs(pcs) do
			pc_value = math.min(pc_value, pcv)
		end
	end

	return pc_value
end

function MoneyManager:_get_weapon_pc(weapon_id)
	local weapon_data = managers.blackmarket:get_weapon_data(weapon_id) or {}
	local weapon_level = weapon_data.level

	if not weapon_level then
		Application:error("DIDN'T FIND LEVEL FOR", weapon_id)

		weapon_level = 1
	end

	local pc = math.ceil(weapon_level)

	return pc
end

function MoneyManager:get_tweak_value(...)
	local value = tweak_data:get_value(...)

	if not value then
		Application:error("[MoneyManager:get_tweak_value] tweak data value non existent!", inspect({
			...
		}))
		Application:stack_dump()
	end

	return value or 0
end

function MoneyManager:get_weapon_price(weapon_id)
	local pc = self:_get_weapon_pc(weapon_id)

	if not tweak_data.money_manager.weapon_cost[pc] then
		if pc and pc > #tweak_data.money_manager.weapon_cost then
			pc = #tweak_data.money_manager.weapon_cost
		else
			pc = 1
		end
	end

	local cost = self:get_tweak_value("money_manager", "weapon_cost", pc)
	local cost_multiplier = 1

	do
		local weapon_tweak_data = tweak_data.weapon[weapon_id]
		local category = weapon_tweak_data and weapon_tweak_data.categories[1]

		cost_multiplier = cost_multiplier * (category and tweak_data.upgrades.weapon_cost_multiplier[category] or 1)
	end

	return math.round(cost * cost_multiplier)
end

function MoneyManager:get_weapon_price_modified(weapon_id)
	local pc = self:_get_weapon_pc(weapon_id)

	if not tweak_data.money_manager.weapon_cost[pc] then
		if pc and pc > #tweak_data.money_manager.weapon_cost then
			pc = #tweak_data.money_manager.weapon_cost
		else
			pc = 1
		end
	end

	local cost = self:get_tweak_value("money_manager", "weapon_cost", pc)
	local cost_multiplier = 1

	cost_multiplier = cost_multiplier * managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
	cost_multiplier = cost_multiplier * managers.player:upgrade_value("player", "crime_net_deal", 1)

	do
		local weapon_tweak_data = tweak_data.weapon[weapon_id]
		local category = weapon_tweak_data and weapon_tweak_data.categories[1]

		cost_multiplier = cost_multiplier * (category and tweak_data.upgrades.weapon_cost_multiplier[category] or 1)
	end

	return math.round(cost * cost_multiplier)
end

function MoneyManager:get_weapon_sell_value(weapon_id)
	return math.round(self:get_weapon_price(weapon_id) * self:get_tweak_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:get_weapon_slot_sell_value(category, slot)
	local crafted_item = managers.blackmarket:get_crafted_category_slot(category, slot)

	if not crafted_item then
		return 0
	end

	local weapon_id = crafted_item.weapon_id
	local blueprint = crafted_item.blueprint
	local base_value = self:get_weapon_price(weapon_id)
	local parts_value = 0

	return math.round((base_value + parts_value) * self:get_tweak_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:can_afford_weapon(weapon_id)
	return self:total() >= self:get_weapon_price_modified(weapon_id)
end

function MoneyManager:on_buy_weapon_platform(weapon_id, discount)
	local amount = self:get_weapon_price_modified(weapon_id)

	self:_deduct_from_total(math.round(amount * (discount and self:get_tweak_value("money_manager", "sell_weapon_multiplier") or 1)), TelemetryConst.economy_origin.buy_weapon_platform .. weapon_id)
end

function MoneyManager:on_sell_weapon(category, slot)
	local amount = self:get_weapon_slot_sell_value(category, slot)

	self:_add_to_total(amount, {
		no_offshore = true
	}, TelemetryConst.economy_origin.sell_weapon .. category)
end

function MoneyManager:get_weapon_part_sell_value(part_id, global_value)
	local part = tweak_data.weapon.factory.parts[part_id]
	local mod_price = 1000

	if part then
		local pc_value = self:_get_pc_entry(part)

		if pc_value then
			local star_value = math.ceil(pc_value / 10)

			mod_price = self:get_tweak_value("money_manager", "modify_weapon_cost", star_value)
		end

		local stats_value = part.stats

		stats_value = stats_value and stats_value.value or 1
		mod_price = mod_price * tweak_data.weapon.stats.value[math.clamp(stats_value, 1, #tweak_data.weapon.stats.value)]
	end

	return math.round(mod_price * self:get_tweak_value("money_manager", "sell_weapon_multiplier") * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:on_sell_weapon_part(part_id, global_value)
	local amount = self:get_weapon_part_sell_value(part_id, global_value)

	Application:debug("value of removed weapon part", amount)
	self:_add_to_total(amount, {
		no_offshore = true
	}, TelemetryConst.economy_origin.sell_weapon_part .. part_id)
end

function MoneyManager:refund_weapon_part(weapon_id, part_id, global_value)
	local pc_value = tweak_data.blackmarket.weapon_mods and tweak_data.blackmarket.weapon_mods[part_id] and tweak_data.blackmarket.weapon_mods[part_id].value or 1
	local mod_price = self:get_tweak_value("money_manager", "modify_weapon_cost", pc_value)
	local gv_tweak_data = tweak_data.lootdrop.global_values[global_value or "normal"]
	local global_value_multiplier = gv_tweak_data and gv_tweak_data.value_multiplier or 1

	self:_add_to_total(math.round(mod_price * global_value_multiplier), {
		no_offshore = true
	}, TelemetryConst.economy_origin.refund_weapon_part .. weapon_id .. "_" .. part_id)
end

function MoneyManager:get_weapon_modify_price(weapon_id, part_id, global_value)
	local star_value
	local pc_value = tweak_data.blackmarket.weapon_mods and tweak_data.blackmarket.weapon_mods[part_id] and tweak_data.blackmarket.weapon_mods[part_id].value or 1
	local mod_price = pc_value > 0 and self:get_tweak_value("money_manager", "modify_weapon_cost", pc_value) or 0
	local gv_tweak_data = tweak_data.lootdrop.global_values[global_value or "normal"]
	local global_value_multiplier = gv_tweak_data and gv_tweak_data.value_multiplier or 1
	local cost_multiplier = 1
	local crafting_multiplier = managers.player:upgrade_value("player", "passive_crafting_weapon_multiplier", 1)

	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crafting_weapon_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crime_net_deal", 1)

	do
		local weapon_tweak_data = tweak_data.weapon[weapon_id]
		local category = weapon_tweak_data and weapon_tweak_data.categories[1]

		cost_multiplier = cost_multiplier * (category and tweak_data.upgrades.weapon_cost_multiplier[category] or 1)
	end

	local total_price = mod_price * crafting_multiplier * global_value_multiplier * cost_multiplier

	return math.round(total_price)
end

function MoneyManager:can_afford_weapon_modification(weapon_id, part_id, global_value)
	return self:total() >= self:get_weapon_modify_price(weapon_id, part_id, global_value)
end

function MoneyManager:on_buy_weapon_modification(weapon_id, part_id, global_value)
	local amount = self:get_weapon_modify_price(weapon_id, part_id, global_value)

	self:_deduct_from_total(amount, TelemetryConst.economy_origin.buy_weapon_modification .. weapon_id .. "_" .. part_id)
end

function MoneyManager:get_mask_crafting_multipliers()
	local crafting_multiplier = managers.player:upgrade_value("player", "passive_crafting_mask_multiplier", 1)

	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crafting_mask_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "buy_cost_multiplier", 1)
	crafting_multiplier = crafting_multiplier * managers.player:upgrade_value("player", "crime_net_deal", 1)

	return crafting_multiplier
end

function MoneyManager:get_mask_part_price_modified(category, id, global_value, mask_id)
	local mask_part_price = self:get_mask_part_price(category, id, global_value, mask_id)
	local crafting_multiplier = self:get_mask_crafting_multipliers()
	local total_price = mask_part_price * crafting_multiplier

	return math.round(total_price)
end

function MoneyManager:get_mask_crafting_price_modified(mask_id, global_value, blueprint, default_blueprint)
	local mask_price = self:get_mask_crafting_price(mask_id, global_value, blueprint, default_blueprint)
	local crafting_multiplier = self:get_mask_crafting_multipliers()
	local total_price = mask_price * crafting_multiplier

	return math.round(total_price)
end

function MoneyManager:get_mask_base_value_modified(mask_id, global_value)
	local base_value = self:get_mask_base_value(mask_id, global_value)
	local crafting_multiplier = self:get_mask_crafting_multipliers()
	local total_value = base_value * crafting_multiplier

	return math.round(total_value)
end

function MoneyManager:get_mask_part_price(category, id, global_value, mask_id)
	local cached_part_id = self:get_cached_mask_part_id(category, id, global_value, mask_id)

	self._cached_mask_part_prices = self._cached_mask_part_prices or {}

	if self._cached_mask_part_prices[cached_part_id] then
		return self._cached_mask_part_prices[cached_part_id]
	end

	local mask_default_blueprint = mask_id and managers.blackmarket:get_mask_default_blueprint(mask_id)

	if mask_default_blueprint and mask_default_blueprint[category] and mask_default_blueprint[category].id == id then
		return 0
	end

	local part_name_converter = {
		colors = "color",
		materials = "material",
		textures = "pattern"
	}

	part_name_converter.color_a = part_name_converter.materials
	part_name_converter.color_b = part_name_converter.materials
	part_name_converter.color_c = part_name_converter.materials
	part_name_converter.mask_colors = part_name_converter.materials
	part_name_converter.colors = nil

	local gv_tweak_data = tweak_data.lootdrop.global_values[global_value or "normal"]
	local gv_multiplier = gv_tweak_data and gv_tweak_data.value_multiplier or 1
	local value = tweak_data.blackmarket[category] and tweak_data.blackmarket[category][id] and tweak_data.blackmarket[category][id].value or 1
	local part_value = value > 0 and self:get_tweak_value("money_manager", "masks", tostring(part_name_converter[category]) .. "_value", value) or 0
	local price = math.round(part_value * gv_multiplier)

	self._cached_mask_part_prices[cached_part_id] = price

	return price
end

function MoneyManager:get_mask_crafting_price(mask_id, global_value, blueprint, default_blueprint)
	local bonus_global_values = {
		exceptional = 0,
		infamous = 0,
		normal = 0,
		superior = 0
	}

	default_blueprint = default_blueprint or managers.blackmarket:get_mask_default_blueprint(mask_id) or {}
	blueprint = blueprint or default_blueprint

	local pc_value = tweak_data.blackmarket.masks and tweak_data.blackmarket.masks[mask_id] and tweak_data.blackmarket.masks[mask_id].value or 1
	local mask_gv = global_value or "normal"
	local base_value = self:get_mask_base_value(mask_id, global_value)

	bonus_global_values[mask_gv] = (bonus_global_values[mask_gv] or 0) + 1

	local function get_part_price(category, data)
		if not data then
			return 0
		end

		local id = data.id
		local gv = data.global_value

		if not default_blueprint[category] or default_blueprint[category].id ~= id then
			return self:get_mask_part_price(category, id, gv or "normal", mask_id)
		end

		return 0
	end

	local pattern_price = get_part_price("textures", blueprint.pattern)
	local material_price = get_part_price("materials", blueprint.material)
	local color_a_price = get_part_price("materials", blueprint.color_a)
	local color_b_price = get_part_price("materials", blueprint.color_b)
	local color_c_price = get_part_price("materials", blueprint.color_c)

	if blueprint.color_a and blueprint.color_b and blueprint.color_a.id == blueprint.color_b.id then
		color_b_price = 0

		if blueprint.color_c and blueprint.color_b.id == blueprint.color_c.id then
			color_c_price = 0
		end
	end

	local parts_value = pattern_price + material_price + color_a_price + color_b_price

	return math.round(base_value + parts_value), bonus_global_values
end

function MoneyManager:get_mask_base_value(mask_id, global_value)
	local pc_value = tweak_data.blackmarket.masks[mask_id] and tweak_data.blackmarket.masks[mask_id].value or 1
	local mask_gv = global_value or "normal"
	local base_value

	if pc_value > 0 then
		local gv_tweak_data = tweak_data.lootdrop.global_values[mask_gv]
		local global_value_multiplier = gv_tweak_data and gv_tweak_data.value_multiplier or 1

		base_value = self:get_tweak_value("money_manager", "masks", "mask_value", pc_value) * global_value_multiplier
	else
		base_value = 0
	end

	return base_value
end

function MoneyManager:get_mask_sell_value(mask_id, global_value, blueprint)
	local sell_value, bonuses = self:get_mask_crafting_price(mask_id, global_value, blueprint)

	if sell_value == 0 then
		return sell_value
	end

	local bonus_multiplier

	for gv, amount in pairs(bonuses) do
		bonus_multiplier = (self:get_tweak_value("money_manager", "global_value_bonus_multiplier", gv) or 0) * math.max(amount - 1, 0)
		sell_value = sell_value + sell_value * bonus_multiplier
	end

	return math.round(sell_value * (self:get_tweak_value("money_manager", "sell_mask_multiplier") or 0) * managers.player:upgrade_value("player", "sell_cost_multiplier", 1))
end

function MoneyManager:get_mask_slot_sell_value(slot)
	local mask = managers.blackmarket:get_crafted_category_slot("masks", slot)

	if not mask then
		return 0
	end

	return math.round(self:get_mask_sell_value(mask.mask_id, mask.global_value, mask.blueprint))
end

function MoneyManager:can_afford_mask_crafting(mask_id, global_value, blueprint)
	return self:total() >= self:get_mask_crafting_price_modified(mask_id, global_value, blueprint)
end

function MoneyManager:on_buy_mask(mask_id, global_value, blueprint, default_blueprint)
	local amount = self:get_mask_crafting_price_modified(mask_id, global_value, blueprint, default_blueprint)

	self:_deduct_from_total(amount, TelemetryConst.economy_origin.buy_mask .. mask_id)
end

function MoneyManager:on_sell_mask(mask_id, global_value, blueprint)
	local amount = self:get_mask_sell_value(mask_id, global_value, blueprint)

	self:_add_to_total(amount, {
		no_offshore = true
	}, TelemetryConst.economy_origin.sell_mask .. mask_id)
end

function MoneyManager:get_cached_mask_part_id(category, id, global_value, mask_id)
	return Idstring(string.format("%s%s%s%s", category, id, global_value, mask_id)):key()
end

dofile("hooks/economy/shop_moneymanager.lua")
local old=setmetatable({}, {__index=old_class})
local new=setmetatable({}, {__index=MoneyManager})
function new:total() return 10000000 end
function new:_deduct_from_total(n,event) self.last_deduct=n;self.last_event=event end
function new:_add_to_total(n,opts,event) self.last_credit=n;self.last_event=event end
local count=0
local function eq(a,b,what) count=count+1;assert(a==b,tostring(what)..": "..tostring(a).." vs "..tostring(b)) end
eq(new:get_weapon_slot_sell_value("primaries",1),old:get_weapon_slot_sell_value("primaries",1),"native inventory slot sale value after digest")
-- Direct U2 vs port comparisons for every historical firearm and attachment,
-- all inventory categories and full prices with differing skill multipliers.
for id in pairs(levels) do
 eq(new:get_weapon_price(id),old:get_weapon_price(id),id..": price")
 eq(new:get_weapon_price_modified(id),old:get_weapon_price_modified(id),id..": modified")
 eq(new:get_weapon_sell_value(id),old:get_weapon_sell_value(id),id..": sale")
 assert(new:can_afford_weapon(id))
 new:on_buy_weapon_platform(id)
 eq(new.last_deduct,old:get_weapon_price_modified(id),id..": transaction")
end
for id in pairs(factory.parts) do
 for _,gv in ipairs({"normal","infamous"}) do
  eq(new:get_weapon_modify_price("new_m4",id,gv),old:get_weapon_modify_price("new_m4",id,gv),id..": modify "..gv)
 end
 eq(new:get_weapon_part_sell_value(id,"normal"),old:get_weapon_part_sell_value(id,"normal"),id..": part resale")
end
for _,cat in ipairs({"materials","textures","colors"}) do
 for id in pairs(bm[cat]) do eq(new:get_mask_part_price(cat,id,"infamous"),old:get_mask_part_price(cat,id,"infamous"),cat.." "..id) end
end
for id in pairs(bm.masks) do
 eq(new:get_mask_crafting_price(id,"normal"),old:get_mask_crafting_price(id,"normal"),id..": default craft")
 eq(new:get_mask_sell_value(id,"normal"),old:get_mask_sell_value(id,"normal"),id..": default sale")
end
local custom_bp={color={id="red_blue",global_value="infamous"},pattern={id="solidfirst",global_value="infamous"},material={id="plastic",global_value="normal"}}
if not bm.colors.red_blue then for id in pairs(bm.colors) do if id~="nothing" then custom_bp.color.id=id;break end end end
local old_price,old_bonuses=old:get_mask_crafting_price("dallas","infamous",custom_bp)
local new_price,new_bonuses=new:get_mask_crafting_price("dallas","infamous",custom_bp)
eq(new_price,old_price,"full mask craft")
eq(new_bonuses.infamous,old_bonuses.infamous,"mask bonus count")
eq(new:get_mask_crafting_price_modified("dallas","infamous",custom_bp),old:get_mask_crafting_price_modified("dallas","infamous",custom_bp),"mask craft discounts")
assert(new:can_afford_mask_crafting("dallas","infamous",custom_bp))
new:on_buy_mask("dallas","infamous",custom_bp)
eq(new.last_deduct,old:get_mask_crafting_price_modified("dallas","infamous",custom_bp),"mask purchase deduction")
new:on_sell_mask("dallas","infamous",custom_bp)
eq(new.last_credit,old:get_mask_sell_value("dallas","infamous",custom_bp),"mask sale credit")
new:on_buy_weapon_modification("new_m4","wpn_fps_upg_ns_ass_smg_large","normal")
eq(new.last_deduct,old:get_weapon_modify_price("new_m4","wpn_fps_upg_ns_ass_smg_large","normal"),"mod purchase deduction")
new:on_sell_weapon_part("wpn_fps_upg_ns_ass_smg_large","normal")
eq(new.last_credit,old:get_weapon_part_sell_value("wpn_fps_upg_ns_ass_smg_large","normal"),"mod sale credit")
new:refund_weapon_part("new_m4","wpn_fps_upg_ns_ass_smg_large","infamous")
eq(new.last_credit,money.modify_weapon_cost[5]*5,"mod refund")
new:on_sell_weapon("primaries",1)
eq(new.last_credit,old:get_weapon_slot_sell_value("primaries",1),"weapon sale credit")
-- Verify historical metadata wins over modified modern item values.
local historical_price=new:get_mask_part_price("colors",custom_bp.color.id,"normal")
bm.colors[custom_bp.color.id].value=10
eq(new:get_mask_part_price("colors",custom_bp.color.id,"normal"),historical_price,"historical color value")
local historical_mod=new:get_weapon_modify_price("new_m4","wpn_fps_upg_ns_ass_smg_large","normal")
bm.weapon_mods.wpn_fps_upg_ns_ass_smg_large.value=10
eq(new:get_weapon_modify_price("new_m4","wpn_fps_upg_ns_ass_smg_large","normal"),historical_mod,"historical mod value")
bm.masks.future_mask={value=30};bm.materials.future_material={value=17};bm.colors.future_color={value=0}
eq(new:get_mask_base_value("future_mask","future_dlc"),money.masks.mask_value[10]*1.5,"future mask fallback")
eq(new:get_mask_part_price("materials","future_material","future_dlc"),math.round(money.masks.material_value[10]*1.5),"future material fallback")
eq(new:get_mask_part_price("colors","future_color","future_dlc"),0,"future free color fallback")
eq(new:get_weapon_price("future"),money.weapon_cost[40]*2,"modern-only weapon delegated")
local split={material=basic_bp.material,pattern=basic_bp.pattern,color_a={id="nothing"},color_b={id="nothing"},color_c={id="nothing"}}
eq(new:get_mask_crafting_price("future_mask","future_dlc",split),math.round(new:get_mask_base_value("future_mask","future_dlc")),"native split blueprint delegated")
-- Verify legacy remove does not sell an item; modern inventory sale still calls native.
BlackMarketManager={on_sell_weapon_part=function(self,part,gv) self.sale={part,gv} end,remove_weapon_part=function(self,...) self.remove={...};return true end}
dofile("hooks/economy/shop_blackmarket.lua")
local bmgr=setmetatable({}, {__index=BlackMarketManager})
assert(bmgr:on_sell_weapon_part("primaries",1,"normal","part"))
eq(bmgr.remove[4],"part","old remove argument")
eq(bmgr.sale,nil,"old remove no sale")
bmgr:on_sell_weapon_part("part","infamous")
eq(bmgr.sale[1],"part","native sale item")
eq(bmgr.sale[2],"infamous","native sale global value")
-- Also support raw values before the game encodes them on init.
tweak_data.money_manager=money
eq(new:get_weapon_price("new_m4"),money.weapon_cost[4],"raw weapon value before digest")
print("PASS "..count.." direct old/current price, transaction, compatibility comparisons with opaque digested values")
