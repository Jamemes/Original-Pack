-- Native PAYDAY 2 250.1 first-menu and feature paths, pinned at
-- f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6; mocked engine services only.
local function eq(a,b,label)
	assert(a==b,(label or "value")..": "..tostring(a).." ~= "..tostring(b))
end
FeatureManager = {}
MenuManager = {}
MenuMainState = {}
TangoManager = {}
function FeatureManager:_setup()
	self._default = {}
	self._default.announcements = {}
	self._default.announcements.crimenet_heat = 3
	self._default.announcements.election_changes = 1
	self._default.announcements.crimenet_welcome = 0
	self._default.announcements.dlc_gage_pack_jobs = 1
	self._default.announcements.blackmarket_rename = 1
	self._default.announcements.join_pd2_clan = 50
	self._default.announcements.perk_deck = 3
	self._default.announcements.freed_old_hoxton = 1
	self._default.announcements.infamy_2_0 = 1
	self._default.announcements.thq_feature = 1
	self._default.announcements.crimenet_hacked = 1
	self._default.announcements.short_heist = 1
	self._default.announcements.short_heists_available = 1
	self._default.announcements.new_career = 1
	self._default.announcements.safehouse_dailies = 1
	self._default.announcements.tango_weapon_unlocked = 1
	self._default.announcements.movie_theater_unlocked = 1
	self._default.announcements.cg22_event_explanation = 1
	self._default.announcements.lron_event_explanation = 1
	self._default.announcements.lrtw_event_explanation = 1
	self._default.announcements.lrth_event_explanation = 1
	self._default.announcements.lrfo_event_explanation = 1
	self._default.announcements.pda10_event_explanation = 1
	self._default.announcements.blackmarket_invalid_unusable_new = true
	self._default.external_notifications = {
		dialog_texas_heat_drop_name = {
			"rat_oilbaron",
			"rat_ranchdiesel",
			"rat_mocow"
		},
		dialog_sbzacc_drop_name = {
			"prim_primtime",
			"prim_darkmat",
			"prim_newhorizon"
		},
		dialog_texas_heat_drop_name = {
			"trt_railhat",
			"trt_railwork",
			"trt_railroad"
		},
		dialog_texas_halloween_name = {
			"h22_deadman",
			"h22_nightwalker",
			"h22_tasslefringe",
			"h22_bloodysnarl",
			"h22_ghostly",
			"h22_tornrags",
			"h22_banshee",
			"h22_darkprince",
			"h22_devilclaws",
			"h22_devilhorn"
		}
	}

	if not Global.feature_manager then
		self:reset()
	end

	self._global = Global.feature_manager
end

function FeatureManager:reset()
	Global.feature_manager = {}
	Global.feature_manager.announcements = {}

	for id, _ in pairs(self._default.announcements) do
		Global.feature_manager.announcements[id] = 0
	end

	Global.feature_manager.announcements.crimenet_welcome = 3
	Global.feature_manager.announcements.dlc_gage_pack_jobs = 1
	Global.feature_manager.announcements.join_pd2_clan = 50
	Global.feature_manager.announcements.freed_old_hoxton = 1
	Global.feature_manager.announcements.short_heist = 1
	Global.feature_manager.announcements.short_heists_available = 1
	Global.feature_manager.announcements.new_career = 1
	Global.feature_manager.announcements.cg22_event_explanation = 1
	Global.feature_manager.announcements.lron_event_explanation = 1
	Global.feature_manager.announcements.lrtw_event_explanation = 1
	Global.feature_manager.announcements.lrth_event_explanation = 1
	Global.feature_manager.announcements.lrfo_event_explanation = 1
	Global.feature_manager.announcements.pda10_event_explanation = 1
	Global.feature_manager.announcements.blackmarket_invalid_unusable_new = true
	Global.feature_manager.announced = {}
	Global.feature_manager.external_notifications = {}
	self._global = Global.feature_manager
end

function FeatureManager:can_announce(feature_id)
	local announcement = self._global.announcements[feature_id]

	if not announcement then
		return false
	end

	if self._global.announced[feature_id] then
		return false
	end

	if type(announcement) == "boolean" and announcement == true then
		return true
	end

	if type(announcement) ~= "number" then
		self._global.announcements[feature_id] = 0

		return false
	end

	if announcement <= 0 then
		return false
	end

	return true
end

