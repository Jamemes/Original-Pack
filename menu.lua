if DB and DB.create_entry then
    local orig_path = Idstring("guis/textures/pd2/skilltree/icons_atlas")
    local path = ModPath .. "assets/guis/textures/pd2/skilltree/icons_atlas.texture"
    DB:create_entry(Idstring("texture"), orig_path, path)
    
	if TextureCache and TextureCache.retrieve then
		TextureCache:retrieve(orig_path, Idstring("texture"), function() end)
	end
end

Hooks:Add("LocalizationManagerPostInit", "Update_2.LocalizationManagerPostInit", function(self, ...)
	LocalizationManager:add_localized_strings({
		menu_friends_only_game = "FRIENDS-ONLY",
		menu_cash = "Cash: $money;",
		menu_spendable_skill_points = "Unspent skill points: $points;",
		menu_lby_crimenet = "Choose New Contract",
		menu_lby_job_crimenet = "Choose New Contract",
		menu_crimenet = "CRIME.NET",
		menu_crimenet_offline = "CRIME.NET Offline",
		menu_skilltree = "Skills",
		menu_visit_community = "Gamehub",
		menu_quit = "Quit",

		menu_inside_man = "Inside Man",
		menu_fast_learner = "Fast Learner",
		menu_tactician = "Smooth Talker",
		menu_stockholm_syndrome = "Stockholm Syndrome",
		menu_black_marketeer = "Black Marketeer",
		menu_control_freak = "Control Freak",
		menu_ammo_2x = "Ammunition Specialist",
		menu_master_craftsman = "Improved Crafting",
		menu_drill_expert = "Drill Sergeant",
		menu_blast_radius = "Blast Radius",
		menu_silent_drilling = "Silent Drilling",
		menu_good_luck_charm = "Lucky Charm",

		menu_enforcer_desc = "COST: ##$basic;##\nThe Enforcer is a violent criminal, usually employed by crime syndicates to execute jobs that no one else can.\n\nSpending the first point in the Enforcer skill tree unlocks the ability to place the ammo bag deployable. The ammo bag can be used to gain ammo.",
		menu_carbon_blade_desc = "BASIC: ##$basic;##\nYou replace your saw blades with carbon blades, increasing your saw efficiency.\n\nACE: ##$pro;##\nAttacking enemies with the OVE9000 portable saw wears it down less than before. Saws gain additional durability and are even more effective.",
		menu_menu_enforcer_tier_6 = "You gain much more health.",
		menu_portable_saw_desc = "BASIC: ##$basic;##\nUnlocks the OVE9000 portable saw for you to use.\n\nACE: ##$pro;##\nThe durability of your saw blades is increased.",
		menu_menu_enforcer_tier_5 = "You do more damage.",
		menu_bandoliers_desc = "BASIC: ##$basic;##\nYour total ammo capacity is increased.\n\nACE: ##$pro;##\nEnemies drop additional ammunition.",
		menu_ammo_2x_desc = "BASIC: ##$basic;##\nYou can now place two ammo bags instead of just one.\n\nACE: ##$pro;##\nYour ammo bags have additional charges.",
		menu_menu_enforcer_tier_4 = "You gain even more health.",
		menu_shades_desc = "BASIC: ##$basic;##\nReduces the visual effect duration of flashbangs.\n\nACE: ##$pro;##\nFurther reduces the visual effect duration.",
		menu_menu_enforcer_tier_3 = "Enemies are even more easily supressed by you.",
		menu_underdog_desc = "BASIC: ##$basic;##\nWhen you are surrounded by three enemies or more, you receive an additional damage bonus.\n\nACE: ##$pro;##\nWhen you are surrounded by three enemies or more, you receive less damage from enemies.",
		menu_menu_enforcer_tier_2 = "You gain more health.",
		menu_ammo_reservoir_desc = "BASIC: ##$basic;##\nDirectly after you deploy an ammo bag, you can fire your weapon for several seconds without depleting your ammunition.\n\nACE: ##$pro;##\nYou can fire even longer without depleting your ammunition.",
		menu_menu_enforcer_tier_1 = "Enemies are more easily supressed by you.",
		menu_oppressor_desc = "BASIC: ##$basic;##\nYour weapons are more effective at suppressing enemies.\n\nACE: ##$pro;##\nYour weapons are even more effective at suppressing enemies.",
		menu_pack_mule_desc = "BASIC: ##$basic;##\nYou move faster when carrying bags.\n\nACE: ##$pro;##\nYou can throw bags further.",
		menu_show_of_force_desc = "BASIC: ##$basic;##\nYou can use your primary weapon in bleedout.\n\nACE: ##$pro;##\nYour armor recovers faster.",
		menu_steroids_desc = "BASIC: ##$basic;##\nYour melee attacks against non-specials do more damage.\n\nACE: ##$pro;##\nYour melee attacks against all enemies do more damage.",
		menu_tough_guy_desc = "BASIC: ##$basic;##\nReduces your camera shake when you are damaged by enemy fire.\n\nACE: ##$pro;##\nYour bleedout health is increased.",
		menu_shotgun_impact_desc = "BASIC: ##$basic;##\nYour weapon recoil with all shotguns is reduced.\n\nACE: ##$pro;##\nYou deal additional damage with shotguns.",
		menu_shotgun_cqb_desc = "BASIC: ##$basic;##\nIncreases your shotgun reload speed.\n\nACE: ##$pro;##\nIncreases your shotgun steel sight speed.",
		menu_wolverine_desc = "BASIC: ##$basic;##\nThe lower your health is, the more damage you do in melee.\n\nACE: ##$pro;##\nThe lower your health is, the more damage you do with ranged weapons.",
		menu_from_the_hip_desc = "BASIC: ##$basic;##\nIncreases your shotgun weapon accuracy when firing from the hip.\n\nACE: ##$pro;##\nIncreases your weapon accuracy when firing from the hip with all weapons.",
		menu_overkill_desc = "BASIC: ##$basic;##\nWhen you use a shotgun or the OVE9000 portable saw, you receive an additional damage bonus for a limited time when you kill an enemy.\n\nACE: ##$pro;##\nThe damage bonus now applies to all weapons. Skill must still be activated using a shotgun or the OVE9000 portable saw.",
		menu_juggernaut_desc = "BASIC: ##$basic;##\nUnlocks the ability to wear the Improved Combined Tactical Vest.\n\nACE: ##$pro;##\nWhen you melee Shield enemies, they get knocked back by the sheer force.",
		menu_control_freak_desc = "BASIC: ##$basic;##\nNoise created by you intimidates civilians.\n\nACE: ##$pro;##\nCivilians stay intimidated longer.",
		menu_mastermind_tier_6 = "The power of your intimidation when you shout is increased. Reduces the asset costs in the Job Overview.",
		menu_black_marketeer_desc = "BASIC: ##$basic;##\nReduces the cost of all your purchases.\n\nACE: ##$pro;##\nFurther reduces the cost of all your purchases. Selling items is now more lucrative as well.",
		menu_mastermind_tier_5 = "The time to convert an enemy is reduced.",
		menu_stockholm_syndrome_desc = "BASIC: ##$basic;##\nNearby civilians have a chance of reviving you if you interact with them.\n\nACE: ##$pro;##\nCivilians reviving you may give you ammunition.",
		menu_mastermind_tier_4 = "Your converted enemy gains more health and deals additional damage.",
		menu_tactician_desc = "BASIC: ##$basic;##\nYou are now more convincing when you interact with a pager.\n\nACE: ##$pro;##\nSpecial enemies marked by you take additional damage.",
		menu_mastermind_tier_3 = "Increases your shout distance.",
		menu_inside_man_desc = "BASIC: ##$basic;##\nReduces the asset costs in the Job Overview menu.\n\nACE: ##$pro;##\nUnlocks special Inside Man assets in the Job Overview menu.",
		menu_mastermind_tier_2 = "Increases stamina for you and your crew.",
		menu_fast_learner_desc = "BASIC: ##$basic;##\nYou gain additional experience when you complete days and jobs.\n\nACE: ##$pro;##\nYour crew gains additional experience when you complete days and jobs.",
		menu_combat_medic_desc = "BASIC: ##$basic;##\nAfter you have revived a crew member, you receive an additional damage bonus for a limited time.\n\nACE: ##$pro;##\nReviving a crew member gives them more health.",
		menu_mastermind_tier_1 = "Increases your doctor bag interaction speed.",
		menu_cable_guy_desc = "BASIC: ##$basic;##\nYou can cable tie hostages faster.\n\nACE: ##$pro;##\nSignificantly increases your supply of cable ties.",
		menu_mastermind_desc = "COST: ##$basic;##\nThe Mastermind is a manipulative leader who excels in situational control.\n\nSpending the first point in the Mastermind skill tree unlocks the ability to place the doctor bag deployable. The doctor bag can be used to regain health.",
		menu_triathlete_desc = "BASIC: ##$basic;##\nIncreases your stamina.\n\nACE: ##$pro;##\nIncreases stamina for you and your crew.",
		menu_leadership_desc = "BASIC: ##$basic;##\nYou and your crew's weapon recoil with pistols is reduced.\n\nACE: ##$pro;##\nYou and your crew's recoil with all weapons is reduced.",
		menu_dominator_desc = "BASIC: ##$basic;##\nYou can now intimidate non-special enemies. Less well trained enemies are easier to intimidate.\n\nACE: ##$pro;##\nThe power and range of your intimidation is increased.",
		menu_equilibrium_desc = "BASIC: ##$basic;##\nIncreases your accuracy with pistols and decreases the time it takes to pull and put away pistols.\n\nACE: ##$pro;##\nIncreases your rate of fire with pistols.",
		menu_medic_2x_desc = "BASIC: ##$basic;##\nYou can now place two doctor bags instead of just one.\n\nACE: ##$pro;##\nYour doctor bags have additional charges.",
		menu_joker_desc = "BASIC: ##$basic;##\nYou can convert a non-special enemy to fight on your side.\nThe enemy must have surrendered in order for you to convert it.\n\nACE: ##$pro;##\nThe converted enemy gains more health and deals additional damage.",
		menu_kilmer_desc = "BASIC: ##$basic;##\nIncreases your reload speed with assault rifles.\n\nACE: ##$pro;##\nYour weapon recoil with assault rifles is reduced.",
		menu_gun_fighter_desc = "BASIC: ##$basic;##\nYou reload pistols faster.\n\nACE: ##$pro;##\nYou deal additional damage with pistols.",
		menu_pistol_messiah_desc = "BASIC: ##$basic;##\nWhile downed, you are instantly revived if you kill an enemy with a pistol. You only have one charge. You will receive another charge when you get out of custody.\n\nACE: ##$pro;##\nYou gain three charges instead of one.",
		menu_inspire_desc = "BASIC: ##$basic;##\nYou revive crew members faster.\n\nACE: ##$pro;##\nYou can revive crew members at a distance by shouting at them.",
		menu_iron_man_desc = "BASIC: ##$basic;##\nImproves your armor so you can absorb more damage.\n\nACE: ##$pro;##\nThe armor recovery rate of you and your crew is increased.",
		menu_technician_tier_6 = "Your weapon mobility with all weapons is further increased. You gain more armor. Reduces the armor recovery time for you and your crew.",
		menu_silent_drilling_desc = "BASIC: ##$basic;##\nYour drill makes less noise. Civilians and guards are less likely to hear your drill and sound the alarm.\n\nACE: ##$pro;##\nYour drill is silent. Civilians and guards have to see the drill in order to sound the alarm.",
		menu_technician_tier_4 = "Increases your headshot damage.",
		menu_drill_expert_desc = "BASIC: ##$basic;##\nIncreases your drill efficiency making it faster.\n\nACE: ##$pro;##\nFurther increases your drill efficiency.",
		menu_technician_tier_3 = "Your cost of weapon and mask crafting is reduced even further.",
		menu_hardware_expert_desc = "BASIC: ##$basic;##\nYou fix the drill faster and you also deploy trip mines faster.\n\nACE: ##$pro;##\nGives drill a small chance to autorestart when it breaks down. You also deploy the sentry gun faster.",
		menu_technician_tier_2 = "Your weapon mobility with all weapons is increased.",
		menu_trip_mine_expert_desc = "BASIC: ##$basic;##\nAllows you to toggle between different modes on trip mines.\n\nACE: ##$pro;##\nUpgrades your trip mines with a sensor mode.",
		menu_trip_miner_desc = "BASIC: ##$basic;##\nAdds additional trip mines to your inventory.\n\nACE: ##$pro;##\nDecreases your trip mine deploy time.",
		menu_technician_tier_1 = "Your cost of weapon and mask crafting is reduced.",
		menu_technician_desc = "COST: ##$basic;##\nThe Technician is an expert in the practical application of criminal science, enjoying anything that goes BOOM!\n\nSpending the first point in the Technician skill tree unlocks the ability to place the trip mine deployable. The trip mine can be used to blow things up, like people and safes.",
		menu_discipline_desc = "BASIC: ##$basic;##\nYou take less damage while interacting with things.\n\nACE: ##$pro;##\nYou can now use steel sight while in bleedout.",
		menu_rifleman_desc = "BASIC: ##$basic;##\nYour snap to zoom is faster with assault rifles.\n\nACE: ##$pro;##\nYour weapon zoom level is increased with assault rifles.",
		menu_sharpshooter_desc = "BASIC: ##$basic;##\nYou are more accurate with all single shot weapons.\n\nACE: ##$pro;##\nYour weapon mobility is increased with all rifles.",
		menu_sentry_gun_desc = "BASIC: ##$basic;##\nUnlocks the sentry gun for you to use.\n\nACE: ##$pro;##\nYour sentry gun gains more health.",
		menu_master_craftsman_desc = "BASIC: ##$basic;##\nYour cost of weapon crafting is reduced.\n\nACE: ##$pro;##\nYour cost of mask crafting is reduced.",
		menu_blast_radius_desc = "BASIC: ##$basic;##\nThe radius of trip mine explosions are increased.\n\nACE: ##$pro;##\nThe radius is further increased.",
		menu_sentry_targeting_package_desc = "BASIC: ##$basic;##\nYour sentry gun gains improved accuracy.\n\nACE: ##$pro;##\nYour sentry gun rotational speed is increased.",
		menu_sentry_2_0_desc = "BASIC: ##$basic;##\nYour sentry gun receives extra ammunition.\n\nACE: ##$pro;##\nYour sentry gun receives a protective shield.",
		menu_technician_tier_5 = "Your cost of weapon and mask crafting is greatly reduced.",
		menu_shaped_charge_desc = "BASIC: ##$basic;##\nAdds even more trip mines to your inventory.\n\nACE: ##$pro;##\nTrip mines can now be converted to shaped charges, used to breach certain safes and doors.",
		menu_insulation_desc = "BASIC: ##$basic;##\nTaser shock attacks on you have a small chance of backfiring.\n\nACE: ##$pro;##\nInteracting with an enemy Taser while he is electrocuting you will electrocute him.",
		menu_mag_plus_desc = "BASIC: ##$basic;##\nAll your weapons get increased weapon magazine capacity.\n\nACE: ##$pro;##\nYour weapon magazine capacity is further increased.",
		menu_sentry_gun_2x_desc = "BASIC: ##$basic;##\nYou can now place two sentry guns instead of just one.\n\nACE: ##$pro;##\nYour sentry gun damage is increased.",
		menu_ecm_feedback_desc = "BASIC: ##$basic;##\nAdds a toggleable switch to the ECM jammer. When toggled, the ECM jammer has a chance to incapacitate your enemies within a certain radius.\n\nACE: ##$pro;##\nThe ECM feedback duration is increased.",
		menu_ghost_tier_6 = "Your chance of getting a higher quality item during a PAYDAY is increased.",
		menu_good_luck_charm_desc = "BASIC: ##$basic;##\nYour chance of getting a higher quality item during a PAYDAY is increased.\n\nACE: ##$pro;##\nYour chance is further increased.",
		menu_magic_touch_desc = "BASIC: ##$basic;##\nYou interact faster while lockpicking.\n\nACE: ##$pro;##\nYou can now silently crack safes by hand.",
		menu_ghost_tier_5 = "The time between swapping weapons is further reduced for you.",
		menu_nine_lives_desc = "BASIC: ##$basic;##\nYou gain the ability to absorb more damage before going into custody.\n\nACE: ##$pro;##\nWhen you get downed, you have a chance to get right back up.",
		menu_ghost_tier_4 = "You gain increased stealth.",
		menu_assassin_desc = "BASIC: ##$basic;##\nYour movement speed when you move and when you crouch is increased.\n\nACE: ##$pro;##\nEnemies do not cry out when shot or meleed to death.",
		menu_ghost_tier_3 = "Your chance to dodge is further increased.",
		menu_transporter_desc = "BASIC: ##$basic;##\nYou can pack and interact with loot bags faster.\n\nACE: ##$pro;##\nFurther increases your pack and interaction speed with loot bags.",
		menu_ghost_tier_2 = "The time between swapping weapons is reduced for you.",
		menu_scavenger_desc = "BASIC: ##$basic;##\nAdds additional value to loot that you pick up.\n\nACE: ##$pro;##\nAdds even more value to loot that you pick up.",
		menu_ghost_tier_1 = "Your chance to dodge is increased.",
		menu_sprinter_desc = "BASIC: ##$basic;##\nThe time before stamina regeneration starts is reduced and the regeneration rate of stamina is increased.\n\nACE: ##$pro;##\nYour sprint speed is increased and you have a better chance dodging enemy fire while moving.",
		menu_ghost_desc = "COST: ##$basic;##\nThe Ghost is a stealth artist, capable of grand theft without force or violence.\n\nSpending the first point in the Ghost skill tree unlocks the ability to use electronic countermeasure equipment, also known as the ECM jammer. When used, the ECM jammer can temporarily cancel out electronic devices such as cell phones and cameras.",
		menu_cat_burglar_desc = "BASIC: ##$basic;##\nYou take less damage from falling.\n\nACE: ##$pro;##\nYour fall damage is reduced so that you only take armor damage from falling. Your custody time is reduced.",
		menu_chameleon_desc = "BASIC: ##$basic;##\nCivilians and enemies find you less suspicious.\n\nACE: ##$pro;##\nYou are less inclined to be targeted when you are close to your crew members.",
		menu_cleaner_desc = "BASIC: ##$basic;##\nYou deal additional damage against special enemies.\n\nACE: ##$pro;##\nYou can bag and throw corpses.",
		menu_smg_master_desc = "BASIC: ##$basic;##\nIncreases your reload speed of SMG weapons.\n\nACE: ##$pro;##\nYour weapon recoil with SMG weapons is reduced.",
		menu_martial_arts_desc = "BASIC: ##$basic;##\nYou are more likely to knock down an enemy with a melee strike.\n\nACE: ##$pro;##\nYou take less damage from all melee attacks because of training.",
		menu_ecm_2x_desc = "BASIC: ##$basic;##\nYou can now place two ECM jammers instead of just one.\n\nACE: ##$pro;##\nThe ECM jammer duration is increased and the feedback duration lasts longer.",
		menu_hitman_desc = "BASIC: ##$basic;##\nYou deal additonal damage with all silenced weapons.\n\nACE: ##$pro;##\nYou deal even more damage.",
		menu_silence_expert_desc = "BASIC: ##$basic;##\nYour weapon recoil with silenced weapons is reduced.\n\nACE: ##$pro;##\nYour accuracy with silenced weapons is increased.",
		menu_ecm_booster_desc = "BASIC: ##$basic;##\nYour ECM jammer duration is increased.\n\nACE: ##$pro;##\nYour ECM jammer can now also be used to open certain doors.",
		menu_moving_target_desc = "BASIC: ##$basic;##\nYou now sprint while strafing.\n\nACE: ##$pro;##\nYou can now sprint in any direction.",
	})

	if Idstring("russian"):key() == SystemInfo:language():key() then
		LocalizationManager:add_localized_strings({
			menu_friends_only_game = "ТОЛЬКО ДЛЯ ДРУЗЕЙ",
			menu_cash = "Наличные: $money;",
			menu_spendable_skill_points =  "Непотраченные очки навыков: $points;",
			menu_lby_crimenet = "Выбрать контракт",
			menu_lby_job_crimenet = "Выбрать контракт",
			menu_crimenet = "CRIME.NET",
			menu_crimenet_offline = "CRIME.NET Офлайн",
			menu_skilltree = "Навыки",

			menu_inside_man = "Свой человек",
			menu_fast_learner = "Способный ученик",
			menu_tactician = "Свой парень",
			menu_stockholm_syndrome = "Стокгольмский синдром",
			menu_black_marketeer = "Спекулянт",
			menu_control_freak = "Эксперт по контролю",
			menu_ammo_2x = "Специалист по боеприпасам",
			menu_master_craftsman = "Улучшенное ремесло",
			menu_drill_expert = "Сержант-бурильщик",
			menu_blast_radius = "Радиус взрыва",
			menu_silent_drilling = "Бесшумное бурение",
			menu_good_luck_charm = "Талисман удачи",

			menu_enforcer_desc = "СТОИМОСТЬ: ##$basic;##\nШтурмовик — это жестокий преступник, которого преступные синдикаты обычно нанимают для выполнения работы, с которой никто другой не справится.\n\nВложение первого очка в дерево навыков Штурмовика открывает возможность размещать сумку с патронами. Сумку с патронами можно использовать для пополнения боезапаса.",
			menu_carbon_blade_desc = "БАЗОВЫЙ: ##$basic;##\nВы заменяете пильные диски на углеродные, повышая эффективность вашей пилы.\n\nПРОФИ: ##$pro;##\nАтака врагов портативной пилой OVE9000 изнашивает её меньше, чем раньше. Пилы получают дополнительную прочность и становятся еще более эффективными.",
			menu_menu_enforcer_tier_6 = "Вы получаете значительно больше здоровья.",
			menu_portable_saw_desc = "БАЗОВЫЙ: ##$basic;##\nОткрывает для использования портативную пилу OVE9000.\n\nПРОФИ: ##$pro;##\nПрочность дисков вашей пилы увеличена.",
			menu_menu_enforcer_tier_5 = "Вы наносите больше урона.",
			menu_bandoliers_desc = "БАЗОВЫЙ: ##$basic;##\nВаш общий запас патронов увеличен.\n\nПРОФИ: ##$pro;##\nВраги оставляют после себя больше боеприпасов.",
			menu_ammo_2x_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете размещать две сумки с патронами вместо одной.\n\nПРОФИ: ##$pro;##\nВаши сумки с патронами имеют дополнительные заряды.",
			menu_menu_enforcer_tier_4 = "Вы получаете еще больше здоровья.",
			menu_shades_desc = "БАЗОВЫЙ: ##$basic;##\nСнижает длительность визуального эффекта от светошумовых гранат.\n\nПРОФИ: ##$pro;##\nДополнительно снижает длительность визуального эффекта.",
			menu_menu_enforcer_tier_3 = "Вам становится еще легче подавлять врагов.",
			menu_underdog_desc = "БАЗОВЫЙ: ##$basic;##\nКогда вы окружены тремя и более врагами, вы получаете дополнительный бонус к урону.\n\nПРОФИ: ##$pro;##\nКогда вы окружены тремя и более врагами, вы получаете меньше урона от врагов.",
			menu_menu_enforcer_tier_2 = "Вы получаете больше здоровья.",
			menu_ammo_reservoir_desc = "БАЗОВЫЙ: ##$basic;##\nСразу после размещения сумки с патронами вы можете стрелять из своего оружия несколько секунд без расхода боеприпасов.\n\nПРОФИ: ##$pro;##\nВы можете стрелять еще дольше без расхода боеприпасов.",
			menu_menu_enforcer_tier_1 = "Вам становится легче подавлять врагов.",
			menu_oppressor_desc = "БАЗОВЫЙ: ##$basic;##\nВаше оружие более эффективно подавляет врагов.\n\nПРОФИ: ##$pro;##\nВаше оружие еще более эффективно подавляет врагов.",
			menu_pack_mule_desc = "БАЗОВЫЙ: ##$basic;##\nВы двигаетесь быстрее, когда несете сумки.\n\nПРОФИ: ##$pro;##\nВы можете бросать сумки дальше.",
			menu_show_of_force_desc = "БАЗОВЫЙ: ##$basic;##\nВы можете использовать свое основное оружие в состоянии падения (bleedout).\n\nПРОФИ: ##$pro;##\nВаша броня восстанавливается быстрее.",
			menu_steroids_desc = "БАЗОВЫЙ: ##$basic;##\nВаши атаки ближнего боя против обычных врагов наносят больше урона.\n\nПРОФИ: ##$pro;##\nВаши атаки ближнего боя против всех врагов наносят больше урона.",
			menu_tough_guy_desc = "БАЗОВЫЙ: ##$basic;##\nУменьшает тряску камеры, когда вы получаете урон от вражеского огня.\n\nПРОФИ: ##$pro;##\nВаш запас здоровья в состоянии падения увеличен.",
			menu_shotgun_impact_desc = "БАЗОВЫЙ: ##$basic;##\nОтдача при стрельбе из всех дробовиков снижена.\n\nПРОФИ: ##$pro;##\nВы наносите дополнительный урон из дробовиков.",
			menu_shotgun_cqb_desc = "БАЗОВЫЙ: ##$basic;##\nУвеличивает скорость перезарядки дробовиков.\n\nПРОФИ: ##$pro;##\nУвеличивает скорость прицеливания из дробовиков.",
			menu_wolverine_desc = "БАЗОВЫЙ: ##$basic;##\nЧем ниже ваше здоровье, тем больше урона вы наносите в ближнем бою.\n\nПРОФИ: ##$pro;##\nЧем ниже ваше здоровье, тем больше урона вы наносите из огнестрельного оружия.",
			menu_from_the_hip_desc = "БАЗОВЫЙ: ##$basic;##\nПовышает точность стрельбы из дробовиков при стрельбе от бедра.\n\nПРОФИ: ##$pro;##\nПовышает точность стрельбы от бедра для всех видов оружия.",
			menu_overkill_desc = "БАЗОВЫЙ: ##$basic;##\nКогда вы используете дробовик или портативную пилу OVE9000, убийство врага дает вам дополнительный бонус к урону на ограниченное время.\n\nПРОФИ: ##$pro;##\nБонус к урону теперь распространяется на все виды оружия. Навык все еще должен активироваться с помощью дробовика или портативной пилы OVE9000.",
			menu_juggernaut_desc = "БАЗОВЫЙ: ##$basic;##\nОткрывает возможность носить улучшенный комбинированный тактический бронежилет.\n\nПРОФИ: ##$pro;##\nКогда вы бьете врагов со щитами в ближнем бою, их отбрасывает назад силой удара.",
			menu_control_freak_desc = "БАЗОВЫЙ: ##$basic;##\nСоздаваемый вами шум запугивает гражданских лиц.\n\nПРОФИ: ##$pro;##\nГражданские лица остаются запуганными дольше.",
			menu_mastermind_tier_6 = "Сила вашего запугивания при крике увеличена. Снижает стоимость активов на экране обзора контракта.",
			menu_black_marketeer_desc = "БАЗОВЫЙ: ##$basic;##\nСнижает стоимость всех ваших покупок.\n\nПРОФИ: ##$pro;##\nДополнительно снижает стоимость всех ваших покупок. Продажа предметов теперь также приносит больше прибыли.",
			menu_mastermind_tier_5 = "Время, необходимое для обращения врага на свою сторону, сокращено.",
			menu_stockholm_syndrome_desc = "БАЗОВЫЙ: ##$basic;##\nНаходящиеся поблизости гражданские лица имеют шанс поднять вас, если вы взаимодействуете с ними.\n\nПРОФИ: ##$pro;##\nГражданские лица, поднимающие вас, могут дать вам патроны.",
			menu_mastermind_tier_4 = "Ваш обращенный враг получает больше здоровья и наносит дополнительный урон.",
			menu_tactician_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы звучите более убедительно, когда отвечаете на пейджер.\n\nПРОФИ: ##$pro;##\nПомеченные вами особые враги получают дополнительный урон.",
			menu_mastermind_tier_3 = "Увеличивает дальность вашего крика.",
			menu_inside_man_desc = "БАЗОВЫЙ: ##$basic;##\nСнижает стоимость активов в меню обзора контракта.\n\nПРОФИ: ##$pro;##\nОткрывает специальные активы «Своего человека» в меню обзора контракта.",
			menu_mastermind_tier_2 = "Увеличивает выносливость для вас и вашей команды.",
			menu_fast_learner_desc = "БАЗОВЫЙ: ##$basic;##\nВы получаете дополнительный опыт за выполнение дней и контрактов.\n\nПРОФИ: ##$pro;##\nВаша команда получает дополнительный опыт за выполнение дней и контрактов.",
			menu_combat_medic_desc = "БАЗОВЫЙ: ##$basic;##\nПосле того как вы подняли члена команды, вы получаете дополнительный бонус к урону на ограниченное время.\n\nПРОФИ: ##$pro;##\nПоднятие члена команды дает ему больше здоровья.",
			menu_mastermind_tier_1 = "Увеличивает скорость взаимодействия с медицинской сумкой.",
			menu_cable_guy_desc = "БАЗОВЫЙ: ##$basic;##\nВы можете связывать заложников быстрее.\n\nПРОФИ: ##$pro;##\nЗначительно увеличивает ваш запас кабельных стяжек.",
			menu_mastermind_desc = "СТОИМОСТЬ: ##$basic;##\nМанипулятор — это прирожденный лидер, который преуспевает в контроле ситуации.\n\nВложение первого очка в дерево навыков Манипулятора открывает возможность размещать медицинскую сумку. Медицинскую сумку можно использовать для восстановления здоровья.",
			menu_triathlete_desc = "БАЗОВЫЙ: ##$basic;##\nУвеличивает вашу выносливость.\n\nПРОФИ: ##$pro;##\nУвеличивает выносливость для вас и вашей команды.",
			menu_leadership_desc = "БАЗОВЫЙ: ##$basic;##\nОтдача при стрельбе из пистолетов снижена для вас и вашей команды.\n\nПРОФИ: ##$pro;##\nОтдача при стрельбе из всех видов оружия снижена для вас и вашей команды.",
			menu_dominator_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете запугивать обычных врагов. Менее обученных врагов запугать легче.\n\nПРОФИ: ##$pro;##\nСила и дальность вашего запугивания увеличены.",
			menu_equilibrium_desc = "БАЗОВЫЙ: ##$basic;##\nПовышает точность стрельбы из пистолетов и сокращает время, необходимое для того, чтобы достать и убрать пистолеты.\n\nПРОФИ: ##$pro;##\nПовышает темп стрельбы из пистолетов.",
			menu_medic_2x_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете размещать две медицинские сумки вместо одной.\n\nПРОФИ: ##$pro;##\nВаши медицинские сумки имеют дополнительные заряды.",
			menu_joker_desc = "БАЗОВЫЙ: ##$basic;##\nВы можете обратить обычного врага, чтобы он сражался на вашей стороне.\nВраг должен сдаться, чтобы вы могли его обратить.\n\nПРОФИ: ##$pro;##\nОбращенный враг получает больше здоровья и наносит дополнительный урон.",
			menu_kilmer_desc = "БАЗОВЫЙ: ##$basic;##\nУвеличивает скорость перезарядки штурмовых винтовок.\n\nПРОФИ: ##$pro;##\nОтдача при стрельбе из штурмовых винтовок снижена.",
			menu_gun_fighter_desc = "БАЗОВЫЙ: ##$basic;##\nВы перезаряжаете пистолеты быстрее.\n\nПРОФИ: ##$pro;##\nВы наносите дополнительный урон из пистолетов.",
			menu_pistol_messiah_desc = "БАЗОВЫЙ: ##$basic;##\nНаходясь в падении, вы мгновенно поднимаетесь, если убьете врага из пистолета. У вас есть только один заряд. Вы получите еще один заряд, когда освободитесь из-под стражи.\n\nПРОФИ: ##$pro;##\nВы получаете три заряда вместо одного.",
			menu_inspire_desc = "БАЗОВЫЙ: ##$basic;##\nВы поднимаете членов команды быстрее.\n\nПРОФИ: ##$pro;##\nВы можете поднимать членов команды на расстоянии, прикрикнув на них.",
			menu_iron_man_desc = "БАЗОВЫЙ: ##$basic;##\nУлучшает вашу броню, позволяя поглощать больше урона.\n\nПРОФИ: ##$pro;##\nСкорость восстановления брони увеличена для вас и вашей команды.",
			menu_technician_tier_6 = "Подвижность со всеми видами оружия дополнительно увеличена. Вы получаете больше брони. Сокращает время восстановления брони для вас и вашей команды.",
			menu_silent_drilling_desc = "БАЗОВЫЙ: ##$basic;##\nВаша дрель производит меньше шума. Гражданские лица и охранники с меньшей вероятностью услышат вашу дрель и поднимут тревогу.\n\nПРОФИ: ##$pro;##\nВаша дрель работает бесшумно. Гражданские лица и охранники должны увидеть дрель, чтобы поднять тревогу.",
			menu_technician_tier_4 = "Увеличивает ваш урон от выстрелов в голову.",
			menu_drill_expert_desc = "БАЗОВЫЙ: ##$basic;##\nПовышает эффективность дрели, делая её работу быстрее.\n\nПРОФИ: ##$pro;##\nДополнительно повышает эффективность дрели.",
			menu_technician_tier_3 = "Стоимость модификации оружия и создания масок снижена еще сильнее.",
			menu_hardware_expert_desc = "БАЗОВЫЙ: ##$basic;##\nВы чините дрель быстрее, а также быстрее устанавливаете мины-растяжки.\n\nПРОФИ: ##$pro;##\nДает дрели небольшой шанс автоматически перезапуститься при поломке. Вы также быстрее устанавливаете автоматическую турель.",
			menu_technician_tier_2 = "Ваша подвижность со всеми видами оружия увеличена.",
			menu_trip_mine_expert_desc = "БАЗОВЫЙ: ##$basic;##\nПозволяет переключаться между различными режимами мин-растяжек.\n\nПРОФИ: ##$pro;##\nМодернизирует ваши мины-растяжки, добавляя режим сенсора.",
			menu_trip_miner_desc = "БАЗОВЫЙ: ##$basic;##\nДобавляет дополнительные мины-растяжки в ваш инвентарь.\n\nПРОФИ: ##$pro;##\nУменьшает время установки мин-растяжек.",
			menu_technician_tier_1 = "Стоимость модификации оружия и создания масок снижена.",
			menu_technician_desc = "СТОИМОСТЬ: ##$basic;##\nТехник — это эксперт в практическом применении криминальной науки, обожающий всё, что делает БУМ!\n\nВложение первого очка в дерево навыков Техника открывает возможность размещать мины-растяжки. Мины-растяжки можно использовать для подрыва различных объектов, вроде людей и сейфов.",
			menu_discipline_desc = "БАЗОВЫЙ: ##$basic;##\nВы получаете меньше урона во время взаимодействия с объектами.\n\nПРОФИ: ##$pro;##\nТеперь вы можете использовать прицел, находясь в состоянии падения.",
			menu_rifleman_desc = "БАЗОВЫЙ: ##$basic;##\nВскидывание прицела у штурмовых винтовок происходит быстрее.\n\nПРОФИ: ##$pro;##\nУровень приближения прицела у штурмовых винтовок увеличен.",
			menu_sharpshooter_desc = "БАЗОВЫЙ: ##$basic;##\nВы стреляете точнее из любого оружия с одиночным режимом огня.\n\nПРОФИ: ##$pro;##\nПодвижность со всеми винтовками увеличена.",
			menu_sentry_gun_desc = "БАЗОВЫЙ: ##$basic;##\nОткрывает для использования автоматическую турель.\n\nПРОФИ: ##$pro;##\nВаша автоматическая турель получает больше здоровья.",
			menu_master_craftsman_desc = "БАЗОВЫЙ: ##$basic;##\nСтоимость модификации оружия снижена.\n\nПРОФИ: ##$pro;##\nСтоимость создания масок снижена.",
			menu_blast_radius_desc = "БАЗОВЫЙ: ##$basic;##\nРадиус взрыва мин-растяжек увеличен.\n\nПРОФИ: ##$pro;##\nРадиус взрыва дополнительно увеличен.",
			menu_sentry_targeting_package_desc = "БАЗОВЫЙ: ##$basic;##\nТочность вашей автоматической турели повышена.\n\nПРОФИ: ##$pro;##\nСкорость вращения вашей автоматической турели увеличена.",
			menu_sentry_2_0_desc = "БАЗОВЫЙ: ##$basic;##\nВаша автоматическая турель получает дополнительные боеприпасы.\n\nПРОФИ: ##$pro;##\nВаша автоматическая турель получает защитный щит.",
			menu_technician_tier_5 = "Стоимость модификации оружия и создания масок значительно снижена.",
			menu_shaped_charge_desc = "БАЗОВЫЙ: ##$basic;##\nДобавляет еще больше мин-растяжек в ваш инвентарь.\n\nПРОФИ: ##$pro;##\nМины-растяжки теперь можно превратить в кумулятивные заряды, используемые для взлома определенных сейфов и дверей.",
			menu_insulation_desc = "БАЗОВЫЙ: ##$basic;##\nШоковые атаки Тэйзера против вас имеют небольшой шанс обернуться против него самого.\n\nПРОФИ: ##$pro;##\nВзаимодействие с вражеским Тэйзером, пока он бьет вас током, ударит током его самого.",
			menu_mag_plus_desc = "БАЗОВЫЙ: ##$basic;##\nВместимость магазинов всего вашего оружия увеличена.\n\nПРОФИ: ##$pro;##\nВместимость магазинов вашего оружия дополнительно увеличена.",
			menu_sentry_gun_2x_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете размещать две автоматические турели вместо одной.\n\nПРОФИ: ##$pro;##\nУрон вашей автоматической турели увеличен.",
			menu_ecm_feedback_desc = "БАЗОВЫЙ: ##$basic;##\nДобавляет переключатель на генератор помех (ЕСМ). При активации генератор помех имеет шанс вывести из строя ваших врагов в определенном радиусе.\n\nПРОФИ: ##$pro;##\nДлительность работы генератора помех увеличена.",
			menu_ghost_tier_6 = "Ваш шанс получить предмет более высокого качества во время PAYDAY увеличен.",
			menu_good_luck_charm_desc = "БАЗОВЫЙ: ##$basic;##\nВаш шанс получить предмет более высокого качества во время PAYDAY увеличен.\n\nПРОФИ: ##$pro;##\nВаш шанс дополнительно увеличен.",
			menu_magic_touch_desc = "БАЗОВЫЙ: ##$basic;##\nВы взаимодействуете быстрее при взломе замков.\n\nПРОФИ: ##$pro;##\nТеперь вы можете бесшумно взламывать сейфы вручную.",
			menu_ghost_tier_5 = "Время смены оружия дополнительно сокращено для вас.",
			menu_nine_lives_desc = "БАЗОВЫЙ: ##$basic;##\nВы получаете способность выдерживать больше ранений, прежде чем попасть под стражу.\n\nПРОФИ: ##$pro;##\nКогда вас сбивают с ног, у вас есть шанс мгновенно подняться на ноги.",
			menu_ghost_tier_4 = "Ваша скрытность повышена.",
			menu_assassin_desc = "БАЗОВЫЙ: ##$basic;##\nСкорость вашего передвижения обычным шагом и в приседе увеличена.\n\nПРОФИ: ##$pro;##\nВраги не вскрикивают, когда их убивают выстрелом или в ближнем бою.",
			menu_ghost_tier_3 = "Ваш шанс уклониться от пуль дополнительно увеличен.",
			menu_transporter_desc = "БАЗОВЫЙ: ##$basic;##\nВы можете быстрее упаковывать сумки с добычей и взаимодействовать с ними.\n\nПРОФИ: ##$pro;##\nДополнительно увеличивает скорость упаковки и взаимодействия с сумками с добычей.",
			menu_ghost_tier_2 = "Время смены оружия сокращено для вас.",
			menu_scavenger_desc = "БАЗОВЫЙ: ##$basic;##\nДобавляет дополнительную стоимость к добыче, которую вы подбираете.\n\nПРОФИ: ##$pro;##\nДобавляет еще больше стоимости к добыче, которую вы подбираете.",
			menu_ghost_tier_1 = "Ваш шанс уклониться от пуль увеличен.",
			menu_sprinter_desc = "БАЗОВЫЙ: ##$basic;##\nВремя до начала восстановления выносливости сокращено, а скорость восстановления выносливости увеличена.\n\nПРОФИ: ##$pro;##\nСкорость вашего спринта увеличена, и у вас больше шансов уклониться от вражеского огня во время движения.",
			menu_ghost_desc = "СТОИМОСТЬ: ##$basic;##\nПризрак — это мастер скрытности, способный на крупную кражу без применения силы или насилия.\n\nВложение первого очка в дерево навыков Призрака открывает возможность использовать электронное оборудование противодействия, также известное как генератор помех (ЕСМ). При использовании генератор помех может временно отключать электронные устройства, такие как мобильные телефоны и камеры.",
			menu_cat_burglar_desc = "БАЗОВЫЙ: ##$basic;##\nВы получаете меньше урона при падении.\n\nПРОФИ: ##$pro;##\nУрон от падения снижен так, что при падении вы теряете только броню. Время вашего нахождения под стражей сокращено.",
			menu_chameleon_desc = "БАЗОВЫЙ: ##$basic;##\nГражданские лица и враги считают вас менее подозрительным.\n\nПРОФИ: ##$pro;##\nВас реже выбирают в качестве цели, когда вы находитесь близко к членам своей команды.",
			menu_cleaner_desc = "БАЗОВЫЙ: ##$basic;##\nВы наносите дополнительный урон особым врагам.\n\nПРОФИ: ##$pro;##\nВы можете упаковывать трупы в мешки и переносить их.",
			menu_smg_master_desc = "БАЗОВЫЙ: ##$basic;##\nУвеличивает скорость перезарядки пистолетов-пулеметов (SMG).\n\nПРОФИ: ##$pro;##\nОтдача при стрельбе из пистолетов-пулеметов (SMG) снижена.",
			menu_martial_arts_desc = "БАЗОВЫЙ: ##$basic;##\nУ вас больше шансов сбить врага с ног ударом ближнего боя.\n\nПРОФИ: ##$pro;##\nБлагодаря тренировкам вы получаете меньше урона от всех атак ближнего боя.",
			menu_ecm_2x_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете размещать две глушилки ECM вместо одной.\n\nПРОФИ: ##$pro;##\nДлительность работы генератора помех увеличена, а эффект обратной связи длится дольше.",
			menu_hitman_desc = "БАЗОВЫЙ: ##$basic;##\nВы наносите дополнительный урон из любого оружия с глушителем.\n\nПРОФИ: ##$pro;##\nВы наносите еще больше урона.",
			menu_silence_expert_desc = "БАЗОВЫЙ: ##$basic;##\nОтдача при стрельбе из оружия с глушителем снижена.\n\nПРОФИ: ##$pro;##\nТочность стрельбы из оружия с глушителем повышена.",
			menu_ecm_booster_desc = "БАЗОВЫЙ: ##$basic;##\nДлительность работы вашего генератора помех увеличена.\n\nПРОФИ: ##$pro;##\nВаш генератор помех теперь также можно использовать для открытия определенных дверей.",
			menu_moving_target_desc = "БАЗОВЫЙ: ##$basic;##\nТеперь вы можете использовать спринт при движении боком (стрейфе).\n\nПРОФИ: ##$pro;##\nТеперь вы можете бежать спринтом в любом направлении.",
		})
	end
end)

