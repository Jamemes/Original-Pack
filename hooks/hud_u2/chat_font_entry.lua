-- 0.1.60's custom dynamic font-resource loading crashed in native
-- Diesel 3 on the user's PC. Do not create/load database entries here.
-- Isolate the new bitmap payload via the game's usual mod_overrides
-- startup path; vanilla fonts are used when the test pack isn't installed.
OriginalPackU2ChatFont=OriginalPackU2ChatFont or {}
local F=OriginalPackU2ChatFont
if F._installed then return end
F._installed=true
local root=ModPath or ""
local dir="assets/mod_overrides/Original-Pack-Cyrillic-Test/fonts/"
local checked,installed=false,false
local function note(s)
    if log then log("[Original Pack U2 Cyrillic] "..s) end
end
local function exists(path,len)
    local f=io.open(path,"rb")
    if not f then return false end
    local size=f:seek("end")
    f:close()
    return size==len
end
function F.font(shadow)
    if not checked then
        checked=true
        local flag=io.open(root.."disable_chat_font_override.txt","rb")
        if flag then flag:close();note("Disabled; keeping native Cyrillic fallback");return end
        installed=exists(dir.."font_small_shadow.font",6484)
            and exists(dir.."font_small_noshadow.font",6484)
            and exists(dir.."font_small_shadow.texture",65664)
            and exists(dir.."font_small_noshadow.texture",65664)
        if installed then note("TEST_OVERRIDE_PRESENT: using the original font names at classic size")
        else note("Test override absent; using previous native Cyrillic fallback") end
    end
    if installed then
        return shadow and "fonts/font_small_shadow_mf" or "fonts/font_small_noshadow_mf"
    end
end
