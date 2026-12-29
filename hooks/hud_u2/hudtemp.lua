-- Update 2 HUDTemp creates its carry frame at 142x56 (250.1 uses 204x56).
-- Keep the native 250.1 carry animations, typography, labels and stamina HUD.
local original_init = HUDTemp.init

function HUDTemp:init(...)
    original_init(self, ...)

    local bag_panel = self._temp_panel:child("bag_panel")
    local box = self._bg_box
    local throw_instruction = self._temp_panel:child("throw_instruction")

    self._bag_panel_w = 142
    self._bag_panel_h = 56
    box:set_size(self._bag_panel_w, self._bag_panel_h)
    bag_panel:set_size(self._bag_panel_w, self._bag_panel_h)
    local bag_text = bag_panel:child("bag_text")
    bag_text:set_size(bag_panel:size())
    bag_text:set_position(0, 4)
    box:child("bag_text"):set_w(self._bag_panel_w)

    bag_panel:set_right(self._temp_panel:w())
    bag_panel:set_bottom(self:_bag_panel_bottom())
    throw_instruction:set_bottom(bag_panel:top())
    throw_instruction:set_right(bag_panel:right())
end
