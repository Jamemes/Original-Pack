-- Keep the Update 2 Options layout, but use the native SuperBLT destination
-- nodes that the loader builds (including third-party menu callbacks).
-- Both CUS and upstream SuperBLT inject these same rows via CoreMenuData.
-- Normalize parsed nodes after injection so hook ordering cannot erase or
-- duplicate the entries. Never fabricate a BLT GUI when its node is absent.
local definitions = {
	divider = {name = "blt_divider", type = "MenuItemDivider", no_text = true, size = 8},
	mods = {name = "blt_mods_new", text_id = "blt_options_menu_blt_mods",
		help_id = "blt_options_menu_blt_mods_desc", next_node = "blt_mods"},
	options = {name = "blt_options", text_id = "blt_options_menu_lua_mod_options",
		help_id = "blt_options_menu_lua_mod_options_desc", next_node = "blt_options"},
	keybinds = {name = "blt_keybinds", text_id = "blt_options_menu_keybinds",
		help_id = "blt_options_menu_keybinds_desc", next_node = "blt_keybinds",
		visible_callback = "blt_show_keybinds_item"}
}

local function kind(item)
	local p = item:parameters()
	if p.name == "blt_divider" then return "divider" end
	for _, key in ipairs({"mods", "options", "keybinds"}) do
		local def = definitions[key]
		if p.name == def.name or p.name == def.next_node or p.next_node == def.next_node
			or p.text_id == def.text_id then
			return key
		end
	end
end

local function nodes_for(manager, name)
	local menu = manager._registered_menus and manager._registered_menus[name]
	local data = menu and menu.data
	local logic_data = menu and menu.logic and menu.logic._data
	return data and data._nodes or logic_data and logic_data._nodes
end

local function remove_direct_main_rows(node)
	if not node then return end
	local rows = node:items()
	local direct = false
	for _, item in ipairs(rows) do
		local key = kind(item)
		if key and key ~= "divider" then direct = true; break end
	end
	if not direct then return end
	for i = #rows, 1, -1 do
		if kind(rows[i]) then table.remove(rows, i) end
	end
end

local function ensure_options(nodes, start_menu)
	if not nodes or not nodes.options then return end
	local node = nodes.options
	local rows = node:items()
	local desired_keys = {}
	-- Mods GUI needs the main-menu scene and is not built in the pause menu.
	if start_menu and nodes.blt_mods then desired_keys[#desired_keys + 1] = "mods" end
	if nodes.blt_options then desired_keys[#desired_keys + 1] = "options" end
	if nodes.blt_keybinds then desired_keys[#desired_keys + 1] = "keybinds" end
	if #desired_keys > 0 then table.insert(desired_keys, 1, "divider") end

	-- Keep the genuine existing BLT items where possible, including any
	-- loader-provided callback handler, localization and visibility rules.
	local captured, ordinary = {}, {}
	for _, item in ipairs(rows) do
		local key = kind(item)
		if key then
			local def = definitions[key]
			local params = item:parameters()
			local canonical = params.name == def.name
				and (key == "divider" and params.type == def.type
					or key ~= "divider" and params.next_node == def.next_node and params.text_id == def.text_id)
				and (not def.visible_callback or params.visible_callback == def.visible_callback)
			if canonical and not captured[key] then captured[key] = item end
		else
			ordinary[#ordinary + 1] = item
		end
	end

	local insert_at = #ordinary + 1
	for i, item in ipairs(ordinary) do
		local p = item:parameters()
		if p.back or p.last_item or p.name == "back" then
			insert_at = i
			break
		end
	end
	-- The classic main Options layout puts mods directly after Clear Progress;
	-- the pause menu has no Clear Progress, so anchor to the last sound row.
	local anchor = start_menu and "clear_progress" or "sound"
	for i, item in ipairs(ordinary) do
		if item:parameters().name == anchor then insert_at = i + 1; break end
	end

	-- Don't disturb a selected menu node or recreate items if already correct.
	local final, created = {}, {}
	for i = 1, insert_at - 1 do final[#final + 1] = ordinary[i] end
	for _, key in ipairs(desired_keys) do
		local item = captured[key]
		if not item then
			local raw = {_meta = "item"}
			for k, v in pairs(definitions[key]) do raw[k] = v end
			item = node:create_item(raw)
			created[item] = true
		end
		final[#final + 1] = item
	end
	for i = insert_at, #ordinary do final[#final + 1] = ordinary[i] end
	local changed = #rows ~= #final
	if not changed then
		for i, item in ipairs(final) do
			if rows[i] ~= item then changed = true; break end
		end
	end
	if not changed then return end
	-- insert_item binds native dirty/visibility callbacks. Use it ONLY for
	-- newly created items: rebinding an existing item appends duplicate
	-- callback functions in CoreMenuItem:set_callback_handler.
	for i = #rows, 1, -1 do table.remove(rows, i) end
	for i, item in ipairs(final) do
		if created[item] then node:insert_item(item, i)
		else table.insert(rows, i, item) end
	end
end

local function normalize(manager)
	local start = nodes_for(manager, "menu_main")
	if start then
		ensure_options(start, true)
		remove_direct_main_rows(start.main)
	end
	ensure_options(nodes_for(manager, "menu_pause"), false)
end

Hooks:PostHook(MenuManager, "init", "OriginalPackU2_BLTOptionsInit", normalize)
-- MenuManager:init may run other BLT or mod hooks later. Before the actual
-- menu opens, the final parsed node set is ready and can be normalized again.
Hooks:PreHook(MenuManager, "open_menu", "OriginalPackU2_BLTOptionsOpen", normalize)
