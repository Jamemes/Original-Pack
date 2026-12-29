-- Update 2 did not have these later vanilla announcement dialogs.
-- Restrict suppression to verified optional announcements; do not hide
-- blackmarket invalid/unusable warnings or dynamic mod-defined features.
local optional = {
	crimenet_heat = true,
	election_changes = true,
	crimenet_welcome = true,
	dlc_gage_pack_jobs = true,
	blackmarket_rename = true,
	join_pd2_clan = true,
	perk_deck = true,
	freed_old_hoxton = true,
	infamy_2_0 = true,
	thq_feature = true,
	short_heist = true,
	short_heists_available = true,
	new_career = true,
	safehouse_dailies = true,
	tango_weapon_unlocked = true,
	movie_theater_unlocked = true,
	cg22_event_explanation = true,
	lron_event_explanation = true,
	lrtw_event_explanation = true,
	lrth_event_explanation = true,
	lrfo_event_explanation = true,
	pda9_event_explanation = true,
	pda10_event_explanation = true
}

local native_can_announce = FeatureManager._u2_native_can_announce or FeatureManager.can_announce
FeatureManager._u2_native_can_announce = native_can_announce
function FeatureManager:can_announce(feature_id, ...)
	if optional[feature_id] then
		return false
	end

	return native_can_announce(self, feature_id, ...)
end

local native_announce = FeatureManager._u2_native_announce or FeatureManager.announce_feature
FeatureManager._u2_native_announce = native_announce
function FeatureManager:announce_feature(feature_id, ...)
	if optional[feature_id] then
		return
	end

	return native_announce(self, feature_id, ...)
end

-- This native method only polls already unlocked DLCs to display a
-- promotional item list; no grants or entitlements are performed here.
-- Do not mark notifications viewed, so profile data is left intact.
function FeatureManager:check_external_dlcs()
end
