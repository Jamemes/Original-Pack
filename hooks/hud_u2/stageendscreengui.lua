-- Classic three stage-end tabs, retaining the current engine's panel and input APIs.
local padding=10
local native_init=StageEndScreenGui.init
local function classic_init(self,saferect_ws, fullrect_ws, statistics_data)
	self._safe_workspace = saferect_ws
	self._full_workspace = fullrect_ws
	self._fullscreen_panel = self._full_workspace:panel():panel({
		layer = 1
	})

	local w = self._safe_workspace:panel():w() / 2 - padding

	if managers.crime_spree:is_active() then
		w = w - padding + 1
	end

	self._panel = self._safe_workspace:panel():panel({
		layer = 6,
		w = w,
		h = self._safe_workspace:panel():h() * 0.5 - padding
	})

	self._panel:set_right(self._safe_workspace:panel():w())

	if managers.crime_spree:is_active() then
		self._panel:set_bottom(self._safe_workspace:panel():h() - (CrimeSpreeMissionsMenuComponent.get_height() + padding))
	else
		self._panel:set_bottom(self._safe_workspace:panel():h())
	end

	local continue_button = managers.menu:is_pc_controller() and "[ENTER]" or nil
	local continue_text = utf8.to_upper(managers.localization:text("menu_es_calculating_experience", {
		CONTINUE = continue_button
	}))

	if managers.crime_spree:is_active() then
		continue_text = ""
	end

	self._continue_button = self._panel:text({
		align = "right",
		h = 32,
		layer = 1,
		name = "ready_button",
		vertical = "center",
		text = continue_text,
		font_size = tweak_data.menu.pd2_large_font_size,
		font = tweak_data.menu.pd2_large_font,
		color = tweak_data.screen_colors.button_stage_3
	})

	local _, _, w, h = self._continue_button:text_rect()

	self._continue_button:set_size(w, h)
	self._continue_button:set_bottom(self._panel:h())
	self._continue_button:set_right(self._panel:w())

	self._button_not_clickable = true

	self._continue_button:set_color(tweak_data.screen_colors.item_stage_1)

	self._scroll_panel = self._panel:panel({
		name = "scroll_panel"
	})
	self._tab_panel = self._scroll_panel:panel({
		name = "tab_panel"
	})

	local big_text = self._fullscreen_panel:text({
		align = "right",
		alpha = 0.4,
		h = 90,
		name = "continue_big_text",
		vertical = "bottom",
		text = continue_text,
		font_size = tweak_data.menu.pd2_massive_font_size,
		font = tweak_data.menu.pd2_massive_font,
		color = tweak_data.screen_colors.button_stage_3
	})
	local x, y = managers.gui_data:safe_to_full_16_9(self._continue_button:world_right(), self._continue_button:world_center_y())

	big_text:set_world_right(x)
	big_text:set_world_center_y(y)
	big_text:move(13, -9)

	if MenuBackdropGUI then
		MenuBackdropGUI.animate_bg_text(self, big_text)
	end

	do
		local text = managers.menu:is_pc_controller() and "" or managers.localization:get_default_macro("BTN_BOTTOM_L")
		local color = managers.menu:is_pc_controller() and tweak_data.screen_colors.button_stage_3 or Color.white
		local prev_page = self._panel:text({
			layer = 2,
			name = "prev_page",
			vertical = "top",
			w = 0,
			y = 0,
			h = tweak_data.menu.pd2_medium_font_size,
			font_size = tweak_data.menu.pd2_medium_font_size,
			font = tweak_data.menu.pd2_medium_font,
			text = text,
			color = color
		})
		local _, _, w, h = prev_page:text_rect()

		prev_page:set_size(w, h + 10)
		prev_page:set_left(0)

		self._prev_page = prev_page

		self._scroll_panel:move(w, 0)
	end

	self._items = {}

	local item = StatsTabItem:new(self._panel, self._tab_panel, utf8.to_upper(managers.localization:text("menu_es_summary")), 1)
	item:set_stats({"stage_cash_summary"})
	table.insert(self._items,item)
	self._items[1]._panel:set_alpha(0)

	item = StatsTabItem:new(self._panel, self._tab_panel, utf8.to_upper(managers.localization:text("menu_es_stats_crew")), #self._items + 1)

	item:set_stats({
		"time_played",
		"most_downs",
		"best_accuracy",
		"best_killer",
		"best_special",
		"group_total_downed",
		"group_hit_accuracy",
		"criminals_finished"
	})
	table.insert(self._items, item)

	item = StatsTabItem:new(self._panel, self._tab_panel, utf8.to_upper(managers.localization:text("menu_es_stats_personal")), #self._items + 1)

	item:set_stats({
		"total_downed",
		"hit_accuracy",
		"total_kills",
		"total_specials_kills",
		"total_head_shots",
		"favourite_weapon",
		"civilians_killed_penalty"
	})
	table.insert(self._items, item)

	local scroll_w = self._panel:w() - self._scroll_panel:x()

	do
		local text = managers.menu:is_pc_controller() and "" or managers.localization:get_default_macro("BTN_BOTTOM_R")
		local color = managers.menu:is_pc_controller() and tweak_data.screen_colors.button_stage_3 or Color.white
		local next_page = self._panel:text({
			layer = 2,
			vertical = "top",
			w = 0,
			y = 0,
			name = "tab_text_" .. tostring(#self._items + 1),
			h = tweak_data.menu.pd2_medium_font_size,
			font_size = tweak_data.menu.pd2_medium_font_size,
			font = tweak_data.menu.pd2_medium_font,
			text = text,
			color = color
		})
		local _, _, w, h = next_page:text_rect()

		next_page:set_size(w, h + 10)
		next_page:set_right(self._panel:w())

		self._next_page = next_page
		scroll_w = scroll_w - next_page:w() - 5
	end

	local ix, iy, iw, ih = self._items[#self._items]:tab_text_shape()

	self._tab_panel:set_w(ix + iw + 5)
	self._tab_panel:set_h(ih)
	self._scroll_panel:set_w(scroll_w)
	self._scroll_panel:set_h(ih)

	if self._console_subtitle_string_id then
		self:console_subtitle_callback(self._console_subtitle_string_id)
	end

	self:select_tab(1, true)
	self._items[self._selected_item]:select()

	local box_panel = self._panel:panel()

	box_panel:set_shape(self._items[self._selected_item]._panel:shape())
	BoxGuiObject:new(box_panel, {
		sides = {
			1,
			1,
			2,
			1
		}
	})

	if statistics_data then
		self:feed_statistics(statistics_data)
	end

	self._enabled = true

	if managers.job:stage_success() then
		self._bain_debrief_t = TimerManager:game():time() + 2.5
	end

	self._reduced_to_small_font = managers.crime_spree:is_active()

	self:chk_reduce_to_small_font()
end


function StageEndScreenGui:init(...)
	local special=managers.skirmish and managers.skirmish:is_skirmish()
		or managers.crime_spree and managers.crime_spree:is_active()
	self._u2_classic_stageend_gui=not special
	if special then return native_init(self,...) end
	return classic_init(self,...)
end

-- Present the original U2 cash summary without changing MissionEndState's
-- network statistics or achievement side effects. Vehicle loot is included
-- in the legacy secured-bags row, and postponement/failure strings stay native.
local native_feed=StageEndScreenGui.feed_statistics
function StageEndScreenGui:feed_statistics(data)
	local state=game_state_machine and game_state_machine:current_state()
	local success=state and (state.is_success and state:is_success() or state._success)
	local postponed=managers.job._global and managers.job._global.next_interupt_stage
	if self._u2_classic_stageend_gui and data and data.stage_cash_summary and success and not postponed then
		local payouts=managers.money:get_payouts()
		if type(payouts)=="table" then
			local function cash(n)return managers.experience:cash_string(n or 0)end
			local function loc(id,macros)return managers.localization:text(id,macros)end
			local stage=payouts.stage_payout or 0
			local job=payouts.job_payout or 0
			local bag=(payouts.bag_payout or 0)+(payouts.vehicle_payout or 0)
			local bag_count=(managers.loot:get_secured_bonus_bags_amount() or 0)+(managers.loot:get_secured_mandatory_bags_amount() or 0)
				+(managers.loot:get_secured_bonus_bags_amount(true) or 0)+(managers.loot:get_secured_mandatory_bags_amount(true) or 0)
			local summary=job>0 and loc("victory_stage_cash_summary_name_job",{stage_cash=cash(stage),job_cash=cash(job)})
				or loc("victory_stage_cash_summary_name",{stage_cash=cash(stage)})
			if bag>0 then
				summary=summary.." "..loc("victory_stage_cash_summary_name_bags",{bag_cash=cash(bag),bag_amount=bag_count,bonus_bags=bag_count})
			end
			local crew=payouts.crew_payout or 0
			if crew>0 and state._criminals_completed then
				summary=summary.." "..loc("victory_stage_cash_summary_name_crew",{winners=tostring(state._criminals_completed),crew_cash=cash(crew)})
			end
			if (payouts.small_loot_payout or 0)>0 then
				summary=summary.." "..loc("victory_stage_cash_summary_name_loose",{loose_cash=cash(payouts.small_loot_payout)})
			end
			summary=summary.."\n\n"..loc("victory_stage_cash_summary_name_offshore",{offshore=loc("hud_offshore_account"),cash=cash(managers.money:heist_offshore())})
				.."\n"..loc("victory_stage_cash_summary_name_spending",{cash="##"..cash(managers.money:heist_spending()).."##"}).."\n"
			local local_data={}
			for k,v in pairs(data) do local_data[k]=v end
			local_data.stage_cash_summary=summary
			data=local_data
		end
	end
	return native_feed(self,data)
end
