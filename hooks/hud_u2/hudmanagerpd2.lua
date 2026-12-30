-- Fallback after HUDManagerPD2 has required NewHudStatsScreen. SuperBLT's
-- normalized source hook normally installs this first; never wrap twice.
if HUDStatsScreen and not rawget(HUDStatsScreen, "_u2_classic_tab_installed") then
	dofile(ModPath .. "hooks/hud_u2/hudstatsscreen.lua")
end

if not _G.IS_VR then
	-- Native mask-on, respawn and drop-in paths explicitly show every gear
	-- panel. Keep those paths, then hide the omitted U2 grenade widget.
	local show_player_gear = HUDManager.show_player_gear
	if show_player_gear then
		function HUDManager:show_player_gear(panel_id, ...)
			local result = show_player_gear(self, panel_id, ...)
			local teammate = self._teammate_panels and self._teammate_panels[panel_id]
			if teammate and alive(teammate._grenades_panel) then
				teammate._grenades_panel:set_visible(false)
			end
			return result
		end
	end

	-- U2's *floating world-space* human player name is NAME [LEVEL],
	-- whereas the briefing and card drop used round parentheses. Retain
	-- the native label's interactions, carried bag, action, and cheater UI.
	local add_name_label = HUDManager._add_name_label
	if add_name_label then
		function HUDManager:_add_name_label(data, ...)
			local name = data.name
			local unit = data.unit
			local peer = alive(unit) and unit:base().is_husk_player and unit:network():peer()
			local level = peer and peer:level()
			local id = add_name_label(self, data, ...)
			if not id or not peer or level == nil or not name then return id end
			for _, label in ipairs(self._hud.name_labels or {}) do
				if label.id == id and alive(label.panel) and alive(label.text) then
					data.name = name .. " [" .. tostring(level) .. "]"
					data.name_color_ranges = nil
					local text = utf8.to_upper(data.name)
					label.text:set_text(text)
					if label.text.clear_range_color then
						label.text:clear_range_color(1, utf8.len(text))
					end
					-- No infamy badge in the U2 floating label.
					local infamy = label.panel:child("infamy")
					if alive(infamy) then label.panel:remove(infamy) end
					self:align_teammate_name_label(label.panel, label.interact)
					break
				end
			end
			return id
		end
	end
end

-- Disable only the later challenge/side-job popups.
dofile(ModPath .. "hooks/challenges_u2/hud.lua")