-- Native Update 249+ ModWorkshop browser is distinct from SuperBLT Mods.
-- Find the actual game node by its registered component, then retain its
-- real menu row (localization, update-glow, visibility, and destination)
-- BEFORE replacing the modern main/options node with the Update 2 layout.
local function find_native_modworkshop(menu)
	local destinations = {}
	local first_destination
	for _, node in ipairs(menu) do
		local components = node.menu_components
		local found = false
		if type(components) == "string" then
			for component in string.gmatch(components, "%S+") do
				if component == "modworkshop_menu" then found = true; break end
			end
		elseif type(components) == "table" then
			for _, component in ipairs(components) do
				if component == "modworkshop_menu" then found = true; break end
			end
		end
		if found and node.name then
			destinations[node.name] = true
			first_destination = first_destination or node.name
		end
	end
	if not first_destination then return end

	local native_item
	for _, node in ipairs(menu) do
		for _, row in ipairs(node) do
			if row._meta == "item" and destinations[row.next_node] then
				native_item = native_item or row
				-- Prefer the original main-menu entry if there is more than one.
				if node.name == "main" then return row, destinations end
			end
		end
	end
	-- The loader or another menu mod may already have removed the entry.
	-- The actual native destination still exists; use the native title ID.
	return native_item or {
		_meta = "item",
		name = "modworkshop_menu",
		text_id = "menu_mws_title",
		next_node = first_destination
	}, destinations
