-- Update 2 in-game teammate HUD, retaining the modern panel hierarchy and RPC APIs.
-- Old geometry: two 32 px equipment rows (local), 24 px remote rows,
-- 80 px weapon panel with 13 px selection tab, uppercase name and colored callsign.
-- Keep modern assets at native resolution and waiting/mission panels intact.
if _G.IS_VR then return end

local function child(panel, name)
	return alive(panel) and panel:child(name) or nil
end

local function hide(panel)
	if alive(panel) then panel:set_visible(false) end
end

local function layout_weapon(panel, main_player, secondary)
	if not alive(panel) then return end
	local selection = child(panel, "weapon_selection")
	local tab = child(selection, "weapon_selection")
	hide(child(selection, "firemode_single"))
	hide(child(selection, "firemode_auto"))
	if not main_player then return end
	local width, selection_width = 80, 13
	local clip = child(panel, "ammo_clip")
	local total = child(panel, "ammo_total")
	local clip_width = (width - selection_width) / 2 + 4
	clip:set_w(clip_width)
	total:set_x(clip_width)
	total:set_w((width - selection_width) / 2 - 4)
	selection:set_w(selection_width)
	selection:set_x(width - selection_width)
	tab:set_w(selection_width)
	tab:set_image("guis/textures/pd2/hud_tabs", 67, secondary and 32 or 0, 13, 32)
end

local function layout_equipment(panel, icon_name, h, w, main_player)
	panel:set_size(w, h)
	local bg = panel:child("bg")
	bg:set_size(w, h)
	local icon = panel:child(icon_name)
	icon:set_size(h, h)
	icon:set_position(main_player and 0 or 4, 0)
	local amount = panel:child("amount")
	if main_player then
		amount:set_shape(-2, 2, w, h)
	else
		-- U2 creates the label before remote resizing; keep its full 48 px width.
		amount:set_size(48, 32)
		amount:set_center_y(h / 2)
		amount:set_right(w - 4)
	end
end

local function layout(self)
	local panel, player = self._panel, self._player_panel
	local main = self._main_player
	local name = panel:child("name")
	local bg = panel:child("name_bg")
	local callsign = panel:child("callsign")
	local callsign_bg = panel:child("callsign_bg")
	if main then name:set_bottom(panel:h() - 70) end
	bg:set_position(name:x(), name:y() - 1)
	bg:set_h(name:h())
	for _, icon in ipairs({callsign, callsign_bg}) do
		icon:set_position(name:x() - name:h(), name:y() + 1)
		icon:set_visible(true)
	end
	hide(child(player, "revive_panel"))
	hide(child(player, "grenades_panel"))

	local weapons = player:child("weapons_panel")
	layout_weapon(weapons:child("primary_weapon_panel"), main, false)
	layout_weapon(weapons:child("secondary_weapon_panel"), main, true)

	local deployable = player:child("deployable_equipment_panel")
	local cable = player:child("cable_ties_panel")
	local h, w = main and 32 or 24, main and 48 or 48 * 0.9
	layout_equipment(deployable, "equipment", h, w, main)
	layout_equipment(cable, "cable_ties", h, w, main)
	hide(cable:child("cable_ties"))
	hide(cable:child("amount"))
	if main then
		deployable:set_position(weapons:right() + 4, weapons:top())
		cable:set_x(deployable:x())
		cable:set_bottom(weapons:bottom())
	else
		deployable:set_x(weapons:right() - 8)
		deployable:set_bottom(weapons:bottom())
		cable:set_x(deployable:right())
		cable:set_bottom(deployable:bottom())
	end
end

-- Do not create fire-mode graphics (the selected-weapon tab remains visible).
-- Modern callers can still call these methods, including on weapon swaps.
function HUDTeammate:_create_primary_weapon_firemode() end
function HUDTeammate:_create_secondary_weapon_firemode() end
function HUDTeammate:set_weapon_firemode() end

