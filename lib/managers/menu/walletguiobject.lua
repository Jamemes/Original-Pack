WalletGuiObject = WalletGuiObject or class()

function WalletGuiObject.set_wallet(panel, layer)
	WalletGuiObject.remove_wallet()
	Global.wallet_panel = panel:panel({
		name = "WalletGuiObject",
		layer = layer or 0
	})
	local money_icon = Global.wallet_panel:bitmap({
		name = "wallet_money_icon",
		texture = "guis/textures/pd2/shared_wallet_symbol"
	})
	local level_icon = Global.wallet_panel:bitmap({
		name = "wallet_level_icon",
		texture = "guis/textures/pd2/shared_level_symbol"
	})
	local skillpoint_icon = Global.wallet_panel:bitmap({
		name = "wallet_skillpoint_icon",
		texture = "guis/textures/pd2/shared_skillpoint_symbol"
	})
	local money_text = Global.wallet_panel:text({
		name = "wallet_money_text",
		text = managers.money:total_string_no_currency(),
		font_size = tweak_data.menu.pd2_small_font_size,
		font = tweak_data.menu.pd2_small_font,
		color = tweak_data.screen_colors.text
	})
	local level_text = Global.wallet_panel:text({
		name = "wallet_level_text",
		text = tostring(managers.experience:current_level()),
		font_size = tweak_data.menu.pd2_small_font_size,
		font = tweak_data.menu.pd2_small_font,
		color = tweak_data.screen_colors.text
	})
	local skillpoint_text = Global.wallet_panel:text({
		name = "wallet_skillpoint_text",
		text = tostring(managers.skilltree:points()),
		font_size = tweak_data.menu.pd2_small_font_size,
		font = tweak_data.menu.pd2_small_font,
		color = tweak_data.screen_colors.text
	})
	money_icon:set_leftbottom(2, Global.wallet_panel:h() - 2)
	level_icon:set_leftbottom(2, money_icon:top() - 2)
	skillpoint_icon:set_leftbottom(2, level_icon:top() - 2)
	local mw, mh = WalletGuiObject.make_fine_text(money_text)
	local lw, lh = WalletGuiObject.make_fine_text(level_text)
	local sw, sh = WalletGuiObject.make_fine_text(skillpoint_text)
	money_text:set_left(money_icon:right() + 2)
	money_text:set_center_y(money_icon:center_y())
	money_text:set_y(math.round(money_text:y()))
	level_text:set_left(level_icon:right() + 2)
	level_text:set_center_y(level_icon:center_y())
	level_text:set_y(math.round(level_text:y()))
	skillpoint_text:set_left(skillpoint_icon:right() + 2)
	skillpoint_text:set_center_y(skillpoint_icon:center_y())
	skillpoint_text:set_y(math.round(skillpoint_text:y()))
	local max_w = math.max(mw, lw, sw)
	local bg_blur = Global.wallet_panel:bitmap({
		name = "bg_blur",
		texture = "guis/textures/test_blur_df",
		w = 0,
		h = 0,
		render_template = "VertexColorTexturedBlur3D",
		layer = -1
	})
	bg_blur:set_leftbottom(money_icon:leftbottom())
	bg_blur:set_w(max_w + money_icon:w() + 2)
	bg_blur:set_h(Global.wallet_panel:h() - skillpoint_icon:top())
	WalletGuiObject.set_object_visible("wallet_skillpoint_icon", 0 < managers.skilltree:points())
	WalletGuiObject.set_object_visible("wallet_skillpoint_text", 0 < managers.skilltree:points())
end

-- Update 2 intentionally has no Continental Coins wallet objects.
-- The native 250.1 endscreen also calls hide_wallet, set_objects_visible and
-- refresh_blur; all those entry points must support the original three rows.
local wallet_rows = {
	{"wallet_money_icon", "wallet_money_text"},
	{"wallet_level_icon", "wallet_level_text"},
	{"wallet_skillpoint_icon", "wallet_skillpoint_text"}
}
local omitted = {wallet_coins_icon = true, wallet_coins_text = true}

local function wallet_child(name)
	local panel = Global.wallet_panel
	if not alive(panel) then
		return nil
	end

	local child = panel:child(name)
	return alive(child) and child or nil
end

-- The chat is a separate safe workspace and may have been constructed before
-- this wallet. Reposition it when rows appear/disappear, move, or are removed.
local function refresh_menu_chat_position()
	local component = managers and managers.menu_component
	local chat = component and component._game_chat_gui
	if chat and chat._u2_reposition_for_wallet then
		chat:_u2_reposition_for_wallet()
	end
end

function WalletGuiObject.refresh_blur()
	local panel = Global.wallet_panel
	local blur = wallet_child("bg_blur")
	if not blur then
		return
	end

	local left = 2
	local bottom = panel:h() - 2
	local money_icon = wallet_child("wallet_money_icon")
	if money_icon then
		left, bottom = money_icon:leftbottom()
	end

	local top, right = bottom, left
	for _, row in ipairs(wallet_rows) do
		for _, name in ipairs(row) do
			local object = wallet_child(name)
			if object and object:visible() then
				top = math.min(top, object:top())
				right = math.max(right, object:right())
			end
		end
	end

	blur:set_leftbottom(left, bottom)
	blur:set_w(right > left and right - left + 2 or 0)
	blur:set_h(math.max(0, bottom - top))
	refresh_menu_chat_position()
end

function WalletGuiObject.refresh()
	if not alive(Global.wallet_panel) then
		return
	end

	local values = {
		managers.money:total_string_no_currency(),
		tostring(managers.experience:current_level()),
		tostring(managers.skilltree:points())
	}

	for i, row in ipairs(wallet_rows) do
		local icon, label = wallet_child(row[1]), wallet_child(row[2])
		if icon and label then
			label:set_text(values[i])
			WalletGuiObject.make_fine_text(label)
			label:set_left(icon:right() + 2)
			label:set_center_y(icon:center_y())
			label:set_y(math.round(label:y()))
		end
	end

	WalletGuiObject.refresh_blur()
end

function WalletGuiObject.set_objects_visible(objects, visible)
	if not alive(Global.wallet_panel) then
		return
	end

	for _, name in ipairs(objects or {}) do
		local object = wallet_child(name)
		if object then
			-- Continental Coins were not part of the U2 wallet.
			object:set_visible(not omitted[name] and visible or false)
		end
	end

	WalletGuiObject.refresh_blur()
end

function WalletGuiObject.set_object_visible(object, visible)
	WalletGuiObject.set_objects_visible({object}, visible)
end

function WalletGuiObject.hide_wallet()
	if not alive(Global.wallet_panel) then
		return
	end

	local names = {"wallet_coins_icon", "wallet_coins_text"}
	for _, row in ipairs(wallet_rows) do
		names[#names + 1] = row[1]
		names[#names + 1] = row[2]
	end
	WalletGuiObject.set_objects_visible(names, false)
end

-- Do not stack wrappers on reload. refresh_blur is overridden above,
-- so its position notification is called directly at the end.
if not WalletGuiObject._u2_wallet_layout_hooks then
	WalletGuiObject._u2_wallet_layout_hooks = true
	for _, name in ipairs({"move_wallet", "set_wallet_pos", "remove_wallet", "close_wallet"}) do
		local native = WalletGuiObject[name]
		if native then
			WalletGuiObject[name] = function(...)
				local result = native(...)
				refresh_menu_chat_position()
				return result
			end
		end
	end
end
