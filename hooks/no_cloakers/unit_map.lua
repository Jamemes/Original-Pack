-- Known 250.1 cloaker assets. Use existing faction SWAT models (the
-- baseline American target is the original U2 CS_swat_MP5 unit).
local paths = {
    ["units/payday2/characters/ene_spook_1/ene_spook_1"] = "units/payday2/characters/ene_swat_1/ene_swat_1",
    ["units/pd2_dlc_gitgud/characters/ene_zeal_cloaker/ene_zeal_cloaker"] = "units/payday2/characters/ene_swat_1/ene_swat_1",
    ["units/pd2_dlc_mad/characters/ene_akan_fbi_spooc_asval_smg/ene_akan_fbi_spooc_asval_smg"] = "units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass",
    ["units/pd2_dlc_hvh/characters/ene_spook_hvh_1/ene_spook_hvh_1"] = "units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1",
    ["units/pd2_dlc_bph/characters/ene_murkywater_cloaker/ene_murkywater_cloaker"] = "units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light",
    ["units/pd2_dlc_bex/characters/ene_swat_cloaker_policia_federale/ene_swat_cloaker_policia_federale"] = "units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"
}
local hashed = {}
for from, to in pairs(paths) do
    hashed[Idstring(from):key()] = Idstring(to)
end
local function replace(name)
    if type(name) == "string" then
        local replacement = paths[name]
        return replacement or name, replacement ~= nil
    elseif name and (type(name) == "userdata" or type(name) == "table") and name.key then
        local replacement = hashed[name:key()]
        return replacement or name, replacement ~= nil
    end
    return name, false
end
OriginalPackU2NoCloakerReplace = replace
