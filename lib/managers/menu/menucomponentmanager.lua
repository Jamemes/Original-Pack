-- Retain the native 250.1 initializer and any existing SuperBLT
-- MenuComponentManagerInitialize wrapper. Replacing the entire init removed
-- the real ModWorkshop browser and prevented BLT from registering its Mods
-- and Download Manager components (including their close callbacks).
local original_init = MenuComponentManager.init
function MenuComponentManager:init(...)
	original_init(self, ...)

	-- The one actual Update 2 component change: the classic Skills entry
	-- uses our legacy SkillTreeGui rather than the modern skilltree screen.
	self._active_components.skilltree = {
		create = callback(self, self, "_create_skilltree_new_gui"),
		close = callback(self, self, "close_skilltree_new_gui")
	}
end

function MenuComponentManager:create_blackmarket_gui(node)
	self:close_blackmarket_gui()
	self._blackmarket_gui = BlackMarketGui:new(self._ws, self._fullscreen_ws, node)
end

function MenuComponentManager:create_skilltree_new_gui(node)
	self:close_skilltree_new_gui()
	
	self._skilltree_gui = SkillTreeGui:new(self._ws, self._fullscreen_ws, node)
	self._old_skilltree = nil
	self._new_skilltree_gui_active = true

	self:enable_skilltree_gui()
end

function MenuComponentManager:on_skill_unlocked(...)
	if self._skilltree_gui then
		self._skilltree_gui:on_skill_unlocked(...)
	end
end