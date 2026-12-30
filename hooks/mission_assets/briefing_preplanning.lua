-- A classic briefing tab that launches the native modern planning map.
-- Map textures are requested before entry, as in 250.1, and released on close.
U2PreplanningItem = U2PreplanningItem or class(MissionBriefingTabItem)

function U2PreplanningItem:is_available()
	local pp = managers.preplanning
	return pp and pp:has_current_level_preplanning()
		and not (managers.skirmish and managers.skirmish:is_skirmish())
end

function U2PreplanningItem:init(panel, index, briefing)
	U2PreplanningItem.super.init(self, panel, managers.localization:to_upper_text("menu_preplanning"), index)
	self._briefing = briefing
	self._requests = {}
	self._loading = true
	self._button = self._panel:text({
		name = "u2_preplanning_button",
		text = managers.localization:to_upper_text("menu_pp_loading"),
		font = tweak_data.menu.pd2_medium_font,
		font_size = tweak_data.menu.pd2_medium_font_size,
		color = tweak_data.screen_colors.button_stage_3,
		align = "center", vertical = "center", layer = 1
	})
	self:_layout_button()
	self:_request_map_textures()
end

function U2PreplanningItem:_layout_button()
	if not alive(self._button) then return end
	local _, _, w, h = self._button:text_rect()
	self._button:set_size(math.min(w + 20, self._panel:w()), h + 14)
	self._button:set_center(self._panel:w() / 2, self._panel:h() / 2)
end

function U2PreplanningItem:reduce_to_small_font(iteration)
	U2PreplanningItem.super.reduce_to_small_font(self, iteration)
	self:_layout_button()
	self:_layout_asset_fallback()
end

function U2PreplanningItem:_request_map_textures()
	local textures = {}
	for _, location in ipairs(managers.preplanning:current_location_data() or {}) do
		if type(location.texture) == "string" then textures[location.texture] = true end
	end
	local gui = tweak_data.preplanning.gui
	for _, texture in pairs({gui.type_icons_path, gui.category_icons_path, gui.custom_icons_path}) do
		if type(texture) == "string" then textures[texture] = true end
	end
	-- Populate every request before any callback, including synchronous cache hits.
	for texture in pairs(textures) do
		self._requests[texture] = {ready = false}
	end
	for texture, request in pairs(self._requests) do
		local entry = request
		entry.index = managers.menu_component:request_texture(texture, function()
			if not self._closed then
				entry.ready = true
				self:_update_texture_state()
			end
		end)
		if not entry.index then self._load_failed = true end
	end
	self._loading = false
	self:_update_texture_state()
end

function U2PreplanningItem:_update_texture_state()
	if self._closed or self._loading or not alive(self._button) then return end
	for _, entry in pairs(self._requests) do
		if not entry.ready then return end
	end
	if self._load_failed then return end
	self._ready = true
	local label = managers.localization:to_upper_text("menu_preplanning_enter")
	if not managers.menu:is_pc_controller() then
		label = managers.localization:get_default_macro("BTN_A") .. " " .. label
	end
	self._button:set_text(label)
	self:_layout_button()
	if alive(self._asset_button) then
		self._asset_button:set_text(label)
		self:_layout_asset_fallback()
	end
end

-- Preplanning-only stages may have zero MissionAssetsManager entries.
-- Show their real planning types and a native map entry in the classic
-- ASSETS tab too. Do not turn locations into fake legacy purchase IDs.
function U2PreplanningItem:clear_asset_fallback()
	if alive(self._asset_fallback_panel) then
		self._asset_fallback_panel:parent():remove(self._asset_fallback_panel)
	end
	self._asset_fallback_panel = nil
	self._asset_button = nil
	self._asset_preview = nil
	self._asset_tab = nil
	self._asset_highlighted = false
end

