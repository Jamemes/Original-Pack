-- PAYDAY 2's engine/BLT dofile may execute the chunk without forwarding
-- its return value. Read the shared global after loading, not dofile's result.
if not _G.OriginalPackUpdate2DifficultyPolicy then
	dofile(ModPath .. "hooks/difficulties/policy.lua")
end
local policy = _G.OriginalPackUpdate2DifficultyPolicy
if not policy then
	if log then log("[Original Pack U2] difficulty policy was not initialized; keeping native hook entry point") end
	return
end
local function error_sound()
	if managers.menu and managers.menu.post_event then managers.menu:post_event("menu_error") end
end
local function data_from_item(item)
	local p = item and item:parameters()
	local node = p and p.gui_node and p.gui_node.node
	return node and node:parameters().menu_component_data
end
local function valid(data)
	if not data then return false end
	local id = data.difficulty_id or data.difficulty
	return policy.allowed(id) and (not data.difficulty or policy.allowed(data.difficulty))
end
if MenuCrimeNetContractInitiator then
	local native = MenuCrimeNetContractInitiator.modify_node
	function MenuCrimeNetContractInitiator:modify_node(original_node, data, ...)
		policy.normalize(data)
		local node
		if data and data.server then
			node = policy.check_remote_lobby(native, self, original_node, data, ...)
		else
			node = native(self, original_node, data, ...)
		end
		local one_down = node and node:item("toggle_one_down")
		if one_down then one_down:set_value("off"); one_down:set_visible(false) end
		return node
	end
end
if MenuCallbackHandler then
	for _, method in ipairs({"buy_crimenet_contract", "_buy_crimenet_contract", "accept_crimenet_contract"}) do
		local native = MenuCallbackHandler[method]
		if native then
			MenuCallbackHandler[method] = function(self, item, ...)
				local data = data_from_item(item)
				if data and not valid(data) then error_sound(); return end
				return native(self, item, ...)
			end
		end
	end
	for _, method in ipairs({"choice_lobby_difficulty", "change_contract_difficulty", "is_contract_difficulty_allowed"}) do
		local native = MenuCallbackHandler[method]
		if native then
			MenuCallbackHandler[method] = function(self,item,...)
				if not policy.allowed(item:value()) then return false end
				return native(self,item,...)
			end
		end
	end
	for _, method in ipairs({"choice_difficulty_filter", "choice_difficulty_filter_xb1", "choice_difficulty_filter_ps3"}) do
		local native = MenuCallbackHandler[method]
		if native then
			MenuCallbackHandler[method] = function(self,item,...)
				-- Do not call the native callback: it persists the vanilla setting.
				if item and item.set_value then item:set_value(-1) end
				policy.clear_runtime_filter(managers.network and managers.network.matchmake)
				return false
			end
		end
	end
end

-- Keep the filter row truthful: it shows Any and is disabled, without
-- interfering with hosting difficulty or any other Crime.NET filter.
if MenuCrimeNetFiltersInitiator then
    local function disable_filter(node)
        local item = node and node:item("difficulty_filter")
        if item then
            item:set_value(-1)
            item:set_enabled(false)
        end
    end
    local modify = MenuCrimeNetFiltersInitiator.modify_node
    if modify then function MenuCrimeNetFiltersInitiator:modify_node(node,...)
        policy.clear_runtime_filter(managers.network and managers.network.matchmake)
        local result=modify(self,node,...)
        disable_filter(result or node)
        return result
    end end
    local update = MenuCrimeNetFiltersInitiator.update_node
    if update then function MenuCrimeNetFiltersInitiator:update_node(node,...)
        local result=update(self,node,...)
        disable_filter(node)
        return result
    end end
end

if MenuManager and MenuManager.refresh_level_select then
	local native=MenuManager.refresh_level_select
	function MenuManager.refresh_level_select(node,...)
		local gs=Global.game_settings
		if gs and not policy.allowed(gs.difficulty) then gs.difficulty=tweak_data:index_to_difficulty(policy.selection(gs.difficulty)) end
		local result=native(node,...)
		if gs and not policy.allowed(gs.difficulty) then
			gs.difficulty=tweak_data:index_to_difficulty(policy.selection(gs.difficulty))
			local item=node:item("lobby_difficulty")
			if item then item:set_value(gs.difficulty) end
		end
		return result
	end
end
if MenuCallbackHandler and MenuCallbackHandler.start_smart_matchmaking then
	local native=MenuCallbackHandler.start_smart_matchmaking
	function MenuCallbackHandler:start_smart_matchmaking(item,...)
		if item:name()=="quick_join" and #managers.crimenet:get_jobs_by_player_stars()==0 then
			error_sound()
			return
		end
		return native(self,item,...)
	end
end
