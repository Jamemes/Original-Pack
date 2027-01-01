-- Update 2 (Steam test1 source commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b):
-- the 26 weapon rows, original index lookups and 266 factory part deltas below were
-- evaluated from the original Lua initializers, not copied from the modern balance.
-- This is a data overlay on top of the current engine: do not replace factory units,
-- default blueprints, unlock metadata, or modern-only weapon definitions.

local legacy_lookups = {["alert_size"]={[1]=30000,[10]=1800,[11]=1500,[12]=1200,[13]=1000,[14]=900,[15]=800,[16]=700,[17]=600,[18]=500,[19]=400,[2]=20000,[20]=200,[3]=15000,[4]=10000,[5]=7500,[6]=6000,[7]=4500,[8]=4000,[9]=3500},["concealment"]={[1]=0.5,[10]=1.15,[11]=1.15,[12]=1.15,[13]=1.15,[14]=1.15,[15]=1.15,[16]=1.15,[17]=1.15,[18]=1.15,[19]=1.15,[2]=0.5,[20]=1.15,[21]=1.35,[22]=1.35,[23]=1.35,[24]=1.35,[25]=1.35,[26]=1.35,[27]=1.35,[28]=1.35,[29]=1.5,[3]=0.75,[30]=1.5,[4]=0.75,[5]=0.75,[6]=0.75,[7]=0.75,[8]=0.75,[9]=0.75},["damage"]={[1]=1,[10]=2.25,[11]=2.5,[12]=2.75,[13]=3,[14]=3.25,[15]=3.5,[16]=3.75,[17]=4,[18]=4.25,[19]=4.5,[2]=1.1,[20]=4.75,[21]=5,[22]=5.5,[23]=6,[24]=6.5,[25]=7,[26]=7.5,[27]=8,[28]=8.5,[29]=9,[3]=1.2,[30]=9.5,[31]=10,[32]=10.5,[33]=11,[34]=11.5,[35]=12,[4]=1.3,[5]=1.4,[6]=1.5,[7]=1.6,[8]=1.75,[9]=2},["extra_ammo"]={[1]=-10,[10]=8,[11]=10,[12]=12,[13]=14,[14]=16,[15]=18,[16]=20,[17]=22,[18]=24,[19]=26,[2]=-8,[20]=28,[21]=30,[22]=32,[23]=34,[24]=36,[25]=38,[26]=40,[27]=42,[28]=44,[29]=46,[3]=-6,[30]=48,[31]=50,[4]=-4,[5]=-2,[6]=0,[7]=2,[8]=4,[9]=6},["recoil"]={[1]=3,[10]=0.9,[11]=0.8,[12]=0.7,[13]=0.6,[14]=0.5,[2]=2.7,[3]=2.4,[4]=2.2,[5]=2,[6]=1.7,[7]=1.4,[8]=1.2,[9]=1},["spread"]={[1]=2,[10]=0.2,[2]=1.8,[3]=1.6,[4]=1.4,[5]=1.2,[6]=1,[7]=0.8,[8]=0.6,[9]=0.4},["spread_moving"]={[1]=3,[10]=0.9,[11]=0.8,[12]=0.7,[13]=0.6,[14]=0.5,[2]=2.7,[3]=2.4,[4]=2.2,[5]=2,[6]=1.7,[7]=1.4,[8]=1.2,[9]=1},["suppression"]={[1]=4.5,[10]=1.6,[11]=1.5,[12]=1.4,[13]=1.3,[14]=1.2,[15]=1.1,[16]=1,[17]=0.8,[18]=0.6,[19]=0.4,[2]=3.9,[20]=0.2,[3]=3.6,[4]=3.3,[5]=3,[6]=2.8,[7]=2.6,[8]=2.4,[9]=2.2},["value"]={[1]=1,[10]=10,[2]=2,[3]=3,[4]=4,[5]=5,[6]=6,[7]=7,[8]=8,[9]=9},["zoom"]={[1]=63,[10]=20,[2]=60,[3]=55,[4]=50,[5]=45,[6]=40,[7]=35,[8]=30,[9]=25}}
local legacy_weapons = {
["ak5"]={["AMMO_MAX"]=150,["AMMO_PICKUP"]={[1]=3.0,[2]=7.5},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=5,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.13},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=21,["damage"]=9,["extra_ammo"]=6,["recoil"]=11,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.47,["reload_not_empty"]=2.25,["unequip"]=0.7}},
["ak74"]={["AMMO_MAX"]=120,["AMMO_PICKUP"]={[1]=2.4,[2]=6.0},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=4,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.14},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=18,["damage"]=11,["extra_ammo"]=6,["recoil"]=9,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.4,["reload_not_empty"]=2.3,["unequip"]=0.7}},
["akm"]={["AMMO_MAX"]=90,["AMMO_PICKUP"]={[1]=1.8,[2]=4.5},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1.25,["NR_CLIPS_MAX"]=3,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.16},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=18,["damage"]=17,["extra_ammo"]=6,["recoil"]=7,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.4,["reload_not_empty"]=2.3,["unequip"]=0.8}},
["akmsu"]={["AMMO_MAX"]=60,["AMMO_PICKUP"]={[1]=1.2,[2]=3.0},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=2,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.12},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=12,["extra_ammo"]=6,["recoil"]=4,["spread"]=3,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.4,["reload_not_empty"]=2.3,["unequip"]=0.65}},
["amcar"]={["AMMO_MAX"]=180,["AMMO_PICKUP"]={[1]=3.6,[2]=9.0},["CLIP_AMMO_MAX"]=20,["DAMAGE"]=1,["NR_CLIPS_MAX"]=9,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.11},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=7,["extra_ammo"]=6,["recoil"]=8,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.7,["reload_empty"]=3,["reload_not_empty"]=2.25,["unequip"]=0.8}},
["aug"]={["AMMO_MAX"]=120,["AMMO_PICKUP"]={[1]=2.4,[2]=6.0},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=4,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.12},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.6,["moving_offset"]=0.5,["offset"]=0.4},["standing"]={["kick_offset"]=0.7,["moving_offset"]=0.6,["offset"]=0.5},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["spread"]={["crouching"]=8.75,["moving_crouching"]=12.25,["moving_standing"]=12.25,["moving_steelsight"]=3.0,["standing"]=8.75,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=10,["extra_ammo"]=6,["recoil"]=6,["spread"]=8,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.6,["reload_empty"]=3.3,["reload_not_empty"]=2.5,["unequip"]=0.72}},
["b92fs"]={["AMMO_MAX"]=154,["AMMO_PICKUP"]={[1]=3.08,[2]=7.7},["CLIP_AMMO_MAX"]=14,["DAMAGE"]=1,["NR_CLIPS_MAX"]=11,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.6,["offset"]=0.1},["standing"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.2},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.09},["spread"]={["crouching"]=1.75,["moving_crouching"]=1.75,["moving_standing"]=1.75,["moving_steelsight"]=2,["standing"]=1.75,["steelsight"]=1},["stats"]={["concealment"]=30,["damage"]=5,["extra_ammo"]=6,["recoil"]=6,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.55,["reload_empty"]=2.12,["reload_not_empty"]=1.47,["unequip"]=0.55}},
["colt_1911"]={["AMMO_MAX"]=60,["AMMO_PICKUP"]={[1]=1.2,[2]=3.0},["CLIP_AMMO_MAX"]=10,["DAMAGE"]=1,["NR_CLIPS_MAX"]=6,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.6,["offset"]=0.1},["standing"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.2},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.12},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=30,["damage"]=11,["extra_ammo"]=6,["recoil"]=2,["spread"]=4,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=2.12,["reload_not_empty"]=1.47,["unequip"]=0.5}},
["deagle"]={["AMMO_MAX"]=30,["AMMO_PICKUP"]={[1]=0.6,[2]=1.5},["CLIP_AMMO_MAX"]=10,["DAMAGE"]=2,["NR_CLIPS_MAX"]=3,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.6,["offset"]=0.1},["standing"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.2},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=-1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.15},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=27,["damage"]=19,["extra_ammo"]=6,["recoil"]=2,["spread"]=4,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.6,["reload_empty"]=2.12,["reload_not_empty"]=1.47,["unequip"]=0.6}},
["g36"]={["AMMO_MAX"]=180,["AMMO_PICKUP"]={[1]=3.6,[2]=9.0},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=6,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.115},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=2.8,["moving_crouching"]=2.8,["moving_standing"]=2.8,["moving_steelsight"]=2,["standing"]=2.8,["steelsight"]=1},["stats"]={["concealment"]=21,["damage"]=8,["extra_ammo"]=6,["recoil"]=11,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.45,["reload_not_empty"]=2.5,["unequip"]=0.75}},
["glock_17"]={["AMMO_MAX"]=136,["AMMO_PICKUP"]={[1]=2.72,[2]=6.8},["CLIP_AMMO_MAX"]=17,["DAMAGE"]=1,["NR_CLIPS_MAX"]=8,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.6,["offset"]=0.1},["standing"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.175},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["single"]={["fire_rate"]=0.12},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=30,["damage"]=4,["extra_ammo"]=6,["recoil"]=4,["spread"]=3,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=1},["timers"]={["equip"]=0.5,["reload_empty"]=2.12,["reload_not_empty"]=1.47,["unequip"]=0.5},["transition_duration"]=0},
["glock_18c"]={["AMMO_MAX"]=140,["AMMO_PICKUP"]={[1]=2.8,[2]=7.0},["CLIP_AMMO_MAX"]=20,["DAMAGE"]=1,["NR_CLIPS_MAX"]=7,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.055},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.5,["offset"]=0.2},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.5,["offset"]=0.3},["steelsight"]={["hidden"]=true,["kick_offset"]=0.3,["moving_offset"]=0.2,["offset"]=0.2}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=30,["damage"]=5,["extra_ammo"]=6,["recoil"]=6,["spread"]=3,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=1},["timers"]={["equip"]=0.55,["reload_empty"]=2.12,["reload_not_empty"]=1.47,["unequip"]=0.55},["transition_duration"]=0},
["huntsman"]={["AMMO_MAX"]=26,["AMMO_PICKUP"]={[1]=0.52,[2]=1.3},["CLIP_AMMO_MAX"]=2,["DAMAGE"]=6,["NR_CLIPS_MAX"]=13,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["hidden"]=true,["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["hidden"]=true,["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_far"]=3000,["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["damage_near"]=1000,["kick"]={["crouching"]={[1]=2.9,[2]=3,[3]=-0.5,[4]=0.5},["standing"]={[1]=2.9,[2]=3,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=2.9,[2]=3,[3]=-0.5,[4]=0.5}},["rays"]=6,["shake"]={["fire_multiplier"]=2,["fire_steelsight_multiplier"]=2},["single"]={["fire_rate"]=0.12},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2.8,["standing"]=3.5,["steelsight"]=2.8},["stats"]={["concealment"]=21,["damage"]=35,["extra_ammo"]=6,["recoil"]=6,["spread"]=8,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.6,["reload_empty"]=2.5,["reload_not_empty"]=2.5,["unequip"]=0.7}},
["m16"]={["AMMO_MAX"]=90,["AMMO_PICKUP"]={[1]=1.8,[2]=4.5},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=3,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.1},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=21,["damage"]=13,["extra_ammo"]=6,["recoil"]=8,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=4},["timers"]={["equip"]=0.75,["reload_empty"]=3,["reload_not_empty"]=2.25,["unequip"]=0.85}},
["mac10"]={["AMMO_MAX"]=80,["AMMO_PICKUP"]={[1]=1.6,[2]=4.0},["CLIP_AMMO_MAX"]=40,["DAMAGE"]=1,["NR_CLIPS_MAX"]=2,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.065},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.3},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.7,["offset"]=0.4},["steelsight"]={["hidden"]=true,["kick_offset"]=0.4,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1},["standing"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1},["steelsight"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=27,["damage"]=10,["extra_ammo"]=6,["recoil"]=4,["spread"]=2,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=2.5,["reload_not_empty"]=1.7,["unequip"]=0.7}},
["mp9"]={["AMMO_MAX"]=120,["AMMO_PICKUP"]={[1]=2.4,[2]=6.0},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=4,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.07},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.3},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.7,["offset"]=0.4},["steelsight"]={["hidden"]=true,["kick_offset"]=0.4,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1},["standing"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1},["steelsight"]={[1]=-1.2,[2]=1.2,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=27,["damage"]=5,["extra_ammo"]=6,["recoil"]=6,["spread"]=2,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=2.6,["reload_not_empty"]=1.7,["unequip"]=0.75}},
["new_m14"]={["AMMO_MAX"]=40,["AMMO_PICKUP"]={[1]=0.8,[2]=2.0},["CLIP_AMMO_MAX"]=10,["DAMAGE"]=2,["NR_CLIPS_MAX"]=4,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["single"]={["fire_rate"]=0.14},["spread"]={["crouching"]=7.0,["moving_crouching"]=8.75,["moving_standing"]=8.75,["moving_steelsight"]=3.0,["standing"]=7.0,["steelsight"]=1},["stats"]={["concealment"]=18,["damage"]=27,["extra_ammo"]=6,["recoil"]=2,["spread"]=8,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.65,["reload_empty"]=3.1,["reload_not_empty"]=1.97,["unequip"]=0.8}},
["new_m4"]={["AMMO_MAX"]=150,["AMMO_PICKUP"]={[1]=3.0,[2]=7.5},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=2.25,["NR_CLIPS_MAX"]=5,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.11},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=10,["extra_ammo"]=6,["recoil"]=10,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.66,["reload_empty"]=3,["reload_not_empty"]=2.25,["unequip"]=0.7},["transition_duration"]=0.02},
["new_mp5"]={["AMMO_MAX"]=150,["AMMO_PICKUP"]={[1]=3.0,[2]=7.5},["CLIP_AMMO_MAX"]=30,["DAMAGE"]=1,["NR_CLIPS_MAX"]=5,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.13},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.6,["moving_offset"]=0.5,["offset"]=0.4},["standing"]={["kick_offset"]=0.7,["moving_offset"]=0.6,["offset"]=0.5},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=0.5},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2,["standing"]=3.5,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=5,["extra_ammo"]=6,["recoil"]=9,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.3,["reload_not_empty"]=2.4,["unequip"]=0.7}},
["new_raging_bull"]={["AMMO_MAX"]=30,["AMMO_PICKUP"]={[1]=0.6,[2]=1.5},["CLIP_AMMO_MAX"]=6,["DAMAGE"]=2,["NR_CLIPS_MAX"]=5,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.3,["moving_offset"]=0.6,["offset"]=0.1},["standing"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.2},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["standing"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5},["steelsight"]={[1]=1.2,[2]=1.8,[3]=-0.5,[4]=0.5}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.21},["spread"]={["crouching"]=2.625,["moving_crouching"]=2.625,["moving_standing"]=2.625,["moving_steelsight"]=2,["standing"]=2.625,["steelsight"]=1},["stats"]={["concealment"]=27,["damage"]=23,["extra_ammo"]=6,["recoil"]=3,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=2.25,["reload_not_empty"]=2.25,["unequip"]=0.5}},
["olympic"]={["AMMO_MAX"]=100,["AMMO_PICKUP"]={[1]=2.0,[2]=5.0},["CLIP_AMMO_MAX"]=25,["DAMAGE"]=1,["NR_CLIPS_MAX"]=4,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.12},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.85,["MIN_RATIO"]=0.75,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.7,["offset"]=0.08},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.8,["offset"]=0.16},["steelsight"]={["hidden"]=true,["kick_offset"]=0.1,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["spread"]={["crouching"]=2.8,["moving_crouching"]=2.8,["moving_standing"]=2.8,["moving_steelsight"]=2,["standing"]=2.8,["steelsight"]=1},["stats"]={["concealment"]=27,["damage"]=7,["extra_ammo"]=6,["recoil"]=5,["spread"]=4,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.49,["reload_not_empty"]=2.535,["unequip"]=0.6}},
["p90"]={["AMMO_MAX"]=100,["AMMO_PICKUP"]={[1]=2.0,[2]=5.0},["CLIP_AMMO_MAX"]=50,["DAMAGE"]=1,["NR_CLIPS_MAX"]=2,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.09},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.4,["moving_offset"]=0.6,["offset"]=0.3},["standing"]={["kick_offset"]=0.6,["moving_offset"]=0.7,["offset"]=0.4},["steelsight"]={["hidden"]=true,["kick_offset"]=0.4,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["kick"]={["crouching"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["standing"]={[1]=0.9,[2]=1,[3]=-1,[4]=1},["steelsight"]={[1]=0.9,[2]=1,[3]=-1,[4]=1}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["spread"]={["crouching"]=4.725,["moving_crouching"]=4.725,["moving_standing"]=4.725,["moving_steelsight"]=2,["standing"]=4.725,["steelsight"]=1},["stats"]={["concealment"]=24,["damage"]=6,["extra_ammo"]=6,["recoil"]=6,["spread"]=6,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.5,["reload_empty"]=3.9,["reload_not_empty"]=2.9,["unequip"]=0.7}},
["r870"]={["AMMO_MAX"]=48,["AMMO_PICKUP"]={[1]=0.96,[2]=2.4},["CLIP_AMMO_MAX"]=6,["DAMAGE"]=6,["NR_CLIPS_MAX"]=8,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.75,["moving_offset"]=0.65,["offset"]=0.65},["standing"]={["kick_offset"]=0.8,["moving_offset"]=0.7,["offset"]=0.7},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_far"]=2000,["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["damage_near"]=700,["kick"]={["crouching"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["standing"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["steelsight"]={[1]=1.5,[2]=1.7,[3]=-0.2,[4]=0.2}},["rays"]=5,["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.575},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2.8,["standing"]=3.5,["steelsight"]=2.8},["stats"]={["concealment"]=21,["damage"]=24,["extra_ammo"]=6,["recoil"]=3,["spread"]=7,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.6,["unequip"]=0.7}},
["saiga"]={["AMMO_MAX"]=70,["AMMO_PICKUP"]={[1]=1.4,[2]=3.5},["CLIP_AMMO_MAX"]=7,["DAMAGE"]=4.5,["NR_CLIPS_MAX"]=10,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.225},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.75,["moving_offset"]=0.65,["offset"]=0.65},["standing"]={["kick_offset"]=0.8,["moving_offset"]=0.7,["offset"]=0.7},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_far"]=2000,["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["damage_near"]=50,["kick"]={["crouching"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["standing"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["steelsight"]={[1]=1.5,[2]=1.7,[3]=-0.2,[4]=0.2}},["rays"]=4,["shake"]={["fire_multiplier"]=2,["fire_steelsight_multiplier"]=1.25},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2.8,["standing"]=3.5,["steelsight"]=2.8},["stats"]={["concealment"]=18,["damage"]=19,["extra_ammo"]=6,["recoil"]=5,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.8,["reload_empty"]=3.4,["reload_not_empty"]=2.3,["unequip"]=0.8}},
["saw"]={["AMMO_MAX"]=200,["AMMO_PICKUP"]={[1]=0,[2]=0},["CLIP_AMMO_MAX"]=100,["DAMAGE"]=0.05,["NR_CLIPS_MAX"]=2,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["auto"]={["fire_rate"]=0.15},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.95,["MIN_RATIO"]=0.82,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.6,["moving_offset"]=0.5,["offset"]=0.4},["standing"]={["kick_offset"]=0.7,["moving_offset"]=0.6,["offset"]=0.5},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["hit_alert_size_increase"]=4,["kick"]={["crouching"]={[1]=1,[2]=-1,[3]=-1,[4]=1},["standing"]={[1]=1,[2]=-1,[3]=-1,[4]=1},["steelsight"]={[1]=0.725,[2]=-0.725,[3]=-0.725,[4]=0.725}},["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=1},["spread"]={["crouching"]=0.71,["moving_crouching"]=1.52,["moving_standing"]=1.28,["moving_steelsight"]=0.48,["standing"]=1,["steelsight"]=0.48},["stats"]={["concealment"]=18,["damage"]=10,["extra_ammo"]=6,["recoil"]=7,["spread"]=3,["spread_moving"]=7,["suppression"]=9,["value"]=1,["zoom"]=1},["timers"]={["equip"]=0.5,["reload_empty"]=3.2,["reload_not_empty"]=3.2,["unequip"]=0.7}},
["serbu"]={["AMMO_MAX"]=30,["AMMO_PICKUP"]={[1]=0.6,[2]=1.5},["CLIP_AMMO_MAX"]=6,["DAMAGE"]=6,["NR_CLIPS_MAX"]=5,["aim_assist"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=40},["autohit"]={["INIT_RATIO"]=0.15,["MAX_RATIO"]=0.7,["MIN_RATIO"]=0.6,["far_angle"]=1.5,["far_dis"]=5000,["near_angle"]=3},["crosshair"]={["crouching"]={["kick_offset"]=0.75,["moving_offset"]=0.65,["offset"]=0.65},["standing"]={["kick_offset"]=0.8,["moving_offset"]=0.7,["offset"]=0.7},["steelsight"]={["hidden"]=true,["kick_offset"]=0,["moving_offset"]=0,["offset"]=0}},["damage_far"]=3000,["damage_melee"]=1.5,["damage_melee_effect_mul"]=1.75,["damage_near"]=100,["kick"]={["crouching"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["standing"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2},["steelsight"]={[1]=1.9,[2]=2,[3]=-0.2,[4]=0.2}},["rays"]=6,["shake"]={["fire_multiplier"]=1,["fire_steelsight_multiplier"]=-1},["single"]={["fire_rate"]=0.375},["spread"]={["crouching"]=3.5,["moving_crouching"]=3.5,["moving_standing"]=3.5,["moving_steelsight"]=2.8,["standing"]=3.5,["steelsight"]=2.8},["stats"]={["concealment"]=24,["damage"]=22,["extra_ammo"]=6,["recoil"]=5,["spread"]=5,["spread_moving"]=7,["suppression"]=7,["value"]=1,["zoom"]=3},["timers"]={["equip"]=0.6,["unequip"]=0.7}},
}


local legacy_parts = {
["wpn_fps_addon_ris"]={["value"]=1},
["wpn_fps_ak_extra_ris"]={},
["wpn_fps_amcar_uupg_body_upperreciever"]={},
["wpn_fps_amcar_uupg_fg_amcar"]={},
["wpn_fps_ass_74_b_standard"]={["value"]=1},
["wpn_fps_ass_74_body_upperreceiver"]={["value"]=1},
["wpn_fps_ass_74_m_standard"]={["value"]=1},
["wpn_fps_ass_ak5_b_std"]={["value"]=1},
["wpn_fps_ass_ak5_body_ak5"]={["value"]=1},
["wpn_fps_ass_ak5_body_rail"]={["value"]=1},
["wpn_fps_ass_ak5_fg_ak5a"]={["value"]=1},
["wpn_fps_ass_ak5_fg_ak5c"]={["concealment"]=-2,["recoil"]=1,["spread_moving"]=-2,["value"]=7},
["wpn_fps_ass_ak5_fg_fnc"]={["concealment"]=1,["recoil"]=-1,["spread_moving"]=2,["value"]=10},
["wpn_fps_ass_ak5_s_ak5a"]={["value"]=1},
["wpn_fps_ass_ak5_s_ak5b"]={["concealment"]=-1,["recoil"]=0,["spread"]=1,["spread_moving"]=-3,["value"]=5},
["wpn_fps_ass_ak5_s_ak5c"]={["concealment"]=2,["recoil"]=2,["spread_moving"]=2,["value"]=7},
["wpn_fps_ass_ak_body_lowerreceiver"]={["value"]=1},
["wpn_fps_ass_akm_b_standard"]={["value"]=1},
["wpn_fps_ass_akm_body_upperreceiver"]={["value"]=1},
["wpn_fps_ass_akm_body_upperreceiver_vanilla"]={},
["wpn_fps_ass_g36_b_long"]={["value"]=1},
["wpn_fps_ass_g36_b_short"]={["value"]=1},
["wpn_fps_ass_g36_body_sl8"]={["value"]=1},
["wpn_fps_ass_g36_body_standard"]={["value"]=1},
["wpn_fps_ass_g36_fg_c"]={["concealment"]=2,["recoil"]=-1,["spread_moving"]=2,["value"]=4},
["wpn_fps_ass_g36_fg_k"]={["value"]=1},
["wpn_fps_ass_g36_fg_ksk"]={["concealment"]=-2,["recoil"]=2,["spread_moving"]=-2,["value"]=5},
["wpn_fps_ass_g36_g_standard"]={["value"]=1},
["wpn_fps_ass_g36_m_standard"]={["value"]=1},
["wpn_fps_ass_g36_s_kv"]={["concealment"]=2,["spread_moving"]=2,["value"]=4},
["wpn_fps_ass_g36_s_sl8"]={["concealment"]=-3,["recoil"]=2,["spread"]=1,["spread_moving"]=-3,["value"]=9},
["wpn_fps_ass_g36_s_standard"]={["value"]=1},
["wpn_fps_ass_m14_b_standard"]={["value"]=1},
["wpn_fps_ass_m14_body_dmr"]={["value"]=1},
["wpn_fps_ass_m14_body_ebr"]={["concealment"]=2,["recoil"]=2,["spread_moving"]=3,["value"]=6},
["wpn_fps_ass_m14_body_jae"]={["concealment"]=-2,["recoil"]=3,["spread"]=1,["spread_moving"]=-2,["value"]=10},
["wpn_fps_ass_m14_body_lower"]={["value"]=1},
["wpn_fps_ass_m14_body_upper"]={["value"]=1},
["wpn_fps_ass_m14_m_standard"]={["value"]=1},
["wpn_fps_ass_m16_o_handle_sight"]={["value"]=1},
["wpn_fps_ass_m16_os_frontsight"]={["value"]=1},
["wpn_fps_aug_b_long"]={["concealment"]=-3,["damage"]=1,["recoil"]=1,["spread"]=1,["spread_moving"]=-2,["value"]=7},
["wpn_fps_aug_b_medium"]={["value"]=1},
["wpn_fps_aug_b_short"]={["concealment"]=2,["recoil"]=2,["spread"]=-1,["spread_moving"]=3,["value"]=5},
["wpn_fps_aug_body_aug"]={["value"]=1},
["wpn_fps_aug_fg_a3"]={["concealment"]=-2,["recoil"]=2,["spread_moving"]=-2,["value"]=7},
["wpn_fps_aug_m_pmag"]={["value"]=1},
["wpn_fps_aug_ris_special"]={["value"]=1},
["wpn_fps_m16_fg_railed"]={["concealment"]=-2,["recoil"]=2,["spread_moving"]=-2,["value"]=7},
["wpn_fps_m16_fg_standard"]={["value"]=1},
["wpn_fps_m16_fg_vietnam"]={["concealment"]=2,["recoil"]=1,["spread_moving"]=1,["value"]=10},
["wpn_fps_m16_s_solid"]={["value"]=1},
["wpn_fps_m16_s_solid_vanilla"]={},
["wpn_fps_m4_lower_reciever"]={["value"]=1},
["wpn_fps_m4_upper_reciever_edge"]={["recoil"]=1,["value"]=3},
["wpn_fps_m4_upper_reciever_round"]={["value"]=1},
["wpn_fps_m4_upper_reciever_round_vanilla"]={},
["wpn_fps_m4_uupg_b_long"]={["concealment"]=-2,["damage"]=1,["spread"]=1,["spread_moving"]=-2,["value"]=4},
["wpn_fps_m4_uupg_b_medium"]={["concealment"]=-1,["spread"]=1,["value"]=1},
["wpn_fps_m4_uupg_b_medium_vanilla"]={},
["wpn_fps_m4_uupg_b_sd"]={["concealment"]=1,["damage"]=-2,["recoil"]=1,["spread"]=-1,["spread_moving"]=1,["suppression"]=9,["value"]=6},
["wpn_fps_m4_uupg_b_short"]={["concealment"]=2,["spread"]=-1,["spread_moving"]=2,["value"]=5},
["wpn_fps_m4_uupg_b_short_vanilla"]={},
["wpn_fps_m4_uupg_draghandle"]={["value"]=1},
["wpn_fps_m4_uupg_draghandle_vanilla"]={},
["wpn_fps_m4_uupg_fg_lr300"]={["concealment"]=1,["recoil"]=1,["spread_moving"]=1,["value"]=5},
["wpn_fps_m4_uupg_fg_rail"]={["concealment"]=-1,["value"]=1},
["wpn_fps_m4_uupg_fg_rail_ext"]={["value"]=1},
["wpn_fps_m4_uupg_m_std"]={["extra_ammo"]=4,["value"]=1},
["wpn_fps_m4_uupg_m_std_vanilla"]={},
["wpn_fps_m4_uupg_o_flipup"]={["value"]=1},
["wpn_fps_m4_uupg_s_fold"]={["concealment"]=2,["recoil"]=-1,["spread_moving"]=2,["value"]=5},
["wpn_fps_pis_1911_b_long"]={["concealment"]=-2,["damage"]=1,["recoil"]=2,["spread"]=2,["spread_moving"]=-2,["value"]=2},
["wpn_fps_pis_1911_b_standard"]={["value"]=1},
["wpn_fps_pis_1911_b_vented"]={["damage"]=1,["recoil"]=2,["spread"]=-1,["spread_moving"]=2,["suppression"]=-2,["value"]=1},
["wpn_fps_pis_1911_body_standard"]={["value"]=1},
["wpn_fps_pis_1911_co_1"]={["concealment"]=-1,["damage"]=1,["recoil"]=1,["spread_moving"]=-1,["suppression"]=-5,["value"]=5},
["wpn_fps_pis_1911_co_2"]={["concealment"]=-1,["damage"]=2,["recoil"]=2,["spread_moving"]=1,["suppression"]=-1,["value"]=2},
["wpn_fps_pis_1911_g_bling"]={["recoil"]=-1,["spread"]=1,["value"]=10},
["wpn_fps_pis_1911_g_ergo"]={["spread_moving"]=1,["value"]=2},
["wpn_fps_pis_1911_g_standard"]={["value"]=1},
["wpn_fps_pis_1911_m_extended"]={["concealment"]=-1,["extra_ammo"]=3,["spread_moving"]=-2,["value"]=3},
["wpn_fps_pis_1911_m_standard"]={["value"]=1},
["wpn_fps_pis_1911_o_long"]={["value"]=1},
["wpn_fps_pis_1911_o_standard"]={["value"]=1},
["wpn_fps_pis_beretta_b_std"]={["value"]=1},
["wpn_fps_pis_beretta_body_beretta"]={["value"]=1},
["wpn_fps_pis_beretta_body_rail"]={["value"]=1},
["wpn_fps_pis_beretta_co_co1"]={["concealment"]=-2,["damage"]=1,["recoil"]=1,["spread"]=1,["spread_moving"]=1,["value"]=4},
["wpn_fps_pis_beretta_co_co2"]={["concealment"]=-2,["damage"]=2,["spread_moving"]=2,["suppression"]=-5,["value"]=3},
["wpn_fps_pis_beretta_g_ergo"]={["recoil"]=1,["spread_moving"]=1,["value"]=2},
["wpn_fps_pis_beretta_g_std"]={["value"]=1},
["wpn_fps_pis_beretta_m_extended"]={["concealment"]=-2,["extra_ammo"]=6,["spread_moving"]=-2,["value"]=2},
["wpn_fps_pis_beretta_m_std"]={["value"]=1},
["wpn_fps_pis_beretta_o_std"]={["value"]=1},
["wpn_fps_pis_beretta_sl_brigadier"]={["recoil"]=2,["spread_moving"]=-2,["value"]=1},
["wpn_fps_pis_beretta_sl_std"]={["value"]=1},
["wpn_fps_pis_deagle_b_long"]={["concealment"]=-3,["recoil"]=1,["spread"]=2,["spread_moving"]=-2,["value"]=7},
["wpn_fps_pis_deagle_b_standard"]={["value"]=1},
["wpn_fps_pis_deagle_body_standard"]={["value"]=1},
["wpn_fps_pis_deagle_co_long"]={["concealment"]=-2,["damage"]=2,["recoil"]=2,["spread_moving"]=-2,["value"]=8},
["wpn_fps_pis_deagle_co_short"]={["concealment"]=-1,["damage"]=1,["recoil"]=1,["spread_moving"]=-1,["suppression"]=-5,["value"]=6},
["wpn_fps_pis_deagle_fg_rail"]={["value"]=1},
["wpn_fps_pis_deagle_g_bling"]={["recoil"]=2,["spread_moving"]=-2,["value"]=10},
["wpn_fps_pis_deagle_g_ergo"]={["recoil"]=-1,["spread_moving"]=2,["value"]=6},
["wpn_fps_pis_deagle_g_standard"]={["value"]=1},
["wpn_fps_pis_deagle_m_extended"]={["concealment"]=-2,["extra_ammo"]=3,["spread_moving"]=-2,["value"]=7},
["wpn_fps_pis_deagle_m_standard"]={["value"]=1},
["wpn_fps_pis_deagle_o_standard_front"]={["value"]=1},
["wpn_fps_pis_deagle_o_standard_front_long"]={["value"]=1},
["wpn_fps_pis_deagle_o_standard_rear"]={["value"]=1},
["wpn_fps_pis_g17_b_standard"]={["value"]=1},
["wpn_fps_pis_g17_body_standard"]={["value"]=1},
["wpn_fps_pis_g17_m_standard"]={["value"]=1},
["wpn_fps_pis_g18c_b_standard"]={["value"]=1},
["wpn_fps_pis_g18c_body_frame"]={["value"]=1},
["wpn_fps_pis_g18c_co_1"]={["concealment"]=-1,["damage"]=1,["suppression"]=-5,["value"]=4},
["wpn_fps_pis_g18c_co_comp_2"]={["concealment"]=-1,["damage"]=1,["recoil"]=3,["suppression"]=-1,["value"]=5},
["wpn_fps_pis_g18c_g_ergo"]={["spread_moving"]=1,["value"]=4},
["wpn_fps_pis_g18c_m_mag_17rnd"]={["value"]=1},
["wpn_fps_pis_g18c_m_mag_33rnd"]={["extra_ammo"]=6,["spread_moving"]=-3,["value"]=6},
["wpn_fps_pis_g18c_s_stock"]={["concealment"]=-2,["recoil"]=2,["value"]=8},
["wpn_fps_pis_rage_b_comp1"]={["concealment"]=-3,["damage"]=1,["recoil"]=2,["spread"]=2,["spread_moving"]=-3,["value"]=3},
["wpn_fps_pis_rage_b_comp2"]={["concealment"]=-3,["damage"]=1,["recoil"]=1,["spread"]=-1,["spread_moving"]=1,["suppression"]=-4,["value"]=4},
["wpn_fps_pis_rage_b_long"]={["concealment"]=-3,["recoil"]=3,["spread"]=3,["spread_moving"]=-3,["value"]=5},
["wpn_fps_pis_rage_b_short"]={["concealment"]=3,["recoil"]=-3,["spread"]=-2,["spread_moving"]=3,["value"]=3},
["wpn_fps_pis_rage_b_standard"]={["value"]=1},
["wpn_fps_pis_rage_body_smooth"]={["concealment"]=1,["recoil"]=1,["value"]=6},
["wpn_fps_pis_rage_body_standard"]={["value"]=1},
["wpn_fps_pis_rage_g_ergo"]={["recoil"]=1,["spread_moving"]=1,["value"]=2},
["wpn_fps_pis_rage_g_standard"]={["value"]=1},
["wpn_fps_saw_b_normal"]={["value"]=1},
["wpn_fps_saw_body_standard"]={["value"]=1},
["wpn_fps_saw_m_blade"]={["value"]=1},
["wpn_fps_shot_huntsman_b_long"]={["value"]=1},
["wpn_fps_shot_huntsman_b_short"]={["concealment"]=3,["recoil"]=-4,["spread"]=-4,["spread_moving"]=3,["value"]=10},
["wpn_fps_shot_huntsman_body_standard"]={["value"]=1},
["wpn_fps_shot_huntsman_s_long"]={["value"]=1},
["wpn_fps_shot_huntsman_s_short"]={["concealment"]=3,["recoil"]=-4,["spread"]=-4,["spread_moving"]=3,["value"]=10},
["wpn_fps_shot_r870_b_long"]={["value"]=1},
["wpn_fps_shot_r870_b_short"]={["value"]=1},
["wpn_fps_shot_r870_body_rack"]={["concealment"]=-1,["extra_ammo"]=1,["spread_moving"]=-1,["value"]=3},
["wpn_fps_shot_r870_body_standard"]={["value"]=1},
["wpn_fps_shot_r870_fg_big"]={["value"]=1},
["wpn_fps_shot_r870_fg_railed"]={["spread_moving"]=2,["value"]=1},
["wpn_fps_shot_r870_fg_railed_vanilla"]={},
["wpn_fps_shot_r870_fg_small"]={["value"]=1},
["wpn_fps_shot_r870_fg_wood"]={["spread_moving"]=0,["value"]=2},
["wpn_fps_shot_r870_gadget_rail"]={},
["wpn_fps_shot_r870_m_extended"]={["concealment"]=-1,["extra_ammo"]=1,["spread_moving"]=-1,["value"]=6},
["wpn_fps_shot_r870_ris_special"]={},
["wpn_fps_shot_r870_s_folding"]={["concealment"]=1,["recoil"]=-1,["spread_moving"]=1,["value"]=9},
["wpn_fps_shot_r870_s_m4"]={["value"]=3},
["wpn_fps_shot_r870_s_nostock"]={["concealment"]=3,["recoil"]=-2,["spread_moving"]=1,["value"]=2},
["wpn_fps_shot_r870_s_nostock_big"]={["concealment"]=1,["recoil"]=-1,["spread_moving"]=1,["value"]=4},
["wpn_fps_shot_r870_s_nostock_single"]={["concealment"]=2,["recoil"]=-1,["spread_moving"]=2,["value"]=3},
["wpn_fps_shot_r870_s_nostock_vanilla"]={},
["wpn_fps_shot_r870_s_solid"]={["concealment"]=-1,["recoil"]=1,["spread_moving"]=-2,["value"]=2},
["wpn_fps_shot_r870_s_solid_big"]={["concealment"]=-1,["recoil"]=2,["spread_moving"]=-2,["value"]=4},
["wpn_fps_shot_r870_s_solid_single"]={["concealment"]=-1,["recoil"]=1,["spread_moving"]=-1,["value"]=3},
["wpn_fps_shot_r870_s_solid_vanilla"]={},
["wpn_fps_shot_saiga_b_standard"]={["value"]=1},
["wpn_fps_shot_saiga_m_5rnd"]={["value"]=1},
["wpn_fps_shot_shorty_m_extended_short"]={["extra_ammo"]=1,["value"]=1},
["wpn_fps_shot_shorty_s_nostock_short"]={["concealment"]=3,["recoil"]=-4,["spread_moving"]=2,["value"]=4},
["wpn_fps_shot_shorty_s_solid_short"]={["concealment"]=-3,["recoil"]=4,["spread_moving"]=-2,["value"]=3},
["wpn_fps_smg_akmsu_b_standard"]={["value"]=1},
["wpn_fps_smg_akmsu_body_lowerreceiver"]={["value"]=1},
["wpn_fps_smg_akmsu_fg_rail"]={["concealment"]=-2,["recoil"]=1,["spread_moving"]=-2,["value"]=5},
["wpn_fps_smg_akmsu_fg_standard"]={["value"]=1},
["wpn_fps_smg_mac10_b_dummy"]={["value"]=1},
["wpn_fps_smg_mac10_body_mac10"]={["value"]=1},
["wpn_fps_smg_mac10_body_ris"]={["concealment"]=-2,["recoil"]=2,["spread_moving"]=-2,["value"]=5},
["wpn_fps_smg_mac10_body_ris_special"]={["value"]=1},
["wpn_fps_smg_mac10_m_extended"]={["concealment"]=-2,["extra_ammo"]=4,["spread_moving"]=-2,["value"]=2},
["wpn_fps_smg_mac10_m_short"]={["value"]=1},
["wpn_fps_smg_mac10_ris_dummy"]={["value"]=1},
["wpn_fps_smg_mac10_s_fold"]={["value"]=1},
["wpn_fps_smg_mac10_s_skel"]={["concealment"]=-2,["recoil"]=3,["spread_moving"]=-3,["value"]=1},
["wpn_fps_smg_mp5_b_m5k"]={["value"]=1},
["wpn_fps_smg_mp5_b_mp5a4"]={["value"]=1},
["wpn_fps_smg_mp5_b_mp5a5"]={["value"]=1},
["wpn_fps_smg_mp5_b_mp5sd"]={["value"]=1},
["wpn_fps_smg_mp5_body_mp5"]={["value"]=1},
["wpn_fps_smg_mp5_body_rail"]={["value"]=1},
["wpn_fps_smg_mp5_fg_m5k"]={["concealment"]=3,["recoil"]=-3,["spread_moving"]=3,["value"]=4},
["wpn_fps_smg_mp5_fg_mp5a4"]={["value"]=1},
["wpn_fps_smg_mp5_fg_mp5a5"]={["concealment"]=-3,["recoil"]=1,["spread_moving"]=-2,["value"]=5},
["wpn_fps_smg_mp5_fg_mp5sd"]={["concealment"]=1,["damage"]=-4,["recoil"]=3,["spread_moving"]=1,["suppression"]=9,["value"]=10},
["wpn_fps_smg_mp5_m_drum"]={["value"]=5},
["wpn_fps_smg_mp5_m_std"]={["value"]=1},
["wpn_fps_smg_mp5_s_adjust"]={["concealment"]=3,["spread_moving"]=1,["value"]=3},
["wpn_fps_smg_mp5_s_ring"]={["concealment"]=5,["recoil"]=-3,["spread_moving"]=3,["value"]=3},
["wpn_fps_smg_mp5_s_solid"]={["value"]=1},
["wpn_fps_smg_mp9_b_dummy"]={["value"]=1},
["wpn_fps_smg_mp9_body_mp9"]={["value"]=1},
["wpn_fps_smg_mp9_m_extended"]={["concealment"]=-2,["extra_ammo"]=6,["spread_moving"]=-2,["value"]=4},
["wpn_fps_smg_mp9_m_short"]={["value"]=1},
["wpn_fps_smg_mp9_s_fold"]={["value"]=1},
["wpn_fps_smg_mp9_s_skel"]={["concealment"]=-3,["recoil"]=3,["spread_moving"]=-2,["value"]=5},
["wpn_fps_smg_olympic_fg_olympic"]={["value"]=1},
["wpn_fps_smg_olympic_fg_railed"]={["concealment"]=-1,["recoil"]=1,["spread_moving"]=-1,["value"]=4},
["wpn_fps_smg_olympic_s_adjust"]={["value"]=1},
["wpn_fps_smg_olympic_s_short"]={["concealment"]=2,["recoil"]=-2,["spread_moving"]=3,["value"]=5},
["wpn_fps_smg_p90_b_long"]={["concealment"]=-2,["recoil"]=3,["spread"]=1,["spread_moving"]=-3,["value"]=8},
["wpn_fps_smg_p90_b_short"]={["value"]=1},
["wpn_fps_smg_p90_body_p90"]={["value"]=1},
["wpn_fps_smg_p90_m_std"]={["value"]=1},
["wpn_fps_upg_fl_ass_smg_sho_peqbox"]={["concealment"]=-1,["spread_moving"]=-1,["value"]=5},
["wpn_fps_upg_fl_ass_smg_sho_surefire"]={["concealment"]=-1,["spread_moving"]=-1,["value"]=3},
["wpn_fps_upg_fl_pis_laser"]={["concealment"]=-1,["spread_moving"]=-1,["value"]=5},
["wpn_fps_upg_fl_pis_tlr1"]={["concealment"]=-1,["spread_moving"]=-1,["value"]=2},
["wpn_fps_upg_m4_g_ergo"]={["recoil"]=1,["spread_moving"]=2,["value"]=2},
["wpn_fps_upg_m4_g_sniper"]={["recoil"]=-2,["spread"]=1,["spread_moving"]=-2,["value"]=2},
["wpn_fps_upg_m4_g_standard"]={["value"]=1},
["wpn_fps_upg_m4_g_standard_vanilla"]={},
["wpn_fps_upg_m4_m_drum"]={["extra_ammo"]=20,["value"]=9},
["wpn_fps_upg_m4_m_pmag"]={["concealment"]=0,["extra_ammo"]=2,["spread_moving"]=1,["value"]=3},
["wpn_fps_upg_m4_m_straight"]={["concealment"]=2,["extra_ammo"]=-4,["spread_moving"]=2,["value"]=2},
["wpn_fps_upg_m4_m_straight_vanilla"]={},
["wpn_fps_upg_m4_s_adapter"]={["value"]=1},
["wpn_fps_upg_m4_s_pts"]={["concealment"]=-1,["recoil"]=2,["spread"]=0,["spread_moving"]=-1,["value"]=3},
["wpn_fps_upg_m4_s_standard"]={["recoil"]=1,["spread_moving"]=-1,["value"]=1},
["wpn_fps_upg_m4_s_standard_vanilla"]={},
["wpn_fps_upg_ns_ass_smg_firepig"]={["concealment"]=-1,["damage"]=1,["recoil"]=1,["suppression"]=-5,["value"]=5},
["wpn_fps_upg_ns_ass_smg_large"]={["concealment"]=-3,["damage"]=-4,["recoil"]=3,["spread_moving"]=-3,["suppression"]=9,["value"]=5},
["wpn_fps_upg_ns_ass_smg_medium"]={["concealment"]=-2,["damage"]=-4,["recoil"]=1,["spread_moving"]=-2,["suppression"]=9,["value"]=2},
["wpn_fps_upg_ns_ass_smg_small"]={["concealment"]=-1,["damage"]=-4,["recoil"]=0,["spread_moving"]=-1,["suppression"]=9,["value"]=3},
["wpn_fps_upg_ns_ass_smg_stubby"]={["concealment"]=-1,["damage"]=2,["recoil"]=1,["suppression"]=-1,["value"]=3},
["wpn_fps_upg_ns_ass_smg_tank"]={["concealment"]=-1,["damage"]=1,["recoil"]=1,["suppression"]=-2,["value"]=4},
["wpn_fps_upg_ns_pis_large"]={["concealment"]=-1,["damage"]=-4,["recoil"]=2,["spread_moving"]=-2,["suppression"]=9,["value"]=5},
["wpn_fps_upg_ns_pis_medium"]={["concealment"]=-2,["damage"]=-4,["recoil"]=1,["spread_moving"]=-2,["suppression"]=9,["value"]=1},
["wpn_fps_upg_ns_pis_small"]={["concealment"]=-1,["damage"]=-4,["recoil"]=0,["spread_moving"]=-1,["suppression"]=9,["value"]=3},
["wpn_fps_upg_ns_shot_shark"]={["concealment"]=-2,["damage"]=2,["recoil"]=2,["spread"]=-2,["suppression"]=-2,["value"]=5},
["wpn_fps_upg_ns_shot_thick"]={["concealment"]=-1,["damage"]=-4,["recoil"]=1,["spread_moving"]=-2,["suppression"]=9,["value"]=7},
["wpn_fps_upg_o_aimpoint"]={["concealment"]=-1,["recoil"]=2,["spread_moving"]=-3,["value"]=8,["zoom"]=4},
["wpn_fps_upg_o_aimpoint_2"]={["concealment"]=-1,["recoil"]=2,["spread_moving"]=-3,["value"]=1,["zoom"]=4},
["wpn_fps_upg_o_docter"]={["spread_moving"]=-1,["value"]=5,["zoom"]=2},
["wpn_fps_upg_o_eotech"]={["concealment"]=-1,["recoil"]=1,["spread_moving"]=-2,["value"]=3,["zoom"]=3},
["wpn_fps_upg_o_specter"]={["concealment"]=-1,["recoil"]=2,["spread_moving"]=-3,["value"]=8,["zoom"]=4},
["wpn_fps_upg_o_t1micro"]={["recoil"]=1,["spread_moving"]=-1,["value"]=3,["zoom"]=3},
["wpn_fps_upg_vg_ass_smg_afg"]={["concealment"]=-1,["spread"]=1,["spread_moving"]=2,["value"]=2},
["wpn_fps_upg_vg_ass_smg_stubby"]={["concealment"]=-1,["spread"]=1,["spread_moving"]=2,["value"]=2},
["wpn_fps_upg_vg_ass_smg_verticalgrip"]={["concealment"]=-1,["spread"]=1,["spread_moving"]=2,["value"]=2},
["wpn_fps_upg_vg_ass_smg_verticalgrip_vanilla"]={},
["wpn_upg_ak_fg_combo1"]={["value"]=1},
["wpn_upg_ak_fg_combo2"]={["recoil"]=1,["spread_moving"]=-1,["value"]=3},
["wpn_upg_ak_fg_combo3"]={["concealment"]=-1,["recoil"]=2,["spread_moving"]=-2,["value"]=5},
["wpn_upg_ak_fg_combo4"]={["value"]=1},
["wpn_upg_ak_fg_standard"]={["value"]=1},
["wpn_upg_ak_g_standard"]={["value"]=1},
["wpn_upg_ak_m_akm"]={["value"]=1},
["wpn_upg_ak_m_drum"]={["concealment"]=-4,["value"]=5},
["wpn_upg_ak_s_adapter"]={["value"]=1},
["wpn_upg_ak_s_folding"]={["concealment"]=2,["recoil"]=-1,["spread_moving"]=2,["value"]=3},
["wpn_upg_ak_s_folding_vanilla"]={},
["wpn_upg_ak_s_psl"]={["concealment"]=-3,["recoil"]=-1,["spread"]=2,["spread_moving"]=-2,["value"]=5},
["wpn_upg_ak_s_skfoldable"]={["concealment"]=2,["recoil"]=0,["spread_moving"]=2,["value"]=3},
["wpn_upg_ak_s_skfoldable_vanilla"]={},
["wpn_upg_o_marksmansight_front"]={},
["wpn_upg_o_marksmansight_front_vanilla"]={},
["wpn_upg_o_marksmansight_rear"]={["recoil"]=1,["spread"]=1,["value"]=3,["zoom"]=1},
["wpn_upg_o_marksmansight_rear_vanilla"]={},
["wpn_upg_saiga_fg_lowerrail"]={["concealment"]=-2,["recoil"]=2,["spread_moving"]=-2,["value"]=5},
["wpn_upg_saiga_fg_standard"]={["value"]=1},
["wpn_upg_saiga_m_20rnd"]={["extra_ammo"]=6,["value"]=1},
}

local legacy_factory_ids = {
    "wpn_fps_ass_74",
    "wpn_fps_ass_ak5",
    "wpn_fps_ass_akm",
    "wpn_fps_ass_amcar",
    "wpn_fps_ass_aug",
    "wpn_fps_ass_g36",
    "wpn_fps_ass_m14",
    "wpn_fps_ass_m16",
    "wpn_fps_ass_m4",
    "wpn_fps_pis_1911",
    "wpn_fps_pis_beretta",
    "wpn_fps_pis_deagle",
    "wpn_fps_pis_g17",
    "wpn_fps_pis_g18c",
    "wpn_fps_pis_rage",
    "wpn_fps_saw",
    "wpn_fps_shot_huntsman",
    "wpn_fps_shot_r870",
    "wpn_fps_shot_saiga",
    "wpn_fps_shot_serbu",
    "wpn_fps_smg_akmsu",
    "wpn_fps_smg_mac10",
    "wpn_fps_smg_mp5",
    "wpn_fps_smg_mp9",
    "wpn_fps_smg_olympic",
    "wpn_fps_smg_p90",
}

local legacy_categories = {
    new_m4 = "assault_rifle",
    glock_17 = "pistol",
    mp9 = "smg",
    r870 = "shotgun",
    glock_18c = "pistol",
    amcar = "assault_rifle",
    m16 = "assault_rifle",
    olympic = "smg",
    ak74 = "assault_rifle",
    akm = "assault_rifle",
    akmsu = "smg",
    saiga = "shotgun",
    ak5 = "assault_rifle",
    aug = "assault_rifle",
    g36 = "assault_rifle",
    p90 = "smg",
    new_m14 = "assault_rifle",
    deagle = "pistol",
    new_mp5 = "smg",
    colt_1911 = "pistol",
    mac10 = "smg",
    serbu = "shotgun",
    huntsman = "shotgun",
    b92fs = "pistol",
    new_raging_bull = "pistol",
    saw = "saw",
}

local function copy_table(source)
    if type(source) ~= "table" then
        return source
    end
    local result = {}
    for key, value in pairs(source) do
        result[key] = copy_table(value)
    end
    return result
end

local function merge_fields(destination, source)
    local result = type(destination) == "table" and destination or {}
    for key, value in pairs(source) do
        if type(value) == "table" then
            result[key] = merge_fields(result[key], value)
        else
            result[key] = value
        end
    end
    return result
end

local function index_for(lookup, expected)
    for index, value in ipairs(lookup or {}) do
        if value == expected then return index end
    end
end

local function legacy_part_stats(row)
    local result = copy_table(row)
    -- U2 alert radius and suppression shared one index; 250.1 uses two.
    if result.suppression ~= nil then
        result.alert_size = result.suppression
    end
    return next(result) and result or nil
end

local function apply_legacy_weapon_balance(self)
    if not self.stats or not self.factory or not self.factory.parts then
        return
    end

    -- Use the same U2 visibility curve for assembled weapon stats and
    -- the classic Black Market. Keep late-game-only indices as a fallback.
    for stat, values in pairs(legacy_lookups) do
        local vanilla = self.stats[stat]
        local lookup = copy_table(values)
        if vanilla then setmetatable(lookup, {__index = vanilla}) end
        self.stats[stat] = lookup
    end

    local reload_neutral = index_for(self.stats.reload, 1)
    local total_ammo_neutral = index_for(self.stats.total_ammo_mod, 0)

    for id, data in pairs(legacy_weapons) do
        local weapon = self[id]
        if weapon and weapon.stats then
            -- Vanilla reuses some nested tables between weapons. Isolate
            -- every branch we edit before applying historical deltas.
            weapon.stats = copy_table(weapon.stats)
            for _, key in ipairs({"stats_modifiers", "auto", "single", "fire_mode_data"}) do
                weapon[key] = copy_table(weapon[key])
            end
            for key, value in pairs(data) do
                if key == "stats" then
                    -- Do not replace the full modern table: modern consumers
                    -- require the alert, total-ammo and reload indices.
                    for stat, index in pairs(value) do
                        weapon.stats[stat] = index
                    end
                    weapon.stats.alert_size = value.suppression
                elseif type(value) == "table" then
                    weapon[key] = merge_fields(copy_table(weapon[key]), value)
                else
                    weapon[key] = value
                end
            end
            if reload_neutral then weapon.stats.reload = reload_neutral end
            if total_ammo_neutral then weapon.stats.total_ammo_mod = total_ammo_neutral end
            -- Modern per-weapon damage/spread/etc multipliers were not used
            -- by these U2 data rows.
            if weapon.stats_modifiers then
                for stat in pairs(data.stats) do weapon.stats_modifiers[stat] = nil end
                weapon.stats_modifiers.alert_size = nil
                weapon.stats_modifiers.reload = nil
                weapon.stats_modifiers.total_ammo_mod = nil
            end

            local fire_mode = data.auto and "auto" or "single"
            local mode_data = data[fire_mode]
            if mode_data and mode_data.fire_rate then
                weapon.FIRE_MODE = fire_mode
                weapon.CAN_TOGGLE_FIREMODE = false
                weapon.fire_mode_data = weapon.fire_mode_data or {}
                weapon.fire_mode_data.fire_rate = mode_data.fire_rate
                if weapon.auto then weapon.auto.fire_rate = mode_data.fire_rate end
                if weapon.single then weapon.single.fire_rate = mode_data.fire_rate end
            end

            -- The original shotguns alone used distance fall-off. Translate
            -- the original near threshold and fall-off length to 250.1's
            -- piecewise linear range format.
            if data.damage_near and data.damage_far then
                weapon.damage_falloff = {
                    optimal_distance = 0, optimal_range = data.damage_near,
                    near_falloff = 0, far_falloff = data.damage_far,
                    near_multiplier = 1, far_multiplier = 0
                }
                weapon._u2_shotgun_range = data.damage_far
            else
                weapon.damage_falloff = {
                    optimal_distance = 0, optimal_range = 0,
                    near_falloff = 0, far_falloff = 0,
                    near_multiplier = 1, far_multiplier = 1
                }
            end
            weapon.category = legacy_categories[id] -- classic inventory preview
            weapon._u2_legacy_category = weapon.category
            if id == "huntsman" or id == "new_raging_bull" or id == "saw" then
                weapon.upgrade_blocks = {weapon = {"clip_ammo_increase"}}
            else
                weapon.upgrade_blocks = nil
            end
            weapon._u2_legacy_weapon_balance = true
        end
    end

    -- Restore only numerical attachment data for the original existing parts.
    -- No new asset/unit is invented for missing U2 parts; the removed old
    -- Saiga 20-round part, for example, has no definition in 250.1.
    local factory = self.factory
    for id, stats in pairs(legacy_parts) do
        local part = factory.parts[id]
        if part then
            part.stats = legacy_part_stats(stats)
            part.custom_stats = nil
            if part.override then
                for _, override in pairs(part.override) do
                    if type(override) == "table" then
                        override.stats = nil
                        override.custom_stats = nil
                    end
                end
            end
        end
    end

    for _, id in ipairs(legacy_factory_ids) do
        local weapon_factory = factory[id]
        if weapon_factory then
            -- Keep modern unit and visual overrides, but do not let a
            -- weapon-specific modern stat override reintroduce new balance.
            if weapon_factory.override then
                for part_id, override in pairs(weapon_factory.override) do
                    if legacy_parts[part_id] and type(override) == "table" then
                        override.stats = nil
                        override.custom_stats = nil
                    end
                end
            end
            -- Retain additional engine-only stock parts (e.g. bolt geometry)
            -- without introducing a stat bonus absent from the U2 stock build.
            for _, part_id in ipairs(weapon_factory.default_blueprint or {}) do
                if not legacy_parts[part_id] then
                    weapon_factory.override = weapon_factory.override or {}
                    weapon_factory.override[part_id] = weapon_factory.override[part_id] or {}
                    weapon_factory.override[part_id].stats = {}
                    weapon_factory.override[part_id].custom_stats = {}
                end
            end
        end
    end
end

Hooks:PostHook(WeaponTweakData, "init", "OriginalPack_Update2WeaponBalance", apply_legacy_weapon_balance)

-- Apply the independent legacy NPC weapon data after player weapon balance.
dofile(ModPath .. "hooks/combat/weapontweakdata.lua")

dofile(ModPath .. "hooks/team_ai/weapontweakdata.lua")

dofile(ModPath .. "hooks/map_cleanup/turret_balance.lua")
