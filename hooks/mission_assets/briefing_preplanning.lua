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
	self._ready = false
	for texture, entry in pairs(self._requests or {}) do
		if entry.index then managers.menu_component:unretrieve_texture(texture, entry.index) end
	end
	self._requests = {}
end