-- Keep both grenade and revive objects alive for vanilla callbacks, but hide
-- their parents. This never disables grenade networking or alters gameplay.
local init = HUDTeammate.init
function HUDTeammate:init(...)
	init(self, ...)
	self._alt_ammo = false
	local name = self._panel:child("name")
	name:set_text(utf8.to_upper(name:text()))
	managers.hud:make_fine_text(name)
	self._panel:child("name_bg"):set_w(name:w() + 4)
	layout(self)
end

local set_name = HUDTeammate.set_name
function HUDTeammate:set_name(name)
	return set_name(self, utf8.to_upper(name))
end

-- U2 only tints the callsign dot. The native 250.1 method also tints the
-- adjacent nickname, so replace that visual operation rather than altering
-- global chat colors or floating world-space labels.
function HUDTeammate:set_callsign(id)
	local callsign = self._panel:child("callsign")
	local name = self._panel:child("name")
	local color = tweak_data.chat_colors[id] or tweak_data.chat_colors[#tweak_data.chat_colors]
	callsign:set_color(color:with_alpha(callsign:color().a))
	name:set_color(Color.white:with_alpha(name:color().a))
end

local set_state = HUDTeammate.set_state
function HUDTeammate:set_state(...)
	set_state(self, ...)
	hide(child(self._player_panel, "revive_panel"))
	hide(child(self._player_panel, "grenades_panel"))
end

-- The native grenade icon and amount updates may be called after spawning,
-- resyncing or switching state. Never permit them to revive the parent.
for _, method in ipairs({"set_grenades", "set_grenades_amount", "set_grenade_cooldown"}) do
	local native = HUDTeammate[method]
	if native then
		HUDTeammate[method] = function(self, ...)
			local result = native(self, ...)
			hide(child(self._player_panel, "grenades_panel"))
			return result
		end
	end
end

-- The separate modern waiting-for-drop-in panel has another throwable icon.
local native_waiting = HUDTeammate.set_waiting
if native_waiting then
	function HUDTeammate:set_waiting(...)
		local result = native_waiting(self, ...)
		hide(child(self._wait_panel, "throw"))
		return result
	end
end

-- Classic total includes the rounds in the current magazine. Keep modern
-- formatting for very large scripted ammo counts and optional panel parameter.
function HUDTeammate:set_alt_ammo()
	self._alt_ammo = false
end

-- U2 shows plain single quantities and hides empty equipment, not a gray "00".
-- The modern from_string API for multi-charge equipment is intentionally left intact.
function HUDTeammate:set_cable_ties_amount(amount)
	local panel = self._player_panel:child("cable_ties_panel")
	local label = panel:child("amount")
	local icon = panel:child("cable_ties")
	label:set_text(amount == -1 and "--" or tostring(amount))
	label:set_color(Color.white)
	icon:set_color(Color.white)
	label:set_visible(amount ~= 0)
	icon:set_visible(amount ~= 0)
end

function HUDTeammate:set_deployable_equipment_amount(index, data)
	local panel = self._player_panel:child("deployable_equipment_panel")
	local label = panel:child("amount")
	local icon = panel:child("equipment")
	label:set_text(tostring(data.amount))
	label:set_color(Color.white)
	icon:set_color(Color.white)
	label:set_visible(data.amount ~= 0)
	icon:set_visible(data.amount ~= 0)
end

-- Original radial meters jump directly to their new ratios and flash when
-- either health OR armor falls. Preserve modern cached data for HUD callers.
local function set_radial(self, data, field, widget)
	self[field] = data
	local meter = self._radial_health_panel:child(widget)
	local ratio = data.total > 0 and math.clamp(data.current / data.total, 0, 1) or 0
	local previous = meter:color().r
	meter:stop()
	if ratio < previous then self:_damage_taken() end
	meter:set_color(Color(1, ratio, 1, 1))
	-- Native delayed damage helpers divide by health total.
	if self._health_data.total > 0 then self:update_delayed_damage() end
end

function HUDTeammate:set_health(data)
	set_radial(self, data, "_health_data", "radial_health")
end
function HUDTeammate:set_armor(data)
	set_radial(self, data, "_armor_data", "radial_shield")
end
