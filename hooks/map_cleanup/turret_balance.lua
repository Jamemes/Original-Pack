-- Internal damage units: U2 rifles typically deal ~1-3 per round.
-- Native weak-spot multiplier is 100, so ~700-1600 body HP still requires
-- several precise hits rather than thousands of regular rounds. Shield HP
-- remains a separate modest magazine-scale challenge. Leave AA, player
-- sentries, enemy damage, repair rules, hit multipliers and spawns native.
local durability = {
    easy         = { 500, 16, 350, 12 },
    normal       = { 700, 22, 450, 16 },
    hard         = { 950, 30, 600, 22 },
    overkill     = {1200, 40, 800, 30 },
    overkill_145 = {1600, 55,1000, 40 },
    easy_wish    = {1800, 65,1200, 45 },
    overkill_290 = {2000, 75,1400, 50 },
    sm_wish      = {2200, 85,1600, 55 }
}
local function apply(self, difficulty)
    local h = durability[difficulty] or durability.normal
    for _, id in ipairs({"swat_van_turret_module","ceiling_turret_module","crate_turret_module"}) do
        local module = self[id]
        if module then
            local van = id == "swat_van_turret_module"
            module.HEALTH_INIT = h[van and 1 or 3]
            module.SHIELD_HEALTH_INIT = h[van and 2 or 4]
        end
    end
end
Hooks:PostHook(WeaponTweakData, "init", "OriginalPack_U2TurretDurabilityInit", function(self)
    apply(self, Global and Global.game_settings and Global.game_settings.difficulty)
end)
for difficulty in pairs(durability) do
    local id = difficulty
    local method = "_set_" .. id
    if WeaponTweakData[method] then
        Hooks:PostHook(WeaponTweakData, method, "OriginalPack_U2TurretDurability_"..id, function(self)
            apply(self, id)
        end)
    end
end
