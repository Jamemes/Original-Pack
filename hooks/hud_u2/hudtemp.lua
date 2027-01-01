-- Update 2 HUDTemp creates its carry frame at 142x56 (250.1 uses 204x56).
-- Keep that minimum, expanding left when the localized label needs more room.
-- The native carry animations, right/bottom anchors and stamina HUD remain intact.
local original_init = HUDTemp.init
local original_show = HUDTemp.show_carry_bag
local MIN_WIDTH, HEIGHT, PAD = 142, 56, 8

local function resize(self,width)
    local bag_panel=self._temp_panel:child("bag_panel")
    local box=self._bg_box
    self._bag_panel_w=width
    self._bag_panel_h=HEIGHT
    box:set_size(width,HEIGHT)
    bag_panel:set_size(width,HEIGHT)
    local bag_text=bag_panel:child("bag_text")
    bag_text:set_size(bag_panel:size())
    bag_text:set_position(0,4)
    box:child("bag_text"):set_w(width-2*PAD)
    bag_panel:set_right(self._temp_panel:w())
    bag_panel:set_bottom(self:_bag_panel_bottom())
    local throw_instruction=self._temp_panel:child("throw_instruction")
    throw_instruction:set_bottom(bag_panel:top())
    throw_instruction:set_right(bag_panel:right())
end

function HUDTemp:init(...)
    original_init(self,...)
    resize(self,MIN_WIDTH)
end

function HUDTemp:show_carry_bag(carry_id,value,...)
    local data=tweak_data.carry[carry_id]
    local label=self._bg_box:child("bag_text")
    if data and data.name_id then
        -- Measure the actual uppercase, localized two-line label with the real
        -- HUD font rather than estimating characters or hardcoding English.
        local carrying=managers.localization:text("hud_carrying")
        local name=managers.localization:text(data.name_id)
        label:set_w(math.max(MIN_WIDTH,self._temp_panel:w()))
        label:set_text(utf8.to_upper(carrying.."\n"..name))
        local _,_,text_width=label:text_rect()
        resize(self,math.max(MIN_WIDTH,math.ceil(text_width+2*PAD)))
    else
        resize(self,MIN_WIDTH)
    end
    -- Native show uses _bag_panel_w for both the opening box and final slide.
    return original_show(self,carry_id,value,...)
end
