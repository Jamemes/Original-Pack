-- Pin the existing default van material, including explicit cosmetic calls.
-- Native application preserves server authority and checks the unit sequence.
local native_apply_skin = VanSkinExt.apply_skin

function VanSkinExt:apply_skin(...)
    return native_apply_skin(self, "default")
end
