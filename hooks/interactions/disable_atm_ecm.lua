-- Update 2 did not provide the ECM ATM-opening interaction. Keep the
-- definition and all other mission interactions intact for modern levels.
-- The ATM ECM marker is a separate rendered unit, not its interaction
-- contour. The Diesel hashlist identifies its g_icon and g_icon_lod1
-- meshes separately from the parent's g_icon_saw meshes.
local ATM_JAMMER = Idstring("units/payday2/props/gen_prop_bank_atm_standing/gen_prop_bank_atm_jammer")
local ATM_JAMMER_ICONS = {Idstring("g_icon"), Idstring("g_icon_lod1")}
local function hide_atm_ecm_model(interaction)
	local unit = interaction._unit
	if alive(unit) and unit:name() == ATM_JAMMER then
		-- Hide the indicator's geometry, not the separate saw icon, ATM
		-- model, or any physical device linked to this child by sequences.
		for _, object_id in ipairs(ATM_JAMMER_ICONS) do
			local object = unit:get_object(object_id)
			if object then
				object:set_visibility(false)
			end
		end
	end
end

local native_init = BaseInteractionExt.init
function BaseInteractionExt:init(unit, ...)
	native_init(self, unit, ...)
	hide_atm_ecm_model(self)
end

local function is_atm_ecm(interaction)
	return interaction.tweak_data == "requires_ecm_jammer_atm"
end

local native_can_select = BaseInteractionExt.can_select
function BaseInteractionExt:can_select(...)
	if is_atm_ecm(self) then
		return false
	end
	return native_can_select(self, ...)
end

local native_can_interact = BaseInteractionExt.can_interact
function BaseInteractionExt:can_interact(...)
	if is_atm_ecm(self) then
		return false
	end
	return native_can_interact(self, ...)
end

-- Also reject the specific synchronized completion. Doors, saw interactions
-- and the existing ATM mission/loot sequences remain unchanged.
local native_sync_interacted = UseInteractionExt.sync_interacted
function UseInteractionExt:sync_interacted(...)
	if is_atm_ecm(self) then
		return
	end
	return native_sync_interacted(self, ...)
end

-- Selection checks alone do not hide the world-space ECM icon.
-- In 250.1 BaseInteractionExt:set_active(true) registers the unit and writes
-- contour_opacity=1 even when can_select() is false. Force the disabled ATM
-- interaction inactive so native cleanup unregisters it and makes it invisible.
local native_set_active = BaseInteractionExt.set_active
function BaseInteractionExt:set_active(active, sync, ...)
	if is_atm_ecm(self) then
		active = false
	end
	local result = native_set_active(self, active, sync, ...)
	hide_atm_ecm_model(self)
	return result
end

-- Native set_tweak_data can replace the interaction while it is active,
-- including mission changes and network synchronization. Clear this one
-- interaction immediately, without disabling the underlying ATM or its saw.
local native_set_tweak_data = BaseInteractionExt.set_tweak_data
function BaseInteractionExt:set_tweak_data(id, ...)
	if id ~= "requires_ecm_jammer_atm" then
		local result = native_set_tweak_data(self, id, ...)
		hide_atm_ecm_model(self)
		return result
	end
	native_set_tweak_data(self, id, ...)
	if self._active then
		self:remove_interact()
		self:set_active(false)
	end
	hide_atm_ecm_model(self)
end

-- Keep the separate ECM interaction's icon transparent even if a sequence
-- explicitly refreshes or selects its contour. Normal ATM and door icons
-- still use the game's own material colors and opacity.
local native_set_contour = BaseInteractionExt.set_contour
function BaseInteractionExt:set_contour(color, opacity, ...)
	if is_atm_ecm(self) then
		color, opacity = "standard_color", 0
	end
	local result = native_set_contour(self, color, opacity, ...)
	hide_atm_ecm_model(self)
	return result
end

local native_update_show_interact = BaseInteractionExt.update_show_interact
function BaseInteractionExt:update_show_interact(...)
	if is_atm_ecm(self) then
		return
	end
	return native_update_show_interact(self, ...)
end