function FeatureManager:announce_feature(feature_id)
	if Global.skip_menu_dialogs then
		return
	end

	local announcement = self._global.announcements[feature_id]

	if not announcement then
		return
	end

	if self._global.announced[feature_id] then
		return
	end

	local counts_down = true

	if type(announcement) == "boolean" and announcement == true then
		counts_down = false
	else
		if type(announcement) ~= "number" then
			self._global.announcements[feature_id] = 0

			return
		end

		if announcement <= 0 then
			return
		end
	end

	local func = self[feature_id]

	if not func or not func() then
		Application:error("[FeatureManager:announce_feature] Failed announcing feature!", feature_id)
	end

	if counts_down then
		announcement = announcement - 1
		self._global.announcements[feature_id] = announcement
	end

	self._global.announced[feature_id] = true
end

function FeatureManager:new_career()
	print("FeatureManager:new_career()")
	managers.menu:show_new_player_popup()
end

function FeatureManager:check_external_dlcs()
	local announce_drops = {}
	local show_dialog = false

	for group_id, drops in pairs(self._default.external_notifications) do
		for index, drop_id in ipairs(drops) do
			if not self._global.external_notifications[drop_id] and managers.dlc:is_dlc_unlocked(drop_id) then
				self._global.external_notifications[drop_id] = true
				announce_drops[group_id] = announce_drops[group_id] or {}

				table.insert(announce_drops[group_id], drop_id)

				show_dialog = true
			end
		end
	end

	if show_dialog then
		managers.menu:show_external_items_dialog(announce_drops)
	end
end

function FeatureManager:blackmarket_invalid_unusable_new()
	print("FeatureManager:blackmarket_invalid_unusable_new()")
	managers.menu:show_new_message_dialog({
		text = "menu_blackmarket_invalid_unusable_new_desc",
		title = "menu_blackmarket_invalid_unusable_new"
	})

	return true
end

function FeatureManager:crimenet_hacked()
	print("FeatureManager:crimenet_hacked()")
	managers.crimenet:set_getting_hacked(42.16)

	return true
end

function MenuManager:show_new_player_popup(params)
	local dialog_data = {}

	dialog_data.focus_button = 1
	dialog_data.title = managers.localization:text("dialog_new_player_title")
	dialog_data.text = managers.localization:text("dialog_new_player_text")

	local ok_button = {}

	ok_button.text = managers.localization:text("dialog_ok")
	dialog_data.button_list = {
		ok_button
	}

	managers.system_menu:show(dialog_data)
end

function MenuManager:show_question_new_safehouse(params)
	local dialog_data = {}

	dialog_data.focus_button = 1
	dialog_data.title = managers.localization:text("dialog_new_safehouse_title")
	dialog_data.text = managers.localization:text("dialog_new_safehouse")

	local yes_button = {}

	yes_button.text = managers.localization:text("dialog_yes")
	yes_button.callback_func = params.yes_func

	local no_button = {}

	no_button.text = managers.localization:text("dialog_no")
	dialog_data.button_list = {
		yes_button,
		no_button
	}

	managers.system_menu:show(dialog_data)
end

function MenuManager:show_question_new_safehouse_new_player(params)
	local dialog_data = {}

	dialog_data.focus_button = 1
	dialog_data.title = "dialog_new_safehouse_title"
	dialog_data.text = "dialog_new_safehouse_new_player"
	dialog_data.texture = false

	local yes_button = {}

	yes_button.text = managers.localization:text("dialog_yes")
	yes_button.callback_func = params.yes_func

	local no_button = {}

	no_button.text = managers.localization:text("dialog_no")
	dialog_data.button_list = {
		yes_button,
		no_button
	}
	dialog_data.video = "movies/new_safehouse"

	managers.menu:show_video_message_dialog(dialog_data)
end

function TangoManager:attempt_announce_tango_weapon()
	if game_state_machine:current_state_name() == "menu_main" and managers.features:can_announce("tango_weapon_unlocked") and self:has_unlocked_arbiter() then
		managers.features:announce_feature("tango_weapon_unlocked")
	end
end

