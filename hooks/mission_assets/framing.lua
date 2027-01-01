-- Original 2013 Update 2 AssetsTweakData definitions and associated
-- original mission triggers. Only Framing Frame's three historical stages;
-- standalone gallery and Biker Heist (born) keep their native cards/plans.
OriginalPackU2FramingAssets = OriginalPackU2FramingAssets or {}
local F = OriginalPackU2FramingAssets
local prefix = "guis/textures/pd2/mission_briefing/assets/"
local ff1 = prefix .. "framing_frame/day1/assets_framingframe_"
local ff3 = prefix .. "framing_frame/day3/"
local wd1 = prefix .. "watch_dogs/day1/"
F.cards = {
    framing_frame_1 = {
        framing_frame_1_blueprint = true, framing_frame_1_ammo = true,
        framing_frame_1_health = true, framing_frame_1_cam = true,
        framing_frame_1_keycard = true, framing_frame_1_art = true,
        framing_frame_1_truck = true
    },
    framing_frame_2 = {framing_frame_2_sniper = true},
    framing_frame_3 = {
        framing_frame_3_ammo = true, framing_frame_3_health = true,
        framing_frame_3_vent = true
    }
}
-- Day 2 sniper is already in 250.1 and shares its row with Biker Heist.
-- The other ten definitions were removed during preplanning conversion.
-- Restore their original paths, money cost indices, locks and labels.
F.definitions = {
    framing_frame_1_blueprint = {stage="framing_frame_1", name="menu_asset_framing_frame_1_blueprint", texture=ff1.."blueprint"},
    framing_frame_1_ammo = {stage="framing_frame_1", name="menu_asset_ammo", texture=ff1.."ammo", desc="menu_asset_framing_frame_1_ammo_desc", cost=4},
    framing_frame_1_health = {stage="framing_frame_1", name="menu_asset_health", texture=ff1.."medic", desc="menu_asset_framing_frame_1_health_desc", cost=4},
    framing_frame_1_cam = {stage="framing_frame_1", name="menu_asset_cam", texture=ff1.."cam", desc="menu_asset_cam_desc", cost=6},
    framing_frame_1_keycard = {stage="framing_frame_1", name="menu_asset_framing_frame_1_keycard", texture=ff1.."keycard", desc="menu_asset_framing_frame_1_keycard_desc", cost=10, upgrade=true},
    framing_frame_1_art = {stage="framing_frame_1", name="menu_asset_framing_frame_art", texture=ff1.."art", desc="menu_asset_framing_frame_art_desc", cost=3},
    framing_frame_1_truck = {stage="framing_frame_1", name="menu_asset_framing_frame_truck", texture=ff1.."roofaccess", desc="menu_asset_framing_frame_truck_desc", cost=2},
    framing_frame_3_ammo = {stage="framing_frame_3", name="menu_asset_ammo", texture=wd1.."asset01", desc="menu_asset_ammo_desc", cost=3},
    framing_frame_3_health = {stage="framing_frame_3", name="menu_asset_health", texture=wd1.."asset02", desc="menu_asset_health_desc", cost=3},
    framing_frame_3_vent = {stage="framing_frame_3", name="menu_asset_framing3_vent", texture=ff3.."asset01", desc="menu_asset_framing3_vent_desc", cost=2}
}
function F.current()
    local job = managers and managers.job
    local id = job and job.current_level_id and job:current_level_id()
    if not F.cards[id] then return nil,id end
    local world = managers and managers.worlddefinition
    if OriginalPackU2FramingFallback == id or world and world._op_u2_framing_fallback == id then
        return nil,id
    end
    return F.cards[id],id
end
function F.available(id, row)
    if not F.definitions[id] then return true end
    if not row or not row.texture then return false end
    if not DB or not DB.has or not Idstring then return true end
    return DB:has(Idstring("texture"),Idstring(row.texture))
end
local descriptions = {
    menu_asset_framing_frame_1_blueprint = {"Gallery blueprint","План галереи"},
    menu_asset_framing_frame_1_ammo_desc = {"An ammo bag is placed outside the gallery.","Сумка с боеприпасами будет размещена снаружи галереи."},
    menu_asset_framing_frame_1_health_desc = {"A doctor bag is placed outside the gallery.","Сумка с медикаментами будет размещена снаружи галереи."},
    menu_asset_framing_frame_1_keycard = {"Keycard","Ключ-карта"},
    menu_asset_framing_frame_1_keycard_desc = {"A keycard is left near the gallery.","Ключ-карта будет оставлена рядом с галереей."},
    menu_asset_framing_frame_art = {"Additional art","Дополнительные экспонаты"},
    menu_asset_framing_frame_art_desc = {"An additional covered art display appears in the gallery.","В галерее появится дополнительный закрытый экспонат."},
    menu_asset_framing_frame_truck = {"Roof access","Доступ на крышу"},
    menu_asset_framing_frame_truck_desc = {"A truck provides access to the gallery roof.","Грузовик позволит подняться на крышу галереи."},
    menu_asset_framing3_vent = {"Vent access","Доступ к вентиляции"},
    menu_asset_framing3_vent_desc = {"Provides access to the ventilation opening.","Открывает доступ к вентиляции."}
}
function F.install_localization()
    local loc = managers and managers.localization
    if not loc or not loc.add_localized_strings then return end
    local russian = SystemInfo and SystemInfo.language and Idstring
        and SystemInfo:language():key() == Idstring("russian"):key()
    local missing = {}
    for id, texts in pairs(descriptions) do
        local exists = loc.exists and loc:exists(id)
        if not exists then
            local value = loc.text and loc:text(id)
            if type(value) ~= "string" or value == "" or value == id
                or value == "@" .. id .. ";" or value:match("^%s*ERROR:") then
                missing[id] = russian and texts[2] or texts[1]
            end
        end
    end
    if next(missing) then loc:add_localized_strings(missing) end
end
function F.install_definitions(data)
    if type(data) ~= "table" or not tweak_data or not tweak_data.get_value then return end
    for id, spec in pairs(F.definitions) do
        local row = {
            name_id = spec.name, texture = spec.texture, stages = {spec.stage}
        }
        if spec.cost then
            row.visible_if_locked = true
            row.unlock_desc_id = spec.desc
            row.no_mystery = true
            row.money_lock = tweak_data:get_value("money_manager", "mission_asset_cost_small", spec.cost)
            if spec.upgrade then
                row.upgrade_lock = {category = "player", upgrade = "additional_assets"}
            end
        end
        data[id] = row
    end
    F.install_localization()
end
