-- The classic black-screen intro had no extra spinning streaming icon.
-- Preserve native loading readiness, RPCs, narration, player spawn and fades.
local native_create = IngameWaitingForPlayersState._create_blackscreen_loading_icon
function IngameWaitingForPlayersState:_create_blackscreen_loading_icon(...)
    if _G.IS_VR or (managers.crime_spree and managers.crime_spree:is_active()) then
        return native_create(self, ...)
    end
end
