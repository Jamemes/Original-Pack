-- Regression against the native PC 250.1 save/load dispatch and backup
-- callback, f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6.
SavefileManager = {
	MIN_SLOT = 0, MAX_SLOT = 99,
	SETTING_SLOT = 0, AUTO_SAVE_SLOT = 1,
	PROGRESS_SLOT = 98, BACKUP_SLOT = 98, VR_BETA_PROGRESS_SLOT = 96,
	VERSION = 5, SAVE_SYSTEM = "steam_cloud", SAVE_SYSTEM_LOCAL = "local_hdd"
}
IS_PC = true
IS_STEAM = true
Global = {savefile_manager = {}}
type_name = type
Application = {error = function(_, msg) error(msg) end}

function SavefileManager:save_setting(is_user_initiated_action)
	if self:_is_saving_setting_allowed(is_user_initiated_action) then
		self:_save(self.SETTING_SLOT, false)
	end
end

function SavefileManager:save_progress(save_system)
	if self:_is_saving_progress_allowed() then
		self:_save(self.PROGRESS_SLOT, nil, save_system)

		Global.savefile_manager.backup_save_enabled = IS_PC
	end
end

function SavefileManager:load_progress(save_system)
	self:_load(self.PROGRESS_SLOT, nil, save_system)
end

function SavefileManager:load_settings()
	self:_load(self.SETTING_SLOT)
end

function SavefileManager:clbk_result_load_backup(task_data, result_data)
	if not self:_on_task_completed(task_data) then
		return
	end

	if type_name(result_data) ~= "table" then
		Application:error("[SavefileManager] clbk_result_load_backup() - result_data isn't a table as expected:", inspect(result_data))

		return
	end

	local slot_data = result_data[self.BACKUP_SLOT]

	if not slot_data then
		return
	end

	self._backup_data = false

	if slot_data.status ~= "OK" then
		Application:error("[SavefileManager] clbk_result_load_backup() - error status:", inspect(slot_data))

		return
	end

	local cache = slot_data.data

	if not cache then
		return
	end

	local version = cache.version or 0
	local version_name = cache.version_name
	local user_id = self:_get_userid_internal()

	if IS_STEAM and cache.user_id ~= user_id then
		-- Nothing
	elseif version <= self.VERSION then
		self._backup_data = {
			save_data = slot_data
		}
	else
		local str = "Wrong version. \"" .. tostring(version) .. "\". Must be equal or lower than \"" .. tostring(self.VERSION) .. "\""

		Application:error("[SavefileManager] clbk_result_load_backup() - " .. str)
	end
end

function SavefileManager:load_vr_beta_progress(slot, save_system)
	local task_data = {
		queued_in_save_manager = true,
		task_type = self.LOAD_TASK_TYPE,
		first_slot = slot or self.VR_BETA_PROGRESS_SLOT,
		user_index = managers.user:get_platform_id()
	}

	self:_check_task_save_system(task_data, save_system)

	local load_callback_obj = callback(self, self, "clbk_result_load_vr_beta_progress")

	self:_on_task_queued(task_data)
	SaveGameManager:load(task_data, load_callback_obj)
end

function SavefileManager:clbk_result_iterate_savegame_slots(task_data, result_data)
	if not self:_on_task_completed(task_data) then
		return
	end

	self._save_slots_to_load = {}

	local found_progress_slot

	if type_name(result_data) == "table" then
		if result_data[self.SETTING_SLOT] then
			self._save_slots_to_load[self.SETTING_SLOT] = true

			self:load_settings()
		end

		if result_data[self.PROGRESS_SLOT] then
			self._save_slots_to_load[self.PROGRESS_SLOT] = true
			found_progress_slot = true

			self:load_progress()
		end
	else
		Application:error("[SavefileManager] clbk_result_iterate_savegame_slots() - result_data isn't a table as expected:", inspect(result_data))
	end

	if not found_progress_slot and self._backup_data then
		self._save_slots_to_load[self.PROGRESS_SLOT] = true

		self:_ask_load_backup("no_progress", true)
	end

	if not found_progress_slot and self._vr_progress_data then
		self._save_slots_to_load[self.PROGRESS_SLOT] = true

		self:_ask_load_vr_progress(false)
	end
end