function MenuMainState:at_enter(old_state)
	managers.platform:set_playing(false)
	managers.platform:set_rich_presence_state("Idle")

	if old_state:name() ~= "freeflight" or not managers.menu:is_active() then
		managers.menu_scene:setup_camera()
		managers.menu_scene:set_scene_template("standard")

		self._sound_listener = SoundDevice:create_listener("main_menu")

		self._sound_listener:activate(true)
		managers.menu:open_menu("menu_main")
		managers.music:post_event(managers.music:jukebox_menu_track("mainmenu"))
		managers.menu_scene:post_ambience_event("menu_main_ambience")

		if Global.load_start_menu_lobby then
			if managers.network:session() and (Network:is_server() or managers.network:session():server_peer()) then
				managers.overlay_effect:play_effect({
					blend_mode = "normal",
					fade_in = 0,
					fade_out = 0.5,
					sustain = 0.5,
					color = Color.black
				})
				managers.menu:on_enter_lobby()
			else
				self:on_server_left()
			end
		elseif Global.load_crime_net then
			managers.overlay_effect:play_effect({
				blend_mode = "normal",
				fade_in = 0,
				fade_out = 0.5,
				sustain = 0.5,
				color = Color.black
			})

			if Global.game_settings.single_player then
				MenuCallbackHandler:play_single_player()
				MenuCallbackHandler:chk_dlc_content_updated()
				managers.menu:open_node("crimenet_single_player")
			else
				MenuCallbackHandler:play_online_game()
				MenuCallbackHandler:chk_dlc_content_updated()
				managers.menu:open_node("crimenet")
			end

			Global.load_crime_net = false
		elseif Global.load_start_menu then
			managers.overlay_effect:play_effect({
				blend_mode = "normal",
				fade_in = 0,
				fade_out = 0.25,
				sustain = 0.25,
				color = Color.black
			})
		end

		if _G.IS_VR then
			managers.menu:initialize_customization_gui()
		end

		managers.menu:check_vr_dlc()
	end

	if IS_PC then
		local signed_in = managers.network and managers.network.account and managers.network.account:local_signin_state()

		if not signed_in then
			self._chk_signed_in_state_t = 4
		end
	end

	if IS_PC and not Global.use_telemetry_gamesight_eula_decided then
		local function gamesight_accept_func()
			managers.user:set_setting("use_gamesight", true, true)
			_G.MenuCallbackHandler:save_settings()
		end

		local function gamesight_deny_func()
			managers.user:set_setting("use_gamesight", false, true)
			_G.MenuCallbackHandler:save_settings()
		end

		local function telemetry_accept_func()
			managers.user:set_setting("use_telemetry", true, true)
			_G.MenuCallbackHandler:save_settings()
			managers.menu:show_accept_gamesight_new({
				accept_func = gamesight_accept_func,
				deny_func = gamesight_deny_func
			})
		end

		local function telemetry_deny_func()
			managers.user:set_setting("use_telemetry", false, true)
			_G.MenuCallbackHandler:save_settings()
			managers.menu:show_accept_gamesight_new({
				accept_func = gamesight_accept_func,
				deny_func = gamesight_deny_func
			})
		end

		local function eula_accept_func()
			Global.use_telemetry_gamesight_eula_decided = true

			managers.menu:show_accept_telemetry_new({
				accept_func = telemetry_accept_func,
				deny_func = telemetry_deny_func
			})
		end

		local function eula_deny_func()
			_G.setup:quit()
		end

		managers.menu:show_accept_policy_new({
			accept_func = eula_accept_func,
			deny_func = eula_deny_func
		})
	end

	local has_invite = false

	if Global.boot_invite then
		has_invite = true

		local lobby = Global.boot_invite

		Global.boot_invite = nil

		managers.network.matchmake:join_server_with_check(lobby)
	end

	if Global.open_trial_buy then
		Global.open_trial_buy = nil

		managers.menu:open_node("trial_info")
	elseif not has_invite and not managers.network:session() then
		if managers.statistics:get_play_time() < 300 then
			managers.features:announce_feature("new_career")
		end

		managers.features:check_external_dlcs()

		if not managers.custom_safehouse:unlocked() then
			-- Nothing
		elseif (managers.experience:current_level() >= tweak_data.safehouse.level_limit or managers.experience:current_rank() > 0) and not managers.custom_safehouse:has_entered_safehouse() and Global.mission_manager.safehouse_ask_amount < 2 and not Global.skip_menu_dialogs then
			Global.mission_manager.safehouse_ask_amount = Global.mission_manager.safehouse_ask_amount + 1

			local function yes_func()
				Global.mission_manager.safehouse_ask_amount = 2

				MenuCallbackHandler:play_single_player()
				MenuCallbackHandler:start_single_player_job({
					difficulty = "normal",
					job_id = "chill"
				})
			end

			if managers.custom_safehouse:is_new_player() then
				managers.menu:show_question_new_safehouse_new_player({
					yes_func = yes_func
				})
			else
				managers.menu:show_question_new_safehouse({
					yes_func = yes_func
				})
			end
		end

		managers.tango:attempt_announce_tango_weapon()

		if managers.crime_spree:was_cleared() then
			managers.crime_spree:show_cleared_dialog()
		end

		managers.promo_unlocks:check_unlocks()
	end

	if Global.savefile_manager.backup_save_enabled then
		managers.savefile:save_progress("local_hdd")
	end

	managers.dyn_resource:set_file_streaming_chunk_size_mul(0.5, 3)
	managers.achievment:check_autounlock_achievements()

	if Global.exe_argument_level then
		MenuCallbackHandler:start_job({
			job_id = Global.exe_argument_level,
			difficulty = Global.exe_argument_difficulty
		})
	end

	managers.statistics:check_stats()