end

-- Options in the classic layout has no menu_components, so CoreMenuLogic
-- does not call set_active_components when returning to it. Close the
-- actual generated browser before navigating back; the native close is
-- idempotent and also unregisters input/update callbacks.
function MenuCallbackHandler:u2_close_modworkshop_menu()
	if managers.menu_component then
		managers.menu_component:_generated_close("modworkshop_menu")
	end
end

local function restore_native_modworkshop(menu, item, destinations)
	if not item then return end
	local options
	for _, node in ipairs(menu) do
		if node.name == "options" then options = node end
		-- Only the browser's root gets the back callback. Filters/details
		-- returning to the browser must keep their native behavior.
		if node.name == item.next_node then
			local existing = node.back_callback or ""
			if not (" " .. existing .. " "):find(" u2_close_modworkshop_menu ", 1, true) then
				node.back_callback = existing == "" and "u2_close_modworkshop_menu" or existing .. " u2_close_modworkshop_menu"
			end
		end
		if node.name == "main" or node.name == "options" then
			for i = #node, 1, -1 do
				local row = node[i]
				if row._meta == "item" and destinations[row.next_node] then table.remove(node, i) end
			end
		end
	end
	if not options then return end

	-- Reuse the U2 Options divider. Keep the existing BLT Mods / Mod Options
	-- rows and their relative positions untouched; insert the native browser
	-- immediately before them, following Clear Progress and the divider.
	local clear_index, divider_index
	for i, row in ipairs(options) do
		if row.name == "clear_progress" then clear_index = i end
		if clear_index and row.name == "blt_divider" then divider_index = i; break end
	end
	if not divider_index then
		divider_index = (clear_index or #options) + 1
		table.insert(options, divider_index, {
			_meta = "item", name = "u2_modworkshop_divider",
			type = "MenuItemDivider", no_text = true, size = 8
		})
	end
	table.insert(options, divider_index + 1, item)
end

Hooks:Add("CoreMenuData.LoadDataMenu", "Update_2.CoreMenuData.LoadDataMenu", function(menu_id, menu)
	local native_modworkshop, modworkshop_destinations
	if menu_id == "start_menu" then
		native_modworkshop, modworkshop_destinations = find_native_modworkshop(menu)
	end
	if menu_id == "pause_menu" then
		for index, node in pairs(menu) do
			if node.name == "options" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "controls",
						_meta = "default_item",
					},
					{
						help_id = "menu_controls_help",
						name = "controls",
						next_node = "controls",
						_meta = "item",
						text_id = "menu_controls",
					},
					{
						help_id = "menu_video_help",
						name = "video",
						next_node = "video",
						_meta = "item",
						text_id = "menu_video",
					},
					{
						help_id = "menu_sound_help",
						name = "sound",
						next_node = "sound",
						_meta = "item",
						text_id = "menu_sound",
					},
					{
						previous_node = true,
						name = "back",
						text_id = "menu_back",
						_meta = "item",
						visible_callback = "is_pc_controller",
						back = true,
					},
					{
						type = "MenuItemDivider",
						name = "blt_divider",
						_meta = "item",
						no_text = true,
						size = 8,
					},
					{
						help_id = "blt_options_menu_lua_mod_options_desc",
						name = "blt_options",
						text_id = "blt_options_menu_lua_mod_options",
						_meta = "item",
						next_node = "blt_options",
					},
					{
						help_id = "blt_options_menu_keybinds_desc",
						name = "blt_keybinds",
						text_id = "blt_options_menu_keybinds",
						_meta = "item",
						next_node = "blt_keybinds",
						visible_callback = "blt_show_keybinds_item",
					},
					name = "options",
					back_callback = "save_settings",
					item = {
						help_id = "menu_controls_help",
						name = "controls",
						next_node = "controls",
						_meta = "item",
						text_id = "menu_controls",
					},
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					topic_id = "menu_options",
					default_item = {
						name = "controls",
						_meta = "default_item",
					},
				}
			elseif node.name == "pause" and node[1] then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "resume_game",
						_meta = "default_item",
					},
					{
						name = "resume_game",
						_meta = "item",
						callback = "resume_game",
						text_id = "menu_resume_game",
					},
					{
						name = "restart_game",
						text_id = "menu_restart_game",
						_meta = "item",
						callback = "restart_game",
						visible_callback = "singleplayer_restart",
					},
					{
						text_id = "menu_options",
						_meta = "item",
						name = "options",
						next_node = "options",
					},
					{
						name = "edit_game_settings",
						next_node = "edit_game_settings",
						_meta = "item",
						visible_callback = "is_server is_multiplayer",
						text_id = "menu_edit_game_settings",
					},
					{
						name = "kick_player",
						next_node = "kick_player",
						_meta = "item",
						visible_callback = "kick_player_visible",
						text_id = "menu_kick_player",
					},
					{
						name = "mute_player",
						next_node = "mute_player",
						_meta = "item",
						visible_callback = "is_multiplayer voice_enabled is_win32",
						text_id = "menu_mute_players",
					},
					{
						name = "invite_friends_STEAM",
						text_id = "menu_invite_friends",
						_meta = "item",
						callback = "invite_friends_STEAM",
						visible_callback = "is_win32_not_lan is_multiplayer has_dropin",
					},
					{
						name = "abort_mission",
						text_id = "menu_abort_mission",
						visible_callback = "is_not_editor is_server is_multiplayer",
						_meta = "item",
						callback = "abort_mission",
						sound = false,
					},
					{
						name = "end_game",
						text_id = "menu_end_game",
						visible_callback = "is_not_editor",
						_meta = "item",
						callback = "end_game",
						sound = false,
					},
					back_callback = "resume_game",
					menu_components = "ingame_contract",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					topic_id = "menu_ingame_menu",
					align_line = 0.75,
					item = {
						name = "resume_game",
						_meta = "item",
						callback = "resume_game",
						text_id = "menu_resume_game",
					},
					default_item = {
						name = "resume_game",
						_meta = "default_item",
					},
					name = "pause",
				}
			end
		end
	elseif menu_id == "start_menu" then
		for index, node in pairs(menu) do
			if node.name == "inventory" then
				menu[index] = {
					{
						name = "back",
						_meta = "default_item",
					},
					no_item_parent = true,
					back_callback = "save_progress leave_blackmarket",
					menu_components = "blackmarket",
					_meta = "node",
					no_menu_wrapper = true,
					sync_state = "inventory",
					name = "inventory",
					modifier = "MenuComponentInitiator",
					default_item = {
						name = "back",
						_meta = "default_item",
					},
					topic_id = "menu_inventory",
					scene_state = "lobby",
				}
			elseif node.name == "options" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "controls",
						_meta = "default_item",
					},
					{
						help_id = "menu_controls_help",
						name = "controls",
						next_node = "controls",
						_meta = "item",
						text_id = "menu_controls",
					},
					{
						help_id = "menu_video_help",
						name = "video",
						next_node = "video",
						_meta = "item",
						text_id = "menu_video",
					},
					{
						help_id = "menu_sound_help",
						name = "sound",
						next_node = "sound",
						_meta = "item",
						text_id = "menu_sound",
					},
					{
						help_id = "menu_option_default_help",
						name = "option_default",
						text_id = "menu_option_default",
						_meta = "item",
						callback = "set_default_options",
					},
					{
						help_id = "menu_clear_progress_help",
						name = "clear_progress",
						text_id = "menu_clear_progress",
						_meta = "item",
						callback = "clear_progress",
						visible_callback = "is_not_multiplayer",
					},
					{
						previous_node = true,
						name = "back",
						text_id = "menu_back",
						_meta = "item",
						visible_callback = "is_pc_controller",
						back = true,
					},
					{
						type = "MenuItemDivider",
						name = "blt_divider",
						_meta = "item",
						no_text = true,
						size = 8,
					},
					{
						help_id = "blt_options_menu_blt_mods_desc",
						name = "blt_mods_new",
						text_id = "blt_options_menu_blt_mods",
						_meta = "item",
						next_node = "blt_mods",
					},
					{
						help_id = "blt_options_menu_lua_mod_options_desc",
						name = "blt_options",
						text_id = "blt_options_menu_lua_mod_options",
						_meta = "item",
						next_node = "blt_options",
					},
					{
						help_id = "blt_options_menu_keybinds_desc",
						name = "blt_keybinds",
						text_id = "blt_options_menu_keybinds",
						_meta = "item",
						next_node = "blt_keybinds",
						visible_callback = "blt_show_keybinds_item",
					},
					back_callback = "save_settings",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					stencil_align = "center",
					stencil_image = "bg_options",
					sync_state = "options",
					name = "options",
					modifier = "MenuOptionInitiator",
					default_item = {
						name = "controls",
						_meta = "default_item",
					},
					topic_id = "menu_options",
					item = {
						help_id = "menu_controls_help",
						name = "controls",
						next_node = "controls",
						_meta = "item",
						text_id = "menu_controls",
					},
				}
			elseif node.name == "edit_game_settings" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "lobby_permission",
						_meta = "default_item",
					},
					{
						{
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						{
							value = "friends_only",
							_meta = "option",
							text_id = "menu_friends_only_game",
						},
						{
							value = "private",
							_meta = "option",
							text_id = "menu_private_game",
						},
						help_id = "menu_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_permission",
						text_id = "menu_permission",
						option = {
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						_meta = "item",
						callback = "choice_lobby_permission",
						visible_callback = "is_multiplayer",
					},
					{
						{
							localize = false,
							_meta = "option",
							value = 0,
							text_id = 0,
						},
						{
							localize = false,
							text_id = 10,
							value = 10,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 20,
							value = 20,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 30,
							value = 30,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 40,
							value = 40,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 50,
							value = 50,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 60,
							value = 60,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 70,
							value = 70,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 80,
							value = 80,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 90,
							value = 90,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 100,
							value = 100,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						help_id = "menu_reputation_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_reputation_permission",
						text_id = "menu_reputation_permission",
						option = {
							localize = false,
							_meta = "option",
							value = 0,
							text_id = 0,
						},
						_meta = "item",
						callback = "choice_lobby_reputation_permission",
						visible_callback = "is_multiplayer",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = 0,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_drop_in_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_drop_in",
						text_id = "menu_toggle_drop_in",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_drop_in",
						visible_callback = "is_multiplayer",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = 0,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_ai_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_ai",
						text_id = "menu_toggle_ai",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_crimenet_team_ai",
					},
					{
						previous_node = true,
						name = "back",
						text_id = "menu_back",
						_meta = "item",
						visible_callback = "is_pc_controller",
						back = true,
					},
					use_info_rect = false,
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					stencil_align = "manual",
					align_line = 0.75,
					topic_id = "menu_edit_game_settings",
					sync_state = "options",
					item = {
						{
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						{
							value = "friends_only",
							_meta = "option",
							text_id = "menu_friends_only_game",
						},
						{
							value = "private",
							_meta = "option",
							text_id = "menu_private_game",
						},
						help_id = "menu_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_permission",
						text_id = "menu_permission",
						option = {
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						_meta = "item",
						callback = "choice_lobby_permission",
						visible_callback = "is_multiplayer",
					},
					modifier = "LobbyOptionInitiator GlobalSuccessRateInitiator",
					stencil_image = "guis/textures/bg_lobby_fullteam",
					default_item = {
						name = "lobby_permission",
						_meta = "default_item",
					},
					stencil_align_percent = 65,
					name = "edit_game_settings",
				}
			elseif node.name == "crimenet_contract_singleplayer" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "accept_contract",
						_meta = "default_item",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = 0,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_ai_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_ai",
						text_id = "menu_toggle_ai",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_crimenet_team_ai",
					},
					{
						name = "accept_contract",
						text_id = "cn_menu_accept_contract",
						align = "right",
						_meta = "item",
						callback = "accept_crimenet_contract",
					},
					{
						previous_node = true,
						name = "decline_contract",
						text_id = "cn_menu_decline_contract",
						align = "right",
						_meta = "item",
					},
					align_line_proportions = 0.69999998807907,
					menu_components = "crimenet crimenet_contract",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					topic_id = "menu_crimenet",
					item = {
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = 0,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_ai_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_ai",
						text_id = "menu_toggle_ai",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = 1,
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_crimenet_team_ai",
					},
					modifier = "MenuCrimeNetContractInitiator",
					scene_state = "lobby",
					default_item = {
						name = "accept_contract",
						_meta = "default_item",
					},
					name = "crimenet_contract_singleplayer",
					gui_class = "MenuNodeCrimenetGui",
				}
			elseif node.name == "crimenet_contract_host" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "accept_contract",
						_meta = "default_item",
					},
					{
						{
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						{
							value = "friends_only",
							_meta = "option",
							text_id = "menu_friends_only_game",
						},
						{
							value = "private",
							_meta = "option",
							text_id = "menu_private_game",
						},
						help_id = "menu_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_permission",
						text_id = "menu_permission",
						option = {
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						_meta = "item",
						callback = "choice_crimenet_lobby_permission",
						visible_callback = "is_not_server is_multiplayer",
					},
					{
						{
							localize = false,
							_meta = "option",
							value = 0,
							text_id = 0,
						},
						{
							localize = false,
							text_id = 10,
							value = 10,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 20,
							value = 20,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 30,
							value = 30,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 40,
							value = 40,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 50,
							value = 50,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 60,
							value = 60,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 70,
							value = 70,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 80,
							value = 80,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 90,
							value = 90,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						{
							localize = false,
							text_id = 100,
							value = 100,
							_meta = "option",
							visible_callback = "reputation_check",
						},
						help_id = "menu_reputation_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_reputation_permission",
						text_id = "menu_reputation_permission",
						option = {
							localize = false,
							_meta = "option",
							value = 0,
							text_id = 0,
						},
						_meta = "item",
						callback = "choice_crimenet_lobby_reputation_permission",
						visible_callback = "is_not_server is_multiplayer",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = "off",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_drop_in_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_drop_in",
						text_id = "menu_toggle_drop_in",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_crimenet_drop_in",
						visible_callback = "is_not_server is_multiplayer",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = "off",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						help_id = "menu_toggle_ai_help",
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_ai",
						text_id = "menu_toggle_ai",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_crimenet_team_ai",
						visible_callback = "is_not_server",
					},
					{
						name = "accept_contract",
						text_id = "cn_menu_accept_contract",
						align = "right",
						_meta = "item",
						callback = "accept_crimenet_contract",
					},
					{
						previous_node = true,
						name = "decline_contract",
						text_id = "cn_menu_decline_contract",
						align = "right",
						_meta = "item",
					},
					align_line_proportions = 0.69999998807907,
					menu_components = "crimenet crimenet_contract",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					topic_id = "menu_crimenet",
					item = {
						{
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						{
							value = "friends_only",
							_meta = "option",
							text_id = "menu_friends_only_game",
						},
						{
							value = "private",
							_meta = "option",
							text_id = "menu_private_game",
						},
						help_id = "menu_permission_help",
						type = "MenuItemMultiChoice",
						name = "lobby_permission",
						text_id = "menu_permission",
						option = {
							value = "public",
							_meta = "option",
							text_id = "menu_public_game",
						},
						_meta = "item",
						callback = "choice_crimenet_lobby_permission",
						visible_callback = "is_not_server is_multiplayer",
					},
					modifier = "MenuCrimeNetContractInitiator",
					scene_state = "lobby",
					default_item = {
						name = "accept_contract",
						_meta = "default_item",
					},
					name = "crimenet_contract_host",
					gui_class = "MenuNodeCrimenetGui",
				}
			elseif node.name == "lobby" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "start_the_game",
						_meta = "default_item",
					},
					{
						sign_in = false,
						name = "crimenet",
						next_node = "crimenet_no_servers",
						visible_callback = "is_server",
						_meta = "item",
						callback = "play_online_game",
						text_id = "menu_choose_contract",
					},
					{
						name = "edit_game_settings",
						next_node = "edit_game_settings",
						_meta = "item",
						visible_callback = "is_server",
						text_id = "menu_edit_game_settings",
					},
					{
						icon_visible_callback = "got_new_lootdrop",
						name = "inventory",
						next_node = "inventory",
						_meta = "item",
						icon = "guis/textures/pd2/blackmarket/inv_newdrop",
						text_id = "menu_inventory",
					},
					{
						icon_visible_callback = "got_skillpoint_to_spend",
						name = "skilltree",
						next_node = "skilltree",
						_meta = "item",
						icon = "guis/textures/pd2/shared_skillpoint_symbol",
						text_id = "menu_skilltree",
					},
					{
						text_id = "menu_options",
						_meta = "item",
						name = "options",
						next_node = "options",
					},
					{
						no_text = true,
						name = "divider_test2",
						_meta = "item",
						type = "MenuItemDivider",
						size = 8,
					},
					{
						name = "kick_player",
						next_node = "kick_player",
						_meta = "item",
						visible_callback = "is_server is_multiplayer",
						text_id = "menu_kick_player",
					},
					{
						name = "mute_player",
						next_node = "mute_player",
						_meta = "item",
						visible_callback = "is_multiplayer voice_enabled is_win32",
						text_id = "menu_mute_players",
					},
					{
						name = "invite_friends_STEAM",
						text_id = "menu_invite_friends",
						_meta = "item",
						callback = "invite_friends_STEAM",
						visible_callback = "is_win32_not_lan is_multiplayer",
					},
					{
						no_text = true,
						name = "divider_test2",
						_meta = "item",
						type = "MenuItemDivider",
						size = 8,
					},
					{
						name = "leave_lobby",
						_meta = "item",
						callback = "leave_lobby",
						text_id = "menu_leave_lobby",
					},
					{
						name = "start_the_game",
						text_id = "menu_start_the_game",
						visible_callback = "is_server got_job",
						_meta = "item",
						callback = "lobby_start_the_game",
						pd2_corner = true,
					},
					use_info_rect = false,
					topic_id = "menu_lobby",
					stencil_image = "guis/textures/bg_lobby_fullteam",
					menu_components = "contract lobby_chats",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					stencil_align = "manual",
					align_line = 0.75,
					block_back = true,
					sync_state = "lobby",
					item = {
						sign_in = false,
						name = "crimenet",
						next_node = "crimenet_no_servers",
						visible_callback = "is_server",
						_meta = "item",
						callback = "play_online_game",
						text_id = "menu_choose_contract",
					},
					modifier = "LobbyOptionInitiator MenuSoundCreator",
					stencil_align_percent = 65,
					default_item = {
						name = "start_the_game",
						_meta = "default_item",
					},
					name = "lobby",
					scene_state = "lobby",
				}
			elseif node.name == "crimenet_filters" then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "menu_legend_back",
						_meta = "legend",
					},
					{
						name = "apply",
						_meta = "default_item",
					},
					{
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = "off",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_friends_only",
						text_id = "menu_toggle_friends_only",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_friends_only",
						visible_callback = "is_multiplayer",
					},
					{
						{
							value = 1,
							_meta = "option",
							text_id = "menu_dist_filter_close",
						},
						{
							value = 2,
							_meta = "option",
							text_id = "menu_dist_filter_far",
						},
						{
							value = 3,
							_meta = "option",
							text_id = "menu_dist_filter_worldwide",
						},
						visible_callback = "is_win32",
						type = "MenuItemMultiChoice",
						name = "server_filter",
						filter = true,
						option = {
							value = 1,
							_meta = "option",
							text_id = "menu_dist_filter_close",
						},
						_meta = "item",
						callback = "choice_distance_filter",
						text_id = "menu_dist_filter",
					},
					{
						previous_node = true,
						name = "apply",
						text_id = "menu_apply_settings",
						align = "right",
						_meta = "item",
					},
					align_line_proportions = 0.69999998807907,
					menu_components = "crimenet crimenet_filters",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					topic_id = "menu_crimenet",
					item = {
						{
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						{
							s_x = 0,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 0,
							s_h = 24,
							value = "off",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						type = "CoreMenuItemToggle.ItemToggle",
						name = "toggle_friends_only",
						text_id = "menu_toggle_friends_only",
						option = {
							s_x = 24,
							s_icon = "guis/textures/menu_tickbox",
							_meta = "option",
							w = 24,
							y = 0,
							s_y = 24,
							x = 24,
							s_h = 24,
							value = "on",
							h = 24,
							icon = "guis/textures/menu_tickbox",
							s_w = 24,
						},
						_meta = "item",
						callback = "choice_friends_only",
						visible_callback = "is_multiplayer",
					},
					modifier = "MenuCrimeNetFiltersInitiator",
					scene_state = "lobby",
					default_item = {
						name = "apply",
						_meta = "default_item",
					},
					name = "crimenet_filters",
					gui_class = "MenuNodeCrimenetFiltersGui",
				}
			elseif node.name == "main" and node[1] then
				menu[index] = {
					{
						name = "menu_legend_select",
						_meta = "legend",
					},
					{
						name = "dlc_buy_pc",
						_meta = "default_item",
					},
					{
						help_id = "menu_crimenet_help",
						sign_in = true,
						name = "crimenet",
						next_node = "crimenet",
						_meta = "item",
						callback = "play_online_game",
						text_id = "menu_crimenet",
					},
					{
						help_id = "menu_crimenet_offline_help",
						sign_in = false,
						name = "crimenet_offline",
						next_node = "crimenet_single_player",
						_meta = "item",
						callback = "play_single_player",
						text_id = "menu_crimenet_offline",
					},
					{
						icon_visible_callback = "got_new_lootdrop",
						name = "inventory",
						next_node = "inventory",
						text_id = "menu_inventory",
						_meta = "item",
						icon = "guis/textures/pd2/blackmarket/inv_newdrop",
						help_id = "menu_inventory_help",
					},
					{
						icon_visible_callback = "got_skillpoint_to_spend",
						name = "skilltree",
						next_node = "skilltree",
						text_id = "menu_skilltree",
						_meta = "item",
						icon = "guis/textures/pd2/shared_skillpoint_symbol",
						help_id = "menu_skilltree_help",
					},
					{
						help_id = "menu_safehouse_help",
						name = "safehouse",
						text_id = "menu_safehouse",
						_meta = "item",
						callback = "play_safehouse",
					},
					{
						no_text = true,
						name = "divider_test2",
						_meta = "item",
						type = "MenuItemDivider",
						size = 8,
					},
					{
						help_id = "menu_visit_gamehub_help",
						name = "gamehub",
						text_id = "menu_visit_gamehub",
						_meta = "item",
						callback = "on_visit_gamehub",
						visible_callback = "is_win32",
					},
					{
						help_id = "menu_options_help",
						name = "options",
						next_node = "options",
						_meta = "item",
						text_id = "menu_options",
					},
					{
						help_id = "menu_credits_help",
						name = "credits",
						next_node = "credits",
						_meta = "item",
						text_id = "menu_credits",
					},
					{
						no_text = true,
						name = "divider_test2",
						_meta = "item",
						type = "MenuItemDivider",
						size = 8,
					},
					{
						help_id = "menu_quit_help",
						name = "quit",
						text_id = "menu_quit",
						_meta = "item",
						callback = "quit_game",
						visible_callback = "is_win32",
					},
					use_info_rect = false,
					menu_components = "player_profile menuscene_info news",
					legend = {
						name = "menu_legend_select",
						_meta = "legend",
					},
					_meta = "node",
					stencil_align = "center",
					align_line = 0.75,
					topic_id = "menu_main_menu",
					sync_state = "main_menu",
					item = {
						help_id = "menu_dlc_buy_help",
						visible_callback = "is_win32 has_full_game not_has_all_dlcs",
						name = "dlc_buy_pc",
						text_id = "menu_dlc_buy",
						trial_buy = true,
						_meta = "item",
						callback = "dlc_buy_pc",
						stencil_image = "bg_dlc",
					},
					modifier = "MenuPSNPlayerProfileInitiator",
					stencil_image = "bg_startscreen",
					default_item = {
						name = "dlc_buy_pc",
						_meta = "default_item",
					},
					name = "main",
					scene_state = "standard",
				}
			end
		end
	end
	if menu_id == "start_menu" then
		restore_native_modworkshop(menu, native_modworkshop, modworkshop_destinations)
	end
end)

MenuCrimeNetFiltersInitiator = MenuCrimeNetFiltersInitiator or class()

function MenuCrimeNetFiltersInitiator:modify_node(original_node, data)
	local node = deep_clone(original_node)
	node:item("toggle_friends_only"):set_value(Global.game_settings.search_friends_only and "on" or "off")
	if MenuCallbackHandler:is_win32() then
		node:item("server_filter"):set_value(managers.network.matchmake:distance_filter())
	end
	if data and data.back_callback then
		table.insert(node:parameters().back_callback, data.back_callback)
	end
	node:parameters().menu_component_data = data
	return node
end

function MenuCrimeNetContractInitiator:modify_node(original_node, data)
	local node = deep_clone(original_node)
	if Global.game_settings.single_player then
		node:item("toggle_ai"):set_value(Global.game_settings.team_ai)
	elseif not data.server then
		node:item("lobby_permission"):set_value(Global.game_settings.permission)
		node:item("lobby_reputation_permission"):set_value(Global.game_settings.reputation_permission)
		node:item("toggle_drop_in"):set_value(Global.game_settings.drop_in_allowed)
		node:item("toggle_ai"):set_value(Global.game_settings.team_ai)
	end
	if data and data.back_callback then
		table.insert(node:parameters().back_callback, data.back_callback)
	end
	node:parameters().menu_component_data = data
	return node
end

function LobbyOptionInitiator:modify_node(node)
	MenuManager.refresh_level_select(node, Network:is_server())
	local item_permission_campaign = node:item("lobby_permission")
	if item_permission_campaign then
		item_permission_campaign:set_value(Global.game_settings.permission)
	end
	local item_lobby_toggle_drop_in = node:item("toggle_drop_in")
	if item_lobby_toggle_drop_in then
		item_lobby_toggle_drop_in:set_value(Global.game_settings.drop_in_allowed)
	end
	local item_lobby_toggle_ai = node:item("toggle_ai")
	if item_lobby_toggle_ai then
		item_lobby_toggle_ai:set_value(Global.game_settings.team_ai)
	end
	local character_item = node:item("choose_character")
	if character_item then
		local value = managers.network:session() and managers.network:session():local_peer():character() or "random"
		character_item:set_value(value)
	end
	local reputation_permission_item = node:item("lobby_reputation_permission")
	if reputation_permission_item then
		reputation_permission_item:set_value(Global.game_settings.reputation_permission)
	end
	return node
end

-- Native Pro Job callbacks are guarded even if a stale menu is open.
dofile(ModPath .. "hooks/narrative/restart_guard.lua")
dofile(ModPath .. "hooks/narrative/contract_access.lua")

dofile(ModPath .. "hooks/difficulties/menu.lua")
