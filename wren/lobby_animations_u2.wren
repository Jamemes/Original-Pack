// Asset hooks are registered before the game's menu resource packages load.
// The original four user-provided animation files replace their exact native
// asset IDs; no Lua-time DB mutation or forced animation reload is needed.
import "base/native" for IO, Logger
import "base/native/DB_001" for DBManager
import "base/native/Environment_001" for Environment

var names = [
    "anims/shared/special/criminal_idle_1",
    "anims/shared/special/criminal_idle_2",
    "anims/shared/special/criminal_idle_3",
    "anims/shared/special/criminal_idle_4"
]

var allPresent = true
for (name in names) {
    var path = "%(Environment.mod_directory)/assets/%(name).animation"
    if (IO.info(path) != "file") {
        allPresent = false
        Logger.log("[OriginalPack U2] Missing lobby animation: %(name)")
    }
}

if (allPresent) {
    for (name in names) {
        var hook = DBManager.register_asset_hook(name, "animation")
        hook.plain_file = "%(Environment.mod_directory)/assets/%(name).animation"
        hook.fallback = false
    }
    Logger.log("[OriginalPack U2] Registered four original lobby animation overrides")
} else {
    // Never mix a partial set of original animations with modern assets.
    Logger.log("[OriginalPack U2] Incomplete lobby animation set; using native assets")
}
