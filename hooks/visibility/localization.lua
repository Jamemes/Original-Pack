-- The original interface uses bm_menu_concealment internally for Visibility.
Hooks:Add("LocalizationManagerPostInit", "Update2.LegacyVisibility", function(self)
	local language = SystemInfo:language():key()
	local strings = {
		bm_menu_concealment = "Visibility",
		bm_menu_concealment_desc = "Visibility of equipped weapons and armor.",
		bm_menu_concealment_low = "Low",
		bm_menu_concealment_medium = "Medium",
		bm_menu_concealment_high = "High"
	}
	if language == Idstring("russian"):key() then
		strings = {
			bm_menu_concealment = "Заметность",
			bm_menu_concealment_desc = "Заметность выбранного оружия и брони.",
			bm_menu_concealment_low = "Низкая",
			bm_menu_concealment_medium = "Средняя",
			bm_menu_concealment_high = "Высокая"
		}
	elseif language == Idstring("french"):key() then
		strings = {bm_menu_concealment = "Visibilité", bm_menu_concealment_desc = "Visibilité des armes et de l'armure équipées.", bm_menu_concealment_low = "Faible", bm_menu_concealment_medium = "Moyenne", bm_menu_concealment_high = "Élevée"}
	elseif language == Idstring("german"):key() then
		strings = {bm_menu_concealment = "Sichtbarkeit", bm_menu_concealment_desc = "Sichtbarkeit ausgerüsteter Waffen und Rüstung.", bm_menu_concealment_low = "Niedrig", bm_menu_concealment_medium = "Mittel", bm_menu_concealment_high = "Hoch"}
	elseif language == Idstring("spanish"):key() then
		strings = {bm_menu_concealment = "Visibilidad", bm_menu_concealment_desc = "Visibilidad de las armas y armadura equipadas.", bm_menu_concealment_low = "Baja", bm_menu_concealment_medium = "Media", bm_menu_concealment_high = "Alta"}
	elseif language == Idstring("italian"):key() then
		strings = {bm_menu_concealment = "Visibilità", bm_menu_concealment_desc = "Visibilità delle armi e dell'armatura equipaggiate.", bm_menu_concealment_low = "Bassa", bm_menu_concealment_medium = "Media", bm_menu_concealment_high = "Alta"}
	elseif language == Idstring("polish"):key() then
		strings = {bm_menu_concealment = "Widoczność", bm_menu_concealment_desc = "Widoczność wyposażonej broni i pancerza.", bm_menu_concealment_low = "Niska", bm_menu_concealment_medium = "Średnia", bm_menu_concealment_high = "Wysoka"}
	end
	self:add_localized_strings(strings)
end)