function U2PreplanningItem:show_asset_fallback(asset_tab, asset_ids)
	if #asset_ids > 0 or not self:is_available() then
		self:clear_asset_fallback()
		return
	end
	if alive(self._asset_fallback_panel) and self._asset_tab == asset_tab then return end
	self:clear_asset_fallback()
	self._asset_tab = asset_tab
	local panel = asset_tab._panel:panel({name = "u2_preplanning_assets", layer = 5})
	self._asset_fallback_panel = panel
	local pp = managers.preplanning
	local names = {}
	-- Native types are based on registered mission elements. Exclude
	-- disabled types (including the U2 grenade crate restriction).
	if pp.types_with_mission_elements and pp.get_type_name then
		for _, id in ipairs(pp:types_with_mission_elements() or {}) do
			if pp:get_tweak_data_by_type(id) and not pp:is_type_disabled(id) then
				names[#names + 1] = pp:get_type_name(id)
			end
		end
	end
	self._asset_names = names
	self._asset_preview = panel:text({
		name = "u2_preplanning_preview", text = "",
		font = tweak_data.menu.pd2_small_font_id,
		font_size = tweak_data.menu.pd2_small_font_size,
		color = tweak_data.screen_colors.text, align = "center",
		vertical = "center", wrap = true, word_wrap = true
	})
	self._asset_button = panel:text({
		name = "u2_preplanning_assets_button",
		text = self._ready and self._button:text() or managers.localization:to_upper_text("menu_pp_loading"),
		font = tweak_data.menu.pd2_medium_font,
		font_size = tweak_data.menu.pd2_medium_font_size,
		color = tweak_data.screen_colors.button_stage_3,
		align = "center", vertical = "center"
	})
	self:_layout_asset_fallback()
end

function U2PreplanningItem:_layout_asset_fallback()
	local panel, button, preview = self._asset_fallback_panel, self._asset_button, self._asset_preview
	if not alive(panel) or not alive(button) or not alive(preview) then return end
	panel:set_size(self._asset_tab._panel:w(), self._asset_tab._panel:h())
	local _, _, w, h = button:text_rect()
	button:set_size(math.min(w + 20, panel:w()), h + 14)
	button:set_center(panel:w() / 2, panel:h() * 0.8)
	local available_height = math.max(0, button:top() - 10)
	preview:set_size(math.max(0, panel:w() - 20), available_height)
	preview:set_center(panel:w() / 2, available_height / 2)
	local names = self._asset_names or {}
	local count = math.max(0, math.floor(available_height / math.max(1, tweak_data.menu.pd2_small_font_size + 3)) - 1)
	local visible_names = {}
	for i = 1, math.min(#names, count) do visible_names[i] = names[i] end
	if #names > #visible_names then visible_names[#visible_names + 1] = "..." end
	preview:set_text(table.concat(visible_names, "\n"))
end

function U2PreplanningItem:asset_fallback_selected()
	return self._asset_tab and self._asset_tab._selected and alive(self._asset_button)
end

function U2PreplanningItem:activate_asset_fallback(button, x, y)
	if self:asset_fallback_selected() and button == Idstring("0") and self._asset_button:inside(x, y) then
		self:open()
		return true
	end
	return false
end

function U2PreplanningItem:asset_fallback_mouse_moved(x, y)
	if not alive(self._asset_button) then return end
	local highlighted = self:asset_fallback_selected() and self._ready and self._asset_button:inside(x, y) or false
	if highlighted ~= self._asset_highlighted then
		self._asset_highlighted = highlighted
		self._asset_button:set_color(highlighted and tweak_data.screen_colors.button_stage_2 or tweak_data.screen_colors.button_stage_3)
		if highlighted then managers.menu_component:post_event("highlight") end
	end
end

function U2PreplanningItem:open()
	if self._closed or not self._ready or not self:is_available() then return false end
	local briefing = self._briefing
	if not briefing or not briefing._enabled then return false end
	-- Match the stock entry point and avoid starting while editing the plan.
	if briefing._ready then briefing:on_ready_pressed(false) end
	managers.menu_component:post_event("menu_enter")
	managers.menu:open_node("preplanning")
	return true
end

function U2PreplanningItem:activate_at(button, x, y)
	if self._selected and alive(self._button) and self._button:inside(x, y) and button == Idstring("0") then
		self:open()
		return true -- consume even while textures are loading; never toggle Ready
	end
	return false
end

function U2PreplanningItem:mouse_moved(x, y)
	U2PreplanningItem.super.mouse_moved(self, x, y)
	if not alive(self._button) then return end
	local highlighted = self._selected and self._ready and self._button:inside(x, y) or false
	if highlighted ~= self._highlighted_button then
		self._highlighted_button = highlighted
		self._button:set_color(highlighted and tweak_data.screen_colors.button_stage_2 or tweak_data.screen_colors.button_stage_3)
		if highlighted then managers.menu_component:post_event("highlight") end
	end
end

function U2PreplanningItem:release_textures()
	if self._closed then return end
	self._closed = true
	self:clear_asset_fallback()
	self._ready = false
	for texture, entry in pairs(self._requests or {}) do
		if entry.index then managers.menu_component:unretrieve_texture(texture, entry.index) end
	end
	self._requests = {}
end
