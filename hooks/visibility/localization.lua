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