-- Update 2 used these exact bm_w_*_desc keys in BlackMarketGui:update_info_text.
-- The source Lua snapshot contains the IDs but not the localization assets.
-- Prefer real localized game strings; these short recreation texts are strictly
-- fallback only when the corresponding key has been removed or is empty.
local update2_weapon_description_fallback = {
	bm_w_m4_desc = {en = "An all-purpose assault rifle with a balanced set of combat statistics and a variety of original modifications.", ru = "Универсальная штурмовая винтовка со сбалансированными игровыми характеристиками и широким выбором оригинальных модификаций."},
	bm_w_glock_17_desc = {en = "The starting semi-automatic pistol combines a large magazine with modest damage per shot.", ru = "Стартовый самозарядный пистолет с вместительным магазином и небольшим уроном за выстрел."},
	bm_w_mp9_desc = {en = "A compact secondary submachine gun with a high rate of fire.", ru = "Компактный пистолет-пулемёт для вторичного слота с высокой скорострельностью."},
	bm_w_r870_desc = {en = "A primary pump-action shotgun with strong close-range damage that falls off over distance.", ru = "Помповый дробовик для основного слота с высоким уроном вблизи, который снижается с расстоянием."},
	bm_w_glock_18c_desc = {en = "An automatic pistol trading damage per shot for very rapid fire.", ru = "Автоматический пистолет с очень высокой скорострельностью и небольшим уроном за выстрел."},
	bm_w_amcar_desc = {en = "The starting assault rifle is an accessible primary weapon with a smaller magazine.", ru = "Стартовая штурмовая винтовка для основного слота с магазином небольшой вместимости."},
	bm_w_m16_desc = {en = "An assault rifle combining a full-size magazine with a relatively fast rate of fire.", ru = "Штурмовая винтовка с вместительным магазином и сравнительно высокой скорострельностью."},
	bm_w_olympic_desc = {en = "A compact automatic weapon occupying the secondary slot.", ru = "Компактное автоматическое оружие для вторичного слота."},
	bm_w_ak74_desc = {en = "An automatic assault rifle with a standard-size magazine and a moderate rate of fire.", ru = "Автоматическая штурмовая винтовка со стандартным магазином и умеренной скорострельностью."},
	bm_w_akm_desc = {en = "An assault rifle with a slower automatic rate of fire and high damage per shot.", ru = "Штурмовая винтовка с невысокой скорострельностью и большим уроном за выстрел."},
	bm_w_akmsu_desc = {en = "A compact submachine gun for the secondary weapon slot.", ru = "Компактный пистолет-пулемёт для вторичного слота."},
	bm_w_saiga_desc = {en = "An automatic shotgun for the primary slot with rapid follow-up shots and short-range damage falloff.", ru = "Автоматический дробовик для основного слота с высокой скорострельностью и снижением урона на расстоянии."},
	bm_w_ak5_desc = {en = "An automatic assault rifle with a standard magazine and a balanced set of combat statistics.", ru = "Автоматическая штурмовая винтовка со стандартным магазином и сбалансированными игровыми характеристиками."},
	bm_w_aug_desc = {en = "An automatic assault rifle with a standard magazine and moderate rate of fire.", ru = "Автоматическая штурмовая винтовка со стандартным магазином и умеренной скорострельностью."},
	bm_w_g36_desc = {en = "An automatic assault rifle with moderate damage and a relatively fast rate of fire.", ru = "Автоматическая штурмовая винтовка с умеренным уроном и сравнительно высокой скорострельностью."},
	bm_w_p90_desc = {en = "A submachine gun with a particularly large magazine for a secondary weapon.", ru = "Пистолет-пулемёт с особенно вместительным магазином для вторичного слота."},
	bm_w_m14_desc = {en = "A semi-automatic primary rifle with strong individual shots and a small magazine.", ru = "Самозарядная винтовка для основного слота с большим уроном за выстрел и небольшим магазином."},
	bm_w_deagle_desc = {en = "A powerful semi-automatic pistol with a smaller magazine than the starting pistol.", ru = "Мощный самозарядный пистолет с магазином меньшей вместимости, чем у стартового пистолета."},
	bm_w_mp5_desc = {en = "An automatic secondary submachine gun with a moderate rate of fire and a standard magazine.", ru = "Автоматический пистолет-пулемёт для вторичного слота с умеренной скорострельностью и стандартным магазином."},
	bm_w_colt_1911_desc = {en = "A semi-automatic secondary pistol with a ten-round magazine in the classic balance.", ru = "Самозарядный пистолет для вторичного слота с десятизарядным магазином в классическом балансе."},
	bm_w_mac10_desc = {en = "A compact submachine gun with a large magazine and a very high rate of fire.", ru = "Компактный пистолет-пулемёт с вместительным магазином и очень высокой скорострельностью."},
	bm_w_serbu_desc = {en = "A compact pump-action shotgun occupying the secondary slot.", ru = "Компактный помповый дробовик для вторичного слота."},
	bm_w_huntsman_desc = {en = "A double-barrel primary shotgun with only two shots before reloading.", ru = "Двуствольный дробовик для основного слота с двумя выстрелами до перезарядки."},
	bm_w_b92fs_desc = {en = "A semi-automatic pistol with a relatively fast firing rate in the classic balance.", ru = "Самозарядный пистолет с высокой скорострельностью в классическом балансе."},
	bm_w_raging_bull_desc = {en = "A revolver with high damage per shot and six shots before reloading.", ru = "Револьвер с большим уроном за выстрел и шестью выстрелами до перезарядки."},
	bm_w_saw_desc = {en = "A utility tool for opening compatible objects on heists. It consumes saw blades rather than normal ammunition.", ru = "Инструмент для вскрытия подходящих объектов на ограблениях. Вместо обычных патронов расходует диски."},
}

local function has_weapon_description(localization, key)
	local value = localization:text(key)
	return type(value) == "string"
		and value:match("%S") ~= nil
		and value ~= key
		and value ~= "@" .. key .. ";"
		and not value:match("^%s*ERROR:")
end

Hooks:Add("LocalizationManagerPostInit", "Update2.WeaponDescriptions", function(self)
	local russian = SystemInfo:language():key() == Idstring("russian"):key()
	local missing = {}
	for key, texts in pairs(update2_weapon_description_fallback) do
		if not has_weapon_description(self, key) then
			missing[key] = russian and texts.ru or texts.en
		end
	end
	if next(missing) then
		self:add_localized_strings(missing)
	end
end)

-- Houston is the original Update 2 Hoxton identity (american). Preserve
-- the modern asset/network keys; reuse the game's localized real Hoxton
-- display name when it exists, and fall back to the historical name.
Hooks:Add("LocalizationManagerPostInit", "Update2.OriginalHoxtonName", function(self)
 local language = SystemInfo:language():key()
 local name = self:text("menu_old_hoxton")
 if language == Idstring("english"):key() then
  name = "Hoxton"
 elseif language == Idstring("russian"):key() then
  name = "Хокстон"
 elseif type(name) ~= "string" or name == "" or name == "menu_old_hoxton" or name:match("^%s*ERROR:") then
  name = "Hoxton"
 end
 self:add_localized_strings({
  menu_american = name,
  menu_hoxton = name,
  bm_msk_hoxton = name
 })
end)
