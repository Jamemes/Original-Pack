-- Apply the two original transforms even when the full continent falls back
-- to the current game. Reuse the existing unit and all its mission links.
local W = WorldDefinition
if not W or not W.make_unit or W._op_u2_atms then return end
W._op_u2_atms = true
local native = W.make_unit
local locations = {
    [100537] = {527, -1853, 25.000099182128906, 90},
    [102097] = {650, -4184, 25, -90}
}
local function locate(data)
    if locations[data.unit_id] then return locations[data.unit_id] end
    local p = data.position
    if p then
        for _,v in pairs(locations) do
            if (p.x-v[1])^2 + (p.y-v[2])^2 + (p.z-v[3])^2 < 350^2 then return v end
        end
    end
end
function W:make_unit(data, offset, ...)
    if data and type(data.name) == "string" and data.name:find("/gen_prop_bank_atm_standing",1,true)
        and self._op_u2_id~="four_stores" and not Application:editor() and self:world_dir() == "levels/narratives/vlad/four_stores/" then
        local suffix = data.name:match("/gen_prop_bank_atm_standing([^/]*)$")
        local target = (suffix == "" or suffix == "_v2" or suffix == "_v3" or suffix == "_spawn") and locate(data)
        if target then
            local copy = {}
            for k,v in pairs(data) do copy[k] = v end
            copy.position = Vector3(target[1],target[2],target[3])
            copy.rotation = Rotation(target[4],0,0)
            data = copy
            if log then log("[Original Pack U2] Four Stores ATM "..tostring(data.unit_id).." yaw "..target[4]) end
        end
    end
    return native(self, data, offset, ...)
end
