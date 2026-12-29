-- Update 2 kept the hostage count in the same upper-right HUD position
-- as the assault corner: hide it for the entire assault, then restore
-- it when the closing assault icon finishes. Modern 250.1 moves the
-- hostage count down instead; preserve the modern assault machinery,
-- feedback, wave panel and text modes but undo that hostage offset.

local native_init = HUDAssaultCorner.init
function HUDAssaultCorner:init(hud, full_hud, tweak_hud, ...)
    local result = native_init(self, hud, full_hud, tweak_hud, ...)
    self._u2_no_hostages = tweak_hud and tweak_hud.no_hostages
    local panel = self._hud_panel:child("hostages_panel")
    if alive(panel) then
        panel:set_y(0)
        -- U2 places the number box against the right edge and the icon
        -- immediately to its left (the modern game reverses this order).
        local box = self._hostages_bg_box
        local icon = panel:child("hostages_icon")
        if alive(box) and alive(icon) then
            box:set_right(panel:w())
            icon:set_right(box:left())
            icon:set_center_y(box:h() / 2)
        end
    end
    return result
end

function HUDAssaultCorner:_set_hostage_offseted(is_offseted)
    self._remove_hostage_offset = nil
    local hostage_panel = self._hud_panel:child("hostages_panel")
    if alive(hostage_panel) then
        hostage_panel:stop()
        hostage_panel:set_y(0)
        if is_offseted then
            hostage_panel:hide()
        end
    end

    -- The modern sync_start_assault waits for _offset_hostage to call
    -- start_assault_callback. No hostage movement is needed in U2; start
    -- immediately after hiding. Clear the flag before the wave animation
    -- so the native wave coroutine cannot start the assault a second time.
    local start_assault = is_offseted and self._start_assault_after_hostage_offset
    if start_assault then
        self._start_assault_after_hostage_offset = nil
    end

    local wave_panel = self._hud_panel:child("wave_panel")
    if alive(wave_panel) then
        wave_panel:stop()
        wave_panel:animate(callback(self, self, "_offset_hostage", is_offseted))
    end

    if start_assault then
        self:start_assault_callback()
    end

    -- False is called during the closing icon animation. Do not reveal
    -- hostages early; native _hide_icon_assaultbox calls _show_hostages
    -- when its animation actually finishes.
end

function HUDAssaultCorner:_show_hostages()
    local panel = self._hud_panel:child("hostages_panel")
    if not alive(panel) then return end
    panel:set_y(0)
    if not self._assault and not self._point_of_no_return
        and not self._casing and not self._u2_no_hostages then
        panel:show()
    else
        panel:hide()
    end
end
