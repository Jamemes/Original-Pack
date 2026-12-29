-- PAYDAY 2 Update 2 camera detection, historical baseline 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- Restore the U2 cone, notice interpolation and suspicion accumulator.
-- Maintain modern team filtering and native alarm, moving-camera, tape loop and mission lifecycle.
function SecurityCamera:_upd_acquire_new_attention_objects(t)
	local all_attention_objects = managers.groupai:state():get_AI_attention_objects_by_filter(self._SO_access_str)
	local detected_obj = self._detected_attention_objects
	local my_key = self._u_key
	local my_pos = self._pos
	local my_fwd = self._look_fwd
	for u_key, attention_info in pairs(all_attention_objects) do
		if u_key ~= my_key and not detected_obj[u_key] then
			local settings = attention_info.handler:get_attention(self._SO_access, AIAttentionObject.REACT_SUSPICIOUS, nil, self._team)
			if settings then
				local attention_pos = attention_info.handler:get_detection_m_pos()
				if self:_detection_angle_and_dis_chk(my_pos, my_fwd, attention_info.handler, settings, attention_pos) then
					local vis_ray = self._unit:raycast("ray", my_pos, attention_pos, "slot_mask", self._visibility_slotmask, "ray_type", "ai_vision")
					if not vis_ray or vis_ray.unit:key() == u_key then
						detected_obj[u_key] = self:_create_detected_attention_object_data(t, u_key, attention_info, settings)
					end
				end
			end
		end
	end
end

function SecurityCamera:_upd_detect_attention_objects(t)
	local detected_obj = self._detected_attention_objects
	local my_key = self._u_key
	local my_pos = self._pos
	local my_fwd = self._look_fwd
	local det_delay = self._detection_delay

	for u_key, attention_info in pairs(detected_obj) do
		if t < attention_info.next_verify_t then
			-- Nothing
		else
			attention_info.next_verify_t = t + (attention_info.identified and attention_info.verified and attention_info.settings.verification_interval * 1.3 or attention_info.settings.verification_interval * 0.3)

			if not attention_info.identified then
				local noticable
				local angle, dis_multiplier = self:_detection_angle_and_dis_chk(my_pos, my_fwd, attention_info.handler, attention_info.settings, attention_info.handler:get_detection_m_pos())

				if angle then
					local attention_pos = attention_info.handler:get_detection_m_pos()
					local vis_ray = self._unit:raycast("ray", my_pos, attention_pos, "slot_mask", self._visibility_slotmask, "ray_type", "ai_vision")

					if not vis_ray or vis_ray.unit:key() == u_key then
						noticable = true
					end
				end

				local delta_prog
				local dt = t - attention_info.prev_notice_chk_t

				if noticable then
					if angle == -1 then
						delta_prog = 1
					else
						local min_delay = det_delay[1]
						local max_delay = det_delay[2]
						local angle_mul_mod = 0.25 * math.min(angle / self._cone_angle, 1)
						local dis_mul_mod = 0.75 * dis_multiplier
						local notice_delay_modified = math.lerp(min_delay, max_delay, dis_mul_mod + angle_mul_mod) * (attention_info.settings.notice_delay_mul or 1)

						delta_prog = notice_delay_modified > 0 and dt / notice_delay_modified or 1
					end
				else
					delta_prog = det_delay[2] > 0 and -dt / det_delay[2] or -1
				end

				attention_info.notice_progress = attention_info.notice_progress + delta_prog

				if attention_info.notice_progress > 1 then
					attention_info.notice_progress = nil
					attention_info.prev_notice_chk_t = nil
					attention_info.identified = true
					attention_info.release_t = t + attention_info.settings.release_delay
					attention_info.identified_t = t
					noticable = true

					if attention_info.settings.reaction >= AIAttentionObject.REACT_SCARED then
						managers.groupai:state():on_criminal_suspicion_progress(attention_info.unit, self._unit, true)
					end
				elseif attention_info.notice_progress < 0 then
					self:_destroy_detected_attention_object_data(attention_info)

					noticable = false
				else
					noticable = attention_info.notice_progress
					attention_info.prev_notice_chk_t = t

					if attention_info.settings.reaction >= AIAttentionObject.REACT_SCARED then
						managers.groupai:state():on_criminal_suspicion_progress(attention_info.unit, self._unit, noticable)
					end
				end

				if noticable ~= false and attention_info.settings.notice_clbk then
					attention_info.settings.notice_clbk(self._unit, noticable)
				end
			end

			if attention_info.identified then
				attention_info.nearly_visible = nil

				local verified, vis_ray
				local attention_pos = attention_info.handler:get_detection_m_pos()
				local dis = mvector3.distance(my_pos, attention_info.m_pos)

				if dis < self._range * 1.2 then
					local detect_pos

					if attention_info.is_husk_player and attention_info.unit:anim_data().crouch then
						detect_pos = self._tmp_vec1

						mvector3.set(detect_pos, attention_info.m_pos)
						mvector3.add(detect_pos, tweak_data.player.stances.default.crouched.head.translation)
					else
						detect_pos = attention_pos
					end

					local in_FOV = self:_detection_angle_chk(my_pos, my_fwd, detect_pos, 0.8)

					if in_FOV then
						vis_ray = self._unit:raycast("ray", my_pos, detect_pos, "slot_mask", self._visibility_slotmask, "ray_type", "ai_vision")

						if not vis_ray or vis_ray.unit:key() == u_key then
							verified = true
						end
					end

					attention_info.verified = verified
				end

				attention_info.dis = dis

				if verified then
					attention_info.release_t = nil
					attention_info.verified_t = t

					mvector3.set(attention_info.verified_pos, attention_pos)

					attention_info.last_verified_pos = mvector3.copy(attention_pos)
					attention_info.verified_dis = dis
				elseif attention_info.release_t and t > attention_info.release_t then
					self:_destroy_detected_attention_object_data(attention_info)
				else
					attention_info.release_t = attention_info.release_t or t + attention_info.settings.release_delay
				end
			end
		end
	end
