-- Isolated PC profile. 90 was not assigned to any fixed slot in the
-- documented public-overhaul audit (README.md). Keep the same slot for
-- Steam cloud progress and the native local backup, never copy old slot 99.
SavefileManager.PROGRESS_SLOT = 90
SavefileManager.BACKUP_SLOT = 90

-- The modern game automatically probes the old VR-beta profile (slot 96)
-- during startup and can offer to import it into an empty progress slot.
-- The Update 2 profile must not import unrelated vanilla/VR progress.
-- Leave the original file and slot constant untouched.
function SavefileManager:load_vr_beta_progress()
	self._vr_progress_data = false
end
