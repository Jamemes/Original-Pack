-- Keep authored group/SO names and amounts intact, but make native later-era
-- cloaker groups ordinary SWAT. Do not modify U2's authentic FBI_spoocs group,
-- which uses the FBI suit stealth MP5 and is NOT a cloaker.
dofile(ModPath .. "hooks/no_cloakers/unit_map.lua")
local replace = OriginalPackU2NoCloakerReplace
Hooks:PostHook(GroupAITweakData, "init", "OriginalPack_U2_NoCloakerGroups", function(self)
    local categories = self.unit_categories
    if not categories then return end
    local regular = categories.CS_swat_MP5
    if not regular then return end

    -- Preserve old category IDs for mission scripts, remove the special type
    -- and make the entire pool ordinary. Catch other categories using the
    -- exact known cloaker assets as well.
    for name, category in pairs(categories) do
        for faction, units in pairs(category.unit_types or {}) do
            for i, unit_name in ipairs(units) do
                units[i] = replace(unit_name)
            end
        end
        if name == "spooc" or name == "FBI_spooc" or category.special_type == "spooc"
            or category.special_type == "medic" or name == "medic_M4" or name == "medic_R870" then
            categories[name] = deep_clone(regular)
            categories[name].special_type = nil
        end
    end
    if self.special_unit_spawn_limits then self.special_unit_spawn_limits.medic = 0 end
    local visited = {}
    local function fix_entries(node)
        if type(node) ~= "table" or visited[node] then return end
        visited[node] = true
        if node.unit == "spooc" or node.unit == "FBI_spooc"
            or node.unit == "medic_M4" or node.unit == "medic_R870" then
            node.unit = "CS_swat_MP5"
            node.tactics = deep_clone(self._tactics and self._tactics.swat_rifle or {"ranged_fire", "provide_coverfire", "provide_support"})
        end
        for _, child in pairs(node) do
            if type(child) == "table" then fix_entries(child) end
        end
    end
    for _, group in pairs(self.enemy_spawn_groups or {}) do
        fix_entries(group.spawn)
    end
end)
