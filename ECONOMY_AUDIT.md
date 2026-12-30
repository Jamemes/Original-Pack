# Later-heist economy audit (0.1.31-dev)

Reference: original Update 2 Lua snapshot `2090684dc27796d60f023a2ddd7d9ef0c1bb120b` and modern 250.1 Lua snapshot `f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`. The original seven-step payout curves, normal/hard/very hard/Overkill risk factors (1×, 3.5×, 6.25×, 9× including base), level scaling, surviving-human bonus, and approximately 4.96% spending-cash share are retained. Contracts released after Update 2 have no historical official price; the new values are a balance design based on comparable original loot types, not recovered historical data.

## Bag base values

These are internal raw bag values before the job-class, risk, crew and level factors. The previous 30% modern-price policy made half meth more valuable than full meth and rare bags disproportionate. All existing 250.1 bag types were checked via the actual native CarryTweakData and MoneyManager:get_bag_value entry point; 124 carry definitions resolve to valid prices. Ordinary bags remain at or below the original full weapon bag value (700); selected rare multi-person/unique items have a limited premium. No bag-count cap, drop rule, required objective or mission chain has been changed.

| Bag value ID | 0.1.30 raw | 0.1.31 raw |
|---|---:|---:|
| `artifact_statue` | 1,500 | 600 |
| `black_tablet` | 3,000 | 600 |
| `box_unknown` | 3,000 | 450 |
| `circuit` | 150 | 150 |
| `cloaker_cocaine` | 450 | 500 |
| `cloaker_gold` | 600 | 600 |
| `cloaker_money` | 525 | 450 |
| `coke` | 500 | 500 |
| `coke_pure` | 900 | 700 |
| `corp_papers` | 750 | 150 |
| `corp_prototype` | 900 | 700 |
| `counterfeit_money` | 330 | 350 |
| `cro_loot` | 3,000 | 600 |
| `default` | 150 | 150 |
| `diamond_necklace` | 863 | 300 |
| `diamonds` | 125 | 125 |
| `drk_bomb_part` | 2,700 | 700 |
| `drone_control_helmet` | 6,000 | 700 |
| `evidence_bag` | 900 | 150 |
| `expensive_vine` | 863 | 450 |
| `faberge_egg` | 900 | 600 |
| `garden_gnome` | 3 | 3 |
| `gold` | 600 | 600 |
| `hope_diamond` | 9,000 | 1,400 |
| `lost_artifact` | 3,000 | 700 |
| `mad_master_server_value_1` | 1,500 | 250 |
| `mad_master_server_value_2` | 3,000 | 500 |
| `mad_master_server_value_3` | 4,500 | 750 |
| `mad_master_server_value_4` | 6,000 | 1,000 |
| `master_server` | 3,000 | 700 |
| `masterpiece_painting` | 3,000 | 600 |
| `meth` | 600 | 600 |
| `meth_half` | 1,950 | 300 |
| `money` | 450 | 450 |
| `mus_artifact_bag` | 300 | 150 |
| `old_wine` | 600 | 300 |
| `ordinary_wine` | 863 | 150 |
| `painting` | 150 | 150 |
| `present` | 615 | 150 |
| `prototype` | 3,000 | 700 |
| `ranc_weapon` | 900 | 700 |
| `red_diamond` | 3,000 | 900 |
| `robot_toy` | 863 | 150 |
| `rubies` | 450 | 250 |
| `safe` | 1,380 | 600 |
| `samurai_suit` | 1,500 | 600 |
| `sandwich` | 3,000 | 150 |
| `shells` | 630 | 350 |
| `toothbrush` | 5,400 | 150 |
| `treasure` | 960 | 600 |
| `turret` | 3,000 | 700 |
| `turret_part` | 1,800 | 350 |
| `unknown` | 1,500 | 450 |
| `vehicle_falcogini` | 1,200 | 1,000 |
| `vr_headset` | 863 | 300 |
| `warhead` | 1,380 | 700 |
| `weapon` | 700 | 700 |
| `weapon_glock` | 600 | 350 |
| `weapon_scar` | 600 | 450 |
| `weapons` | 700 | 700 |
| `women_shoes` | 863 | 150 |

## Loose loot

These are gross pickup values before any explicit mission multiplier. Later pickup types are fixed on the original scale rather than increasing with modern difficulty. Original pickup values remain unchanged.

