-- Retain native and SuperBLT initialization. Do not alias skilltree and
-- skilltree_new to the same close callback: set_active_components closes
-- inactive registrations after creating the selected one.
local original_init = MenuComponentManager.init
function MenuComponentManager:init(...)
	original_init(self, ...)
	if self._crimenet_sidebar_gui then
		self:close_crimenet_sidebar_gui()
	end
	self._active_components.crimenet_sidebar = nil
end

function MenuComponentManager:create_blackmarket_gui(node)
	self:close_blackmarket_gui()
	self._blackmarket_gui = BlackMarketGui:new(self._ws, self._fullscreen_ws, node)
end

-- Preserve the native distinct lifecycle flags for both node names.
-- Both routes use the classic GUI, while an inactive route's close
-- callback cannot destroy the active route's newly-created interface.
local function create_classic_skilltree(self, node, old_route)
	self:close_skilltree_gui()
	self:close_skilltree_new_gui()
	self._skilltree_gui = SkillTreeGui:new(self._ws, self._fullscreen_ws, node)
	self._old_skilltree_gui_active = old_route and true or nil
	self._new_skilltree_gui_active = not old_route and true or nil
	self:enable_skilltree_gui()
end

function MenuComponentManager:create_skilltree_gui(node)
	create_classic_skilltree(self, node, true)
end

function MenuComponentManager:create_skilltree_new_gui(node)
	create_classic_skilltree(self, node, false)
end

function MenuComponentManager:on_skill_unlocked(...)
	if self._skilltree_gui then
		self._skilltree_gui:on_skill_unlocked(...)
	end
end

-- Recheck after all components have been created/closed and when the native
-- safe workspace has been relaid out for another resolution.
if not MenuComponentManager._u2_wallet_layout_hooks then
	MenuComponentManager._u2_wallet_layout_hooks = true
	for _, name in ipairs({"set_active_components", "resolution_changed"}) do
		local native = MenuComponentManager[name]
		if native then
			MenuComponentManager[name] = function(self, ...)
				local result = native(self, ...)
				local chat = self._game_chat_gui
				if chat and chat._u2_reposition_for_wallet then
					chat:_u2_reposition_for_wallet()
				end
				return result
			end
		end
	end
end
