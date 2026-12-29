-- Update 2's stealth HUD tracks suspicious/identified observers, not the
-- later telephone/call hazard indicators. Keep the current game's waypoint
-- rendering and network RPC signature; those textures and arrow math already
-- match the U2 source at commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
local DETECTED_DURATION = 5
local CALLER_KEY = "_u2_observer_event"

local function normalize_status(status)
	if status == true or status == "calling" or status == "called" or status == "call_interrupted" then
		return true
	elseif type(status) == "number" and status > 0 then
		return status
	end

	return false
end

local function sync_status(self, observer, code)
	-- The current UnitNetworkHandler still decodes 0/1/2 as clear,
	-- suspicious and detected, and dispatches through on_criminal_suspicion_progress.
	if self._is_server and alive(observer) and managers.network and managers.network:session() then
		managers.network:send_to_peers_synched("suspicion_hud", observer, code)
	end
end

local function marker_appearance(critical)
	return critical and "wp_detected" or "wp_suspicious",
		critical and tweak_data.hud.detected_color or tweak_data.hud.suspicion_color
end

local function marker_position(observer, position)
	local movement = observer:movement()
	local head = movement and movement:m_head_pos() or observer:position()
	position = position or mvector3.copy(math.UP)
	mvector3.set(position, math.UP)
	mvector3.multiply(position, 28)
	mvector3.add(position, head)

	return position
end

local function create_marker(self, observer, critical)
	local obs_key = observer:key()
	local icon_id = "susp" .. tostring(obs_key)
	local icon_name, color = marker_appearance(critical)
	local pos = marker_position(observer)

	managers.hud:add_waypoint(icon_id, {
		icon = icon_name,
		distance = false,
		position = pos,
		no_sync = true,
		present_timer = 0,
		state = "sneak_present",
		radius = 100,
		color = color,
		blend_mode = "add"
	})

	local entry = {
		u_observer = observer,
		icon_id = icon_id,
		icon_pos = pos,
		critical_icon = critical,
		persistent = critical,
		suspects = {}
	}
	self._suspicion_hud_data[obs_key] = entry
	return entry
end

local function set_marker(entry, critical)
	if entry.critical_icon == critical then
		return false
	end

	entry.critical_icon = critical
	entry.persistent = critical
	local icon_name, color = marker_appearance(critical)

	-- add_waypoint may queue an icon before the player HUD is created.
	-- Update its queued data instead of dereferencing a nonexistent GUI object.
	local hud = managers.hud
	local state = hud._hud
	local queued = state and state.stored_waypoints and state.stored_waypoints[entry.icon_id]

	if queued then
		queued.icon = icon_name
		queued.color = color
	end

	if not state or not state.waypoints or state.waypoints[entry.icon_id] then
		hud:change_waypoint_icon(entry.icon_id, icon_name)
		hud:change_waypoint_arrow_color(entry.icon_id, color)
	end

	return true
end

local function remove_marker(self, obs_key, should_sync)
	local entry = self._suspicion_hud_data[obs_key]
	if not entry then
		return
	end
	if should_sync then
		sync_status(self, entry.u_observer, 0)
	end

	-- Native cleanup also removes modern extra icon IDs if another hook had
	-- supplied one, and safely removes pending/stored waypoints.
	self:_clear_character_criminal_suspicion_data(obs_key)
end

local function display_host_state(self, entry, obs_key)
	local critical = false
	for _, suspect in pairs(entry.suspects) do
		if suspect.status == true then
			critical = true
			break
		end
	end

	if not next(entry.suspects) then
		remove_marker(self, obs_key, true)
	elseif set_marker(entry, critical) then
		sync_status(self, entry.u_observer, critical and 2 or 1)
	end
end

function GroupAIStateBase:sync_suspicion_hud(observer, status)
	if not alive(observer) or not self._ai_enabled then
		return
	end

	local obs_key = observer:key()
	local value = normalize_status(status)
	if self._stealth_hud_disabled or not value then
		remove_marker(self, obs_key, false)
		return
	end

	local critical = value == true
	local entry = self._suspicion_hud_data[obs_key]
	if not entry then
		entry = create_marker(self, observer, critical)
	else
		set_marker(entry, critical)
	end

	-- Clients follow the host's explicit clear messages. Detected markers
	-- can survive the loud transition until that five-second expiry arrives.
end

function GroupAIStateBase:on_criminal_suspicion_progress(suspect, observer, status)
	if not alive(observer) or not self._ai_enabled then
		return
	end

	-- 250.1's UnitNetworkHandler invokes this method with nil suspect.
	if not self._is_server and not suspect then
		self:sync_suspicion_hud(observer, status)
		return
	end

	local obs_key = observer:key()
	if self._stealth_hud_disabled then
		remove_marker(self, obs_key, true)
		return
	end

	local entry = self._suspicion_hud_data[obs_key]
	local value = normalize_status(status)
	if not value then
		if entry then
			if suspect then
				entry.suspects[suspect:key()] = nil
				display_host_state(self, entry, obs_key)
			else
				remove_marker(self, obs_key, true)
			end
		end
		return
	end

	if observer:brain() and observer:brain()._ignore_suspicion
		or observer:character_damage() and observer:character_damage():dead()
		or self:all_AI_criminals()[obs_key] then
		remove_marker(self, obs_key, true)
		return
	end

	-- U2 created new markers only during whisper mode and allowed a red
	-- detection marker that already existed to finish its timer afterward.
	if not entry then
		if not self._whisper_mode then
			return
		end

		entry = create_marker(self, observer, value == true)
		sync_status(self, observer, value == true and 2 or 1)
	end

	local key = suspect and suspect:key() or CALLER_KEY
	local prev = entry.suspects[key]
	-- Modern call notifications are edges without a suspect. Map them to
	-- the old single detected icon; do not keep resetting the timer for a
	-- repeatedly reported unchanged call state.
	if not prev or suspect or prev.source_status ~= status then
		entry.suspects[key] = {
			status = value,
			u_suspect = suspect,
			last_status_t = self._t,
			source_status = status
		}
	end

	display_host_state(self, entry, obs_key)
end

function GroupAIStateBase:_upd_criminal_suspicion_progress()
	if not self._ai_enabled then
		return
	end

	local t = self._t
	for obs_key, entry in pairs(self._suspicion_hud_data) do
		if not alive(entry.u_observer) or self._stealth_hud_disabled then
			remove_marker(self, obs_key, true)
		else
			if self._is_server then
				for key, suspect in pairs(entry.suspects) do
					if suspect.status == true then
						if t - suspect.last_status_t > DETECTED_DURATION then
							entry.suspects[key] = nil
						end
					elseif not self._whisper_mode then
						entry.suspects[key] = nil
					end
				end

				display_host_state(self, entry, obs_key)
			end

			if self._suspicion_hud_data[obs_key] then
				marker_position(entry.u_observer, entry.icon_pos)
			end
		end
	end
end

function GroupAIStateBase:_clear_criminal_suspicion_data()
	-- The new native loud-mode cleanup used to remove all nonpersistent
	-- modern alerts. U2 removed blue suspicion immediately but kept
	-- red/detected waypoints until their five-second lifetime expired.
	for obs_key, entry in pairs(self._suspicion_hud_data) do
		if self._stealth_hud_disabled or not entry.critical_icon then
			remove_marker(self, obs_key, true)
		end
	end
end
