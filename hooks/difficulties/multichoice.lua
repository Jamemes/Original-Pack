local policy = dofile(ModPath .. "hooks/difficulties/policy.lua")
local native = MenuItemMultiChoice._show_options
local function restrict(self)
	local p = self:parameters()
	local name = p and p.name
	local cb = p and p.callback
	local is_filter = name == "difficulty_filter" or cb == "choice_difficulty_filter"
	local is_difficulty = is_filter or name == "lobby_difficulty" or cb == "choice_lobby_difficulty" or cb == "change_contract_difficulty"
	if not is_difficulty then
		for _, option in ipairs(self._all_options or {}) do
			local text_id = option:parameters().text_id
			if type(text_id) == "string" and text_id:find("menu_difficulty_", 1, true) then is_difficulty = true; break end
		end
	end
	if not is_difficulty then return end
	local filtered = {}
	for _, option in ipairs(self._all_options or {}) do
		local val=option:value()
		if policy.allowed(val) or is_filter and policy.valid_filter(val) then table.insert(filtered,option) end
	end
	return filtered
end
function MenuItemMultiChoice:_show_options(...)
	local all = self._all_options
	local filtered = restrict(self)
	if not filtered then return native(self,...) end
	self._all_options = filtered
	local result = native(self,...)
	self._all_options = all
	return result
end
