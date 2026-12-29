-- Update 2 had no ventilation/manhole/hatch enemy entry animations.
-- Match only confirmed 250.1 spawn redirects, never general words in
-- editor names, unit names or arbitrary navigation/special objectives.
local blocked_redirects = {
    e_sp_down_train_roof_hatch = true,
    e_sp_clk_3m_dwn_vent = true,
    e_sp_clk_exit_vent_1_5m = true,
    e_sp_clk_3_5m_dwn_vent = true,
    e_sp_clk_3_5m_dwn_vent_var2 = true,
    e_sp_clk_up_manhole = true,
    e_sp_clk_4_5m_dwn_vent = true,
    e_sp_crawl_out_down_1m_var1 = true,
    e_sp_crawl_out_down_1m_var2 = true,
    e_sp_crawl_out_down_1m_var3 = true
}

function OriginalPackU2IsVentSpawn(element)
    local values = element and element._values
    local action = values and values.spawn_action
    -- ElementSpawnEnemyDummy:_finalize_values converts this field to
    -- an index in the current enemy_spawn animation array before use.
    if type(action) == "number" then
        local redirects = CopActionAct and CopActionAct._act_redirects
        action = redirects and redirects.enemy_spawn and redirects.enemy_spawn[action]
    end
    return blocked_redirects[action] == true
end

function OriginalPackU2FilterVentSpawnPoints(points)
    if not points then return points end
    local result
    for i, element in ipairs(points) do
        if OriginalPackU2IsVentSpawn(element) then
            if not result then
                result = {}
                for j = 1, i - 1 do result[j] = points[j] end
            end
        elseif result then
            result[#result + 1] = element
        end
    end
    -- Return the original object when no filtered spawn is present.
    return result or points
end