-- Execute the real mod path registered in the manifest.
local f = assert(io.open("mod.txt", "r"))
local manifest = f:read("*a")
f:close()
assert(manifest:match('"hook_id"%s*:%s*"lib/managers/savefilemanager"%s*,%s*"script_path"%s*:%s*"lib/managers/savefilemanager.lua"'))
dofile("lib/managers/savefilemanager.lua")
local S = SavefileManager
assert(S.PROGRESS_SLOT == 90 and S.BACKUP_SLOT == 90 and S.PROGRESS_SLOT == S.BACKUP_SLOT)
assert(S.MIN_SLOT <= 90 and S.MAX_SLOT >= 90)
assert(S.SETTING_SLOT == 0 and S.AUTO_SAVE_SLOT == 1 and S.VR_BETA_PROGRESS_SLOT == 96)
local saves = {
	steam_cloud = {[98] = "vanilla", [99] = "old mod", [90] = "new mod"},
	local_hdd = {[98] = "vanilla backup", [99] = "old mod backup", [90] = "new backup", [96] = "VR beta"}
}
local calls = {}
function S:_save(slot, cache_only, save_system) saves[save_system or self.SAVE_SYSTEM][slot] = "updated"; calls[#calls+1] = {"save",slot,save_system} end
function S:_load(slot, cache_only, save_system) calls[#calls+1] = {"load",slot,save_system}; return saves[save_system or self.SAVE_SYSTEM][slot] end
function S:_is_saving_progress_allowed() return true end
function S:_is_saving_setting_allowed() return true end
function S:_on_task_completed() return true end
function S:_get_userid_internal() return "test-user" end

S:load_progress()
S:load_progress(S.SAVE_SYSTEM_LOCAL)
S:save_progress()
S:save_progress(S.SAVE_SYSTEM_LOCAL)
for i = 1, 4 do assert(calls[i][2] == 90) end
assert(calls[2][3] == "local_hdd" and calls[4][3] == "local_hdd")
assert(saves.steam_cloud[99] == "old mod" and saves.steam_cloud[98] == "vanilla")
assert(saves.local_hdd[99] == "old mod backup" and saves.local_hdd[98] == "vanilla backup")
assert(Global.savefile_manager.backup_save_enabled == true)
S:load_settings()
S:save_setting(true)
assert(calls[5][2] == 0 and calls[6][2] == 0)

-- Native backup selection must ignore other save slots even when returned
-- in the same results table, and retain the actual slot 90 backup.
local function entry(label) return {status = "OK", data = {version = 5, user_id = "test-user", label = label}} end
local result = {[98] = entry("vanilla"), [99] = entry("old"), [90] = entry("new")}
S:clbk_result_load_backup({}, result)
assert(S._backup_data.save_data.data.label == "new")
S._backup_data = nil
S:clbk_result_load_backup({}, {[98] = result[98], [99] = result[99]})
assert(S._backup_data == nil)

-- No legacy VR import; it cannot queue a save manager task or load 96.
S:load_vr_beta_progress()
assert(S._vr_progress_data == false and #calls == 6)
assert(saves.local_hdd[96] == "VR beta")

-- Native startup enumeration should queue only the selected profile.
-- In a fresh slot, even a populated 96/98/99 must not trigger migration.
function S:_ask_load_vr_progress() error("unexpected VR migration") end
function S:_ask_load_backup() self.backup_prompt = true end
S:clbk_result_iterate_savegame_slots({}, {[0]=true, [96]=true, [98]=true, [99]=true, [90]=true})
assert(calls[7][2] == 0 and calls[8][2] == 90 and #calls == 8)
assert(S._save_slots_to_load[0] and S._save_slots_to_load[90])
assert(not S._save_slots_to_load[96] and not S._save_slots_to_load[98] and not S._save_slots_to_load[99])
S:clbk_result_iterate_savegame_slots({}, {[96]=true, [98]=true, [99]=true})
assert(#calls == 8 and not S.backup_prompt and next(S._save_slots_to_load) == nil)
S:clbk_result_load_backup({}, result)
S:clbk_result_iterate_savegame_slots({}, {[96]=true, [98]=true, [99]=true})
assert(S.backup_prompt and S._save_slots_to_load[90] and #calls == 8)
print("PASS: isolated progress/backup slot 90, no 98/99 write or VR migration")