| Pickup ID | Native Normal | Native Overkill | U2 recreation |
|---|---:|---:|---:|
| `diamondheist_big_diamond` | 1,150 | 11,500 | 1,500 |
| `diamondheist_vault_bust` | 900 | 9,000 | 1,200 |
| `diamondheist_vault_diamond` | 1,150 | 11,500 | 1,500 |
| `federali_medal` | 769 | 7,692 | 1,500 |
| `gen_atm` | 23,000 | 230,000 | 22,000 |
| `money_bundle` | 1,000 | 1,000 | 1,000 |
| `money_bundle_value` | 10,000 | 10,000 | 10,000 |
| `money_wrap_single_bundle_vscaled` | 385 | 3,800 | 1,000 |
| `mus_small_artifact` | 700 | 7,000 | 1,500 |
| `ring_band` | 1,954 | 1,954 | 1,500 |
| `slot_machine_payout` | 25,000 | 250,000 | 22,000 |
| `spawn_bucket_of_money` | 20,000 | 200,000 | 10,000 |
| `special_deposit_box` | 3,500 | 3,500 | 3,500 |
| `value_gold` | 3,000 | 3,000 | 3,000 |
| `vault_loot_banknotes` | 500 | 5,000 | 5,000 |
| `vault_loot_cash` | 1,200 | 11,500 | 5,000 |
| `vault_loot_chest` | 570 | 5,800 | 5,000 |
| `vault_loot_coins` | 800 | 8,000 | 3,500 |
| `vault_loot_diamond_chest` | 610 | 6,200 | 5,000 |
| `vault_loot_diamond_collection` | 650 | 6,500 | 2,500 |
| `vault_loot_gold` | 2,500 | 23,000 | 10,000 |
| `vault_loot_jewels` | 600 | 5,775 | 2,500 |
| `vault_loot_macka` | 1 | 1 | 1 |
| `vault_loot_ring` | 300 | 3,500 | 1,500 |
| `vault_loot_silver` | 540 | 5,400 | 3,500 |
| `vault_loot_trophy` | 690 | 6,900 | 2,500 |

## Later standard contracts

All 70 indexed standard later contracts (excluding historical aliases, hidden/nonstandard jobs, skirmish and Crime Spree; wrapper variants counted once). Gross base contract rewards below use a level-100 solo survivor, no bags or loose loot, and the actual mission-day counts resolved through job/variation wrappers. Every completed day gets stage pay; only the final day gets the job bonus. JC 80 is capped at historical JC 70 base payout. Earlier jobs and progression remain unchanged; later contracts were already routed through the U2 formula, so no separate native payout table is active. The wrapper-aware estimate was corrected. No assumption is made about per-map loot counts or completion time.

| Job ID | JC | Days | Normal | Hard | Very Hard | Overkill |
|---|---:|---:|---:|---:|---:|---:|
| `family` | 20 | 1 | 125,400 | 312,900 | 519,150 | 725,400 |
| `kosugi` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_fac` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_par` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_hcm` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_und` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_cro` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arm_for` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `big` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `mia` | 60 | 2 | 483,800 | 1,441,300 | 2,494,550 | 3,547,800 |
| `gallery` | 20 | 1 | 125,400 | 312,900 | 519,150 | 725,400 |
| `hox_wrapper` | 60 | 2 | 483,800 | 1,441,300 | 2,494,550 | 3,547,800 |
| `hox_3` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `pines` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `cage` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `mus` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `crojob1` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `crojob_wrapper` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `rat` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `shoutout_raid` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `arena` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `kenaz` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `jolly` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `red2` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `dinner` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `nail` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `cane` | 10 | 1 | 88,400 | 183,400 | 287,900 | 392,400 |
| `pbr` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `pbr2` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `peta` | 50 | 2 | 420,800 | 1,220,800 | 2,100,800 | 2,980,800 |
| `pal` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `man` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `mad` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `dark` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `born` | 60 | 2 | 483,800 | 1,441,300 | 2,494,550 | 3,547,800 |
| `friend` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `flat` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `help` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `haunted` | 10 | 1 | 88,400 | 183,400 | 287,900 | 392,400 |
| `spa` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `fish` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `moon` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |
| `run` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `glace` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `dah` | 30 | 1 | 162,400 | 442,400 | 750,400 | 1,058,400 |
| `rvd` | 60 | 2 | 483,800 | 1,441,300 | 2,494,550 | 3,547,800 |
| `hvh` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `wwh` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `brb` | 10 | 1 | 88,400 | 183,400 | 287,900 | 392,400 |
| `tag_wrapper` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `des` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `nmh` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `sah` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `vit` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `bph` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `mex` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `mex_cooking` | 50 | 1 | 236,400 | 701,400 | 1,212,900 | 1,724,400 |
| `bex` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `pex` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `fex_wrapper` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `chas` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `sand` | 60 | 1 | 273,400 | 830,900 | 1,444,150 | 2,057,400 |
| `chca` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `pent` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `ranc` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `trai` | 70 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `corp` | 80 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `deep` | 80 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `auc` | 80 | 1 | 310,400 | 960,400 | 1,675,400 | 2,390,400 |
| `roberts` | 40 | 1 | 199,400 | 571,900 | 981,650 | 1,391,400 |

### Limits of verification

Native Lua initialization, carry resolution and payout code were checked with Lua fixtures; the actual 250.1 maps were not run. The map-scripted quantity and time to secure loot are not available in the Lua data snapshots. Real-play testing is still needed, especially large vault heists and endless cooking maps.
