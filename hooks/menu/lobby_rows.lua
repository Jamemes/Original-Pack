-- Original Update 2 row presentation, restricted to explicitly tagged
-- edit-game-settings rows. Keep modern input, controller, option filtering,
-- callbacks, disabled-state checks, and networking untouched.
local function classic(item)
	local p = item and item.parameters and item:parameters()
	return p and p.u2_lobby_option == true
end

local function classic_choice(row_item, node, item)
	if not row_item or not row_item.choice_text then return end
	local text = row_item.choice_text
	if row_item.choice_text_clone then
		row_item.choice_panel:remove(row_item.choice_text_clone)
		row_item.choice_text_clone = nil
	end
	text:stop()
	text:set_align("center")
	text:set_left(0)
	text:set_w(row_item.choice_panel:w())
	text:set_h(row_item.choice_panel:h())
	local blue = tweak_data.screen_color_blue
	if blue and item:enabled() then
		-- U2 uses blue for both arrow states, changing only opacity when
		-- an endpoint cannot be selected (not the modern hover alpha).
		row_item.arrow_left:set_color(item:left_arrow_visible() and blue or blue:with_alpha(0.5))
		row_item.arrow_right:set_color(item:right_arrow_visible() and blue or blue:with_alpha(0.5))
		row_item.arrow_left:set_alpha(1)
		row_item.arrow_right:set_alpha(1)
		text:set_color(node.row_item_hightlight_color)
		text:set_alpha(1)
	end
end

if MenuItemMultiChoice then
	for _, method in ipairs({"setup_gui", "reload", "highlight_row_item", "fade_row_item"}) do
		local native = MenuItemMultiChoice[method]
		local is_reload = method == "reload"
		MenuItemMultiChoice[method] = function(self, first, second, ...)
			local result = native(self, first, second, ...)
			if classic(self) then
				local row, node = first, second
				if not is_reload then row, node = second, first end
				classic_choice(row, node, self)
			end
			return result
		end
	end
end

-- The modern menu_tickbox atlas contains white RGB in both the normal
-- and selected sprites, unlike the historical colored artwork assumed
-- by U2's white tint. Recreate the blue normal/highlight states locally.
local toggle = CoreMenuItemToggle and CoreMenuItemToggle.ItemToggle
if toggle and toggle._set_toggle_item_image then
	local native = toggle._set_toggle_item_image
	function toggle:_set_toggle_item_image(row_item)
		native(self, row_item)
		local blue = tweak_data.screen_color_blue
		if classic(self) and row_item and row_item.gui_icon and self:enabled() and blue then
			row_item.gui_icon:set_color(blue)
			row_item.gui_icon:set_alpha(row_item.highlighted and 1 or 0.5)
		end
	end
end

-- The two renderers share the same layout formulas in U2 and 250.1. U2's
-- row marker is centered two pixels above the row (except the Back corner).
if MenuNodeGui and MenuNodeGui._align_marker then
	local native = MenuNodeGui._align_marker
	function MenuNodeGui:_align_marker(row_item)
		native(self, row_item)
		if row_item and classic(row_item.item) and row_item.gui_panel and self._marker_data and self._marker_data.marker then
			self._marker_data.marker:set_center_y(row_item.gui_panel:center_y() - 2)
		end
	end
end
