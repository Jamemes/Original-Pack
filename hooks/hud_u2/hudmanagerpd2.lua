-- Fallback after HUDManagerPD2 has required NewHudStatsScreen. SuperBLT's
-- normalized source hook normally installs this first; never wrap twice.
if HUDStatsScreen and not rawget(HUDStatsScreen, "_u2_classic_tab_installed") then
	dofile(ModPath .. "hooks/hud_u2/hudstatsscreen.lua")
end
