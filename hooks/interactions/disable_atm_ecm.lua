-- Update 2 did not provide the ECM ATM-opening interaction. Keep the
-- definition and all other mission interactions intact for modern levels.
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
