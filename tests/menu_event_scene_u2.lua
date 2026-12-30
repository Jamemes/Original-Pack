-- Native 250.1 menu entrypoint: event refresh normally removes old units
-- and spawns the currently active event's decorations.
local cleanup, spawn, kill, menu_setup = 0, 0, 0, 0
MenuSceneManager = {}
Hooks = {PostHook=function(_, c, name, id, fn)
    assert(c == MenuSceneManager and name == "_setup_bg")
end}
function MenuSceneManager:remove_event_units()
    cleanup = cleanup + 1
    for _, unit in ipairs(self._event_units or {}) do
        if not unit.dead then unit.dead = true; kill = kill + 1 end
    end
    for _, effect in ipairs(self._event_effects or {}) do
        if not effect.dead then effect.dead = true; kill = kill + 1 end
    end
    self._event_units, self._event_effects = {}, {}
end
function MenuSceneManager:setup_event_units()
    self:remove_event_units()
    spawn = spawn + 1
    self._event_units[1] = {tree = true}
end
function MenuSceneManager:_setup_bg() menu_setup = menu_setup + 1 end
local s = setmetatable({}, {__index=MenuSceneManager})
s:setup_event_units()
assert(spawn == 1 and #s._event_units == 1)
local tree = s._event_units[1]
local effect = {}; s._event_effects = {effect}
dofile("lib/managers/menu/menuscenemanager.lua")
s:_setup_bg()
s:setup_event_units()
assert(menu_setup == 1 and cleanup == 2 and kill == 2)
assert(tree.dead and effect.dead and #s._event_units == 0 and #s._event_effects == 0)
-- Repeated event refreshes never spawn a tree or access asset data.
s:setup_event_units()
assert(cleanup == 3 and spawn == 1 and kill == 2)
-- Fresh boot with no prior event tables.
local fresh = setmetatable({}, {__index=MenuSceneManager})
fresh:setup_event_units()
assert(cleanup == 4 and spawn == 1 and #fresh._event_units == 0)
print("PASS: native event refresh uses cleanup only; main menu setup retained")