end

function FeatureManager:tango_weapon_unlocked()
	print("FeatureManager:tango_weapon_unlocked()")
	managers.tango:announce_tango_weapon()

	return true
end

local calls, dialog, video, policy, launch, feature_error, entitlements, saves, unknown = {}, 0, 0, 0, 0, 0, 0, 0, 0
local function note(s) calls[s]=(calls[s] or 0)+1 end
local function noop() end
Application = {error=function() feature_error=feature_error+1 end}
IS_PC=true
IS_STEAM=true
Color={black=0}
Network={is_server=function() return true end}
SoundDevice={create_listener=function() return {activate=noop} end}
game_state_machine={current_state_name=function() return "menu_main" end}
local features=setmetatable({}, {__index=FeatureManager})
local tango=setmetatable({has_unlocked_arbiter=function() return true end}, {__index=TangoManager})
local menu=setmetatable({is_active=function()return false end,open_menu=function() note("open_menu")end,
	show_video_message_dialog=function()video=video+1 end, show_new_message_dialog=function()dialog=dialog+1 end,
	show_external_items_dialog=function()note("external") end, show_accept_policy_new=function(_,p)
		policy=policy+1; assert(type(p.accept_func)=="function" and type(p.deny_func)=="function")
	end, on_enter_lobby=function()note("lobby")end, check_vr_dlc=function()note("vr_dlc")end}, {__index=MenuManager})
local session, invitations, new_player = nil,false,true
local function init()
	Global={
		mission_manager={safehouse_ask_amount=0},
		savefile_manager={backup_save_enabled=true},
		game_settings={single_player=false}
	}
	features:_setup()
	for id,_ in pairs(features._global.announcements) do features._global.announcements[id]=2 end
