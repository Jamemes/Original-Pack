-- Run from mod root: lua tests/update2_ammo_pickup.lua
AmmoClip = {EVENT_IDS = {register_grenade = 16}}
local counts, client, dead, full, max_grenades, calls
local function bump(key, n) counts[key] = (counts[key] or 0) + (n or 1) end
local function reset()
    counts, client, dead, full, max_grenades, calls = {}, true, false, false, false, {}
end
managers = {
    player = {
        add_cable_ties = function() error("ammo granted cable ties") end,
        got_max_grenades = function() return max_grenades end,
        add_grenade_amount = function(_, n) bump("grenades", n) end,
        register_grenade = function(_, id) assert(id == 7); bump("registered") end,
        send_message = function(_, id) assert(id == 1); bump("message") end
    },
    blackmarket = {equipped_projectile = function() return "frag" end},
    network = {session = function() return {
        local_peer = function() return {id = function() return 7 end} end,
        send_to_peers_synched = function(_, event, _, category, id) assert(event == "sync_unit_event_id_16" and category == "pickup" and id == 16); bump("peer") end,
        send_to_host = function(_, event) assert(event == "sync_pickup"); bump("host") end
    } end},
    achievment = {award_progress = function() bump("achievement") end}
}
Message = {OnAmmoPickup = 1}
Network = {is_client = function() return client end}
tweak_data = {achievement = {pickup_sticks = {weapon_category = "shotgun", stat = "test"}}}
local function weapon(category)
    return {unit = {base = function() return {
        categories = function() return {category} end,
        add_ammo = function(_, ratio, amount)
            assert(ratio == 1)
            calls[#calls + 1] = {category, amount}
            return not full, full and 0 or 2
        end
    } end}}
end
local weapons = {[1] = weapon("assault_rifle"), [2] = weapon("shotgun")}
local unit = {
    inventory = function() return {
        available_selections = function() return weapons end,
        is_equipped = function(_, id) return id == 2 end
    } end,
    character_damage = function() return {dead = function() return dead end} end,
    sound = function() return {play = function(_, event, p, sync) assert(event == "pickup_ammo" and p == nil and sync); bump("sound") end} end
}
local function clip(fields)
    fields = fields or {}
    fields.consume = function() bump("consume") end
    fields._chk_loose_ammo_restore_health = function() bump("health") end
    fields._chk_loose_ammo_give_team = function() bump("team") end
    return setmetatable(fields, {__index = AmmoClip})
end

dofile("lib/units/pickups/ammoclip.lua")
local old_random = math.random
math.random = function() error("obsolete cable-tie roll") end
reset()
local a = clip({_ammo_box = true, _ammo_count = 8})
assert(a:_pickup(unit) and a._ammo_count == 4)
assert(calls[1][1] == "shotgun" and calls[1][2] == 8 and calls[2][2] == 6)
assert(counts.health == 1 and counts.team == 1 and counts.host == 1 and counts.sound == 1 and counts.consume == 1 and counts.message == 1)
assert(a:_pickup(unit) == nil and counts.consume == 1)
reset(); client = false
assert(clip({_ammo_box = true}):_pickup(unit))
assert(counts.host == nil and counts.message == 1)
reset()
assert(clip({_weapon_category = "shotgun"}):_pickup(unit))
assert(#calls == 1 and counts.achievement == 1 and counts.health == nil and counts.team == nil and counts.message == nil)
reset()
assert(clip({_projectile_id = "frag", _ammo_count = 2}):_pickup(unit))
assert(counts.grenades == 2 and counts.registered == 1 and counts.peer == 1 and counts.host == 1 and counts.consume == 1 and #calls == 0)
reset(); max_grenades = true
assert(not clip({_projectile_id = "frag"}):_pickup(unit) and counts.consume == nil)
reset()
assert(not clip({_projectile_id = "other"}):_pickup(unit) and counts.consume == nil)
reset(); full = true
assert(not clip({_ammo_box = true}):_pickup(unit) and counts.consume == nil and counts.message == nil)
reset(); dead = true
assert(not clip({_ammo_box = true}):_pickup(unit) and #calls == 0)
math.random = old_random
print("Update 2 ammo pickup regression passed")
