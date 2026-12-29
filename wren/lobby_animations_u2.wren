// Register only converted raw Diesel 3.0/x64 files. The archived 32-bit
// animation streams must never be registered on modern game startup.
import "base/native" for IO, Logger
import "base/native/DB_001" for DBManager
import "base/native/Environment_001" for Environment

var names = [
    "anims/shared/special/criminal_idle_1",
    "anims/shared/special/criminal_idle_2",
    "anims/shared/special/criminal_idle_3",
    "anims/shared/special/criminal_idle_4"
]

var disabled = IO.info("%(Environment.mod_directory)/disable_lobby_animations.txt") == "file"
if (disabled) {
    Logger.log("[OriginalPack U2] Classic lobby animations disabled; using native assets")
} else {
    var allPresent = true
    for (name in names) {
        var path = "%(Environment.mod_directory)/assets/x64/%(name).animation"
        if (IO.info(path) != "file") {
            allPresent = false
            Logger.log("[OriginalPack U2] Missing converted lobby animation: %(name)")
        }
    }

    if (allPresent) {
        for (name in names) {
            var hook = DBManager.register_asset_hook(name, "animation")
            hook.plain_file = "%(Environment.mod_directory)/assets/x64/%(name).animation"
            hook.fallback = false
        }
        Logger.log("[OriginalPack U2] Registered four converted x64 lobby animation overrides")
    } else {
        // Never load legacy x32 data or a partial set on the x64 game.
        Logger.log("[OriginalPack U2] Incomplete converted animation set; using native assets")
    }
}
