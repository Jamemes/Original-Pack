// Keep every native dialogue event. Add unique embedded U2 events to the
// original native 250.1 bank identity; Lua selects the additions only on alex_1 and rat.
import "base/native" for IO, Logger
import "base/native/DB_001" for DBManager
import "base/native/Environment_001" for Environment

var bank = "soundbanks/job_h_rat_stage1"
var file = "%(Environment.mod_directory)/assets/%(bank).bnk"
if (IO.info("%(Environment.mod_directory)/disable_rats_bain.txt") == "file") {
    Logger.log("[Original Pack U2 Bain] Disabled; native bank")
} else if (IO.info(file) == "file") {
    var hook = DBManager.register_asset_hook(bank, "bnk")
    hook.plain_file = file
    hook.fallback = false
    Logger.log("[Original Pack U2 Bain] Registered native 145 bank with 28 embedded historical recordings")
} else {
    Logger.log("[Original Pack U2 Bain] Merged bank absent; native bank")
}