end
tweak_data={safehouse={level_limit=5},screen_colors={}}
MenuCallbackHandler={play_single_player=function()launch=launch+1 end,start_single_player_job=function()launch=launch+1 end,save_settings=function()saves=saves+1 end}
setup={quit=function()note("quit")end}
managers={
	platform={set_playing=noop,set_rich_presence_state=noop},
	menu_scene={setup_camera=noop,set_scene_template=noop,post_ambience_event=noop},
	menu=menu,
	music={post_event=noop,jukebox_menu_track=function()return "music"end},
	overlay_effect={play_effect=noop},
	network={account={local_signin_state=function()return true end},session=function()return session end,
		matchmake={join_server_with_check=function() invitations=true end}},
	features=features,
	statistics={get_play_time=function()return 0 end,check_stats=function()note("stats")end},
	custom_safehouse={unlocked=function()return true end,has_entered_safehouse=function()return false end,is_new_player=function()return new_player end},
	experience={current_level=function()return 5 end,current_rank=function()return 0 end},
	dlc={is_dlc_unlocked=function()entitlements=entitlements+1;return true end},
	tango=tango,
	crime_spree={was_cleared=function()return true end,show_cleared_dialog=function()note("spree_cleared")end},
	promo_unlocks={check_unlocks=function()note("promo_check")end},
	savefile={save_progress=function(_,slot)eq(slot,"local_hdd");saves=saves+1 end},
	dyn_resource={set_file_streaming_chunk_size_mul=noop},
	achievment={check_autounlock_achievements=function()note("achievements")end},
	localization={text=function(_,id)return id end},
	system_menu={show=function()dialog=dialog+1 end},
	crimenet={set_getting_hacked=function()note("hacked")end}
}
local state=setmetatable({}, {__index=MenuMainState})
local old_state={name=function()return "empty" end}
-- Establish baseline: actual 250.1 startup opens new player, safehouse,
-- promotional DLC, Tango and mandatory policy prompts for a fresh profile.
tango.announce_tango_weapon=function()note("tango_dialog") end
init()
state:at_enter(old_state)
eq(dialog,1,"native new player")
eq(video,1,"native new safehouse")
eq(calls.external,1,"native DLC list")
eq(calls.tango_dialog,1,"native Tango unlock")
eq(policy,1,"native mandatory policy")
eq(calls.spree_cleared,1)
eq(launch,0)
assert(entitlements>0)
-- Load production files. Verify real manifest hook paths, not dead files.
local f=assert(io.open("mod.txt","r"));local manifest=f:read("*a");f:close()
assert(manifest:find('"hook_id"%s*:%s*"lib/managers/featuremanager"%s*,%s*"script_path"%s*:%s*"hooks/menu/startup_features.lua"'))
assert(manifest:find('"hook_id"%s*:%s*"lib/managers/menumanagerdialogs"%s*,%s*"script_path"%s*:%s*"lib/managers/menumanagerdialogs.lua"'))
local native_can_announce, native_announce = FeatureManager.can_announce, FeatureManager.announce_feature
dofile("hooks/menu/startup_features.lua")
dofile("lib/managers/menumanagerdialogs.lua")
dofile("hooks/menu/startup_features.lua")
dofile("lib/managers/menumanagerdialogs.lua")
eq(FeatureManager._u2_native_can_announce,native_can_announce,"native can-announce reference preserved")
eq(FeatureManager._u2_native_announce,native_announce,"native announce reference preserved")
-- Retain actual native settings and progression routes, while later
-- feature dialogs no longer open or consume the announcement counters.
init()
calls, dialog, video, policy, launch, feature_error, entitlements, saves = {},0,0,0,0,0,0,0
state:at_enter(old_state)
eq(dialog,0,"no new player")
eq(video,0,"no new safehouse")
eq(calls.external,nil,"no DLC promo")
eq(calls.tango_dialog,nil,"no Tango popup")
eq(policy,1,"policy retained")
eq(calls.open_menu,1)
eq(calls.vr_dlc,1)
eq(calls.spree_cleared,1)
eq(calls.promo_check,1)
eq(calls.achievements,1)
eq(calls.stats,1)
eq(saves,1,"local backup")
eq(launch,0,"no auto safehouse launch")
eq(feature_error,0)
eq(entitlements,0,"notification-only check not called")
eq(features._global.announcements.new_career,2)
eq(features._global.announcements.tango_weapon_unlocked,2)
eq(next(features._global.external_notifications),nil)
eq(next(features._global.announced),nil)
-- Existing player alternate safehouse prompt is also absent.
new_player=false
state:at_enter(old_state)
eq(dialog,0,"no existing-player safehouse")
eq(video,0)
eq(launch,0)
-- A native lobby load still proceeds and keeps its menu callbacks.
session={}
Global.load_start_menu_lobby=true
state:at_enter(old_state)
eq(calls.lobby,1)
eq(calls.open_menu,3)
-- All verified modern feature IDs are suppressed regardless of caller.
local suppressed={
	"crimenet_heat","election_changes","crimenet_welcome","dlc_gage_pack_jobs","blackmarket_rename",
	"join_pd2_clan","perk_deck","freed_old_hoxton","infamy_2_0","thq_feature","short_heist",
	"short_heists_available","new_career","safehouse_dailies","tango_weapon_unlocked","movie_theater_unlocked",
	"cg22_event_explanation","lron_event_explanation","lrtw_event_explanation","lrth_event_explanation",
	"lrfo_event_explanation","pda9_event_explanation","pda10_event_explanation"
}
for _,id in ipairs(suppressed) do
	features._global.announcements[id]=2
	features[id]=function()error("unexpected feature callback: "..id)end
	eq(features:can_announce(id),false,id)
	features:announce_feature(id)
	eq(features._global.announcements[id],2)
	eq(features._global.announced[id],nil)
end
-- Real warning and other non-dialog feature behavior are left native.
eq(features:can_announce("blackmarket_invalid_unusable_new"),true)
features:announce_feature("blackmarket_invalid_unusable_new")
eq(dialog,1,"invalid item warning preserved")
eq(features:can_announce("crimenet_hacked"),true)
features:announce_feature("crimenet_hacked")
eq(calls.hacked,1)
features._global.announcements.custom_mod=1
features.custom_mod=function()unknown=unknown+1;return true end
eq(features:can_announce("custom_mod"),true)
features:announce_feature("custom_mod")
eq(unknown,1,"unknown mod-defined feature preserved")
eq(features._global.announcements.custom_mod,0)
eq(features._global.announced.custom_mod,true)
print("PASS: native first-menu startup suppresses optional features, preserves policy, lobby, entitlement and warning paths")
