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
		if (is_filter and policy.valid_filter(val)) or (not is_filter and policy.allowed(val)) then table.insert(filtered,option) end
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
