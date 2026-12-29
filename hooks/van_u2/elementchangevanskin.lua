-- The dedicated van customization mission element bypasses VanSkinExt and
-- runs the requested cosmetic sequence directly on host and clients. Apply the
-- default sequence on compatible units while retaining native script flow.
local native_on_executed = ElementChangeVanSkin.on_executed

function ElementChangeVanSkin:on_executed(instigator)
    if not self._values.enabled or not self._values.target_skin then
        return
    end

    local skins = tweak_data.van.skins
    local requested = skins[self._values.target_skin]
    local default = skins.default
    if not requested then
        return
    elseif not default then
        -- Keep compatibility if an external mission/mod lacks native data.
        return native_on_executed(self, instigator)
    end

    -- Preserve the original mission element's DLC check, host authority,
    -- enabled flag and downstream mission links.
    if Network:is_server() then
        if requested.dlc and not managers.dlc:is_dlc_unlocked(requested.dlc) then
            return
        end
        managers.blackmarket:equip_van_skin("default")
    end

    for _, unit in pairs(self._units) do
        local damage = unit:damage()
        if damage then
            if damage:has_sequence(default.sequence_name) then
                damage:run_sequence_simple(default.sequence_name)
            elseif damage:has_sequence(requested.sequence_name) then
                -- A scripted/custom vehicle without the regular van's
                -- default material must retain its authored sequence.
                damage:run_sequence_simple(requested.sequence_name)
            end
        end
    end

    return ElementChangeVanSkin.super.on_executed(self, instigator)
end