end

function SecurityCamera:_detection_angle_and_dis_chk(my_pos, my_fwd, handler, settings, attention_pos)
	local dis = mvector3.direction(self._tmp_vec1, my_pos, attention_pos)
	local dis_multiplier, angle_multiplier
	dis_multiplier = dis / self._range
	if dis_multiplier < 1 then
		if settings.notice_requires_FOV then
			local angle = mvector3.angle(my_fwd, self._tmp_vec1)
			local angle_max = self._cone_angle * 0.5
			angle_multiplier = angle / angle_max
			if angle_multiplier < 1 then
				return angle, dis_multiplier
			end
		else
			return 0, dis_multiplier
		end
	end
end

function SecurityCamera:_upd_suspicion(t)
	local function _exit_func(attention_data)
		attention_data.unit:movement():on_uncovered(self._unit)
		
		self:_sound_the_alarm(attention_data.unit)
	end
	
	local max_suspicion = 0
	for u_key, attention_data in pairs(self._detected_attention_objects) do
		if attention_data.identified and attention_data.reaction == AIAttentionObject.REACT_SUSPICIOUS and alive(attention_data.unit) and attention_data.unit:base() and attention_data.unit:base().suspicion_settings then
			if not attention_data.verified then
				if attention_data.last_suspicion_t then
					attention_data.last_suspicion_t = t
				end
			else
				local dis = attention_data.dis
				local susp_settings = attention_data.unit:base():suspicion_settings()
				local suspicion_range = self._suspicion_range
				local uncover_range = 0
				local max_range = self._range
				if attention_data.settings.uncover_range and dis < math.min(max_range, uncover_range * susp_settings.range_mul) then
					attention_data.unit:movement():on_suspicion(self._unit, true)
					managers.groupai:state():on_criminal_suspicion_progress(attention_data.unit, self._unit, true)
					managers.groupai:state():criminal_spotted(attention_data.unit)
					max_suspicion = 1
					_exit_func(attention_data)
				elseif suspicion_range and dis < math.min(max_range, suspicion_range * susp_settings.range_mul) then
					if attention_data.last_suspicion_t then
						local dt = t - attention_data.last_suspicion_t
						local range_max = (suspicion_range - uncover_range) * susp_settings.range_mul
						local range_min = uncover_range
						local mul = 1 - (dis - range_min) / range_max
						local progress = dt * 0.15 * mul * susp_settings.buildup_mul
						attention_data.uncover_progress = (attention_data.uncover_progress or 0) + progress
						max_suspicion = math.max(max_suspicion, attention_data.uncover_progress)
						if 1 > attention_data.uncover_progress then
							attention_data.unit:movement():on_suspicion(self._unit, attention_data.uncover_progress)
						else
							attention_data.unit:movement():on_suspicion(self._unit, true)
							managers.groupai:state():on_criminal_suspicion_progress(attention_data.unit, self._unit, true)
							managers.groupai:state():criminal_spotted(attention_data.unit)
							_exit_func(attention_data)
						end
					else
						attention_data.uncover_progress = 0
						attention_data.last_suspicion_t = t
						managers.groupai:state():on_criminal_suspicion_progress(attention_data.unit, self._unit, 0)
					end
				elseif attention_data.uncover_progress then
					if attention_data.last_suspicion_t then
						local dt = t - attention_data.last_suspicion_t
						attention_data.uncover_progress = attention_data.uncover_progress - dt
						if 0 >= attention_data.uncover_progress then
							attention_data.uncover_progress = nil
							attention_data.last_suspicion_t = nil
							attention_data.unit:movement():on_suspicion(self._unit, false)
							managers.groupai:state():on_criminal_suspicion_progress(attention_data.unit, self._unit, false)
						else
							max_suspicion = math.max(max_suspicion, attention_data.uncover_progress)
							attention_data.unit:movement():on_suspicion(self._unit, attention_data.uncover_progress)
						end
					else
						attention_data.last_suspicion_t = t
					end
				end
			end
		end
	end
	self._suspicion = 0 < max_suspicion and max_suspicion
end
