// Register only converted raw Diesel 3.0/x64 files. The archived 32-bit
// animation streams must never be registered on modern game startup.
// SuperBLT's BLTAbstractDataStore aborts on asynchronous completion.
// Native assets are the default. Explicit opt-in is for isolating the
// two independent custom asset groups in a controlled diagnostic only.
import "base/native" for IO, Logger
import "base/native/DB_001" for DBManager
import "base/native/Environment_001" for Environment

var names = [
    "anims/shared/special/criminal_idle_1",
    "anims/shared/special/criminal_idle_2",
    "anims/shared/special/criminal_idle_3",
    "anims/shared/special/criminal_idle_4"
]

var disabled = IO.info("%(Environment.mod_directory)/enable_lobby_animations.txt") != "file" || IO.info("%(Environment.mod_directory)/disable_lobby_animations.txt") == "file"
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

// The native 1024x512 DXT5 atlas has only its original 128x180 back
// replaced at block level. Every modern face, including the cosmetic
// card, remains identical. Use a pre-existing asset identity and register
// before menu packages load, instead of creating a late Lua DB entry.
var cardAtlas = "guis/textures/pd2/lootscreen/loot_cards"
var cardFile = "%(Environment.mod_directory)/assets/%(cardAtlas).texture"
if (IO.info("%(Environment.mod_directory)/enable_classic_cardback.txt") != "file" || IO.info("%(Environment.mod_directory)/disable_classic_cardback.txt") == "file") {
    Logger.log("[OriginalPack U2] Classic card back disabled; using native atlas")
} else if (IO.info(cardFile) == "file") {
    var cardHook = DBManager.register_asset_hook(cardAtlas, "texture")
    cardHook.plain_file = cardFile
    cardHook.fallback = false
    Logger.log("[OriginalPack U2] Registered merged native loot card atlas")
} else {
    Logger.log("[OriginalPack U2] Merged card atlas missing; using native atlas")
}
