-- Use the user's original Update 2 atlas ONLY for the back and its glow.
-- Never replace the native loot_cards DB entry: the modern cosmetic card
-- is at x=768, outside the old 512x512 texture.
local classic_back_path = "guis/textures/pd2/lootscreen/originalpack_u2_card_back"
local classic_back_asset = "assets/" .. classic_back_path .. ".texture"
local classic_back_registered = false
local classic_back_warned = false

local function ensure_classic_back()
    if classic_back_registered then return true end
    if not DB or not DB.create_entry or not ModPath then return false end
    local texture_type, texture_id = Idstring("texture"), Idstring(classic_back_path)
    local ok, available = pcall(function()
        if not DB:has(texture_type, texture_id) then
            DB:create_entry(texture_type, texture_id, ModPath .. classic_back_asset)
        end
        if not DB:has(texture_type, texture_id) then return false end
        if TextureCache and TextureCache.retrieve then
            TextureCache:retrieve(texture_id, "NORMAL")
        end
        return true
    end)
    classic_back_registered = ok and available == true
    if log then
        if classic_back_registered then
            log("[OriginalPack U2] classic card back texture loaded")
        elseif not classic_back_warned then
            classic_back_warned = true
            log("[OriginalPack U2] classic card back unavailable; using native cards")
        end
    end
    return classic_back_registered
end

-- Native init calls create_peer for every player. It uses these two fields
-- exclusively for the downcard and its backing glow, not the revealed upcard.
local native_create_peer = HUDLootScreen.create_peer
function HUDLootScreen:create_peer(peers_panel, peer_id, ...)
    if ensure_classic_back() then
        self._downcard_icon_path = classic_back_path
        self._downcard_texture_rect = {0, 0, 128, 180}
    end
    return native_create_peer(self, peers_panel, peer_id, ...)
end

-- Keep native asynchronous multiplayer reward state; adapt classic reward faces.
local classic_face = {
    masks = "upcard_mask", materials = "upcard_mask", colors = "upcard_mask",
    textures = "upcard_mask", weapon_mods = "upcard_weapon",
    weapon_bonus = "upcard_weapon", cash = "upcard_cash"
}

local function fake_face(category)
    -- Native fake categories are already chosen and synchronized. Reuse each
    -- as a visual hint for one of the original three U2 faces: no extra RNG.
    return classic_face[category] or "upcard_cash"
end

local function set_face(panel, index, icon)
    local card_panel = panel and panel:child("card" .. tostring(index))
    local card = card_panel and card_panel:child("upcard")
    if not icon or not alive(card) then
        return
    end
    local texture, rect = tweak_data.hud_icons:get_icon_data(icon)
    card:set_image(texture)
    card:set_texture_rect(unpack(rect))
end

local native_choose = HUDLootScreen.begin_choose_card
function HUDLootScreen:begin_choose_card(peer_id, card_id, ...)
    local result = native_choose(self, peer_id, card_id, ...)
    local data = self._peer_data[peer_id]
    if not data or not data.active or data.wait_for_choice or not data.lootdrops then
        return result
    end
    local loot = data.lootdrops
    local panel = self._peers_panel:child("peer" .. tostring(peer_id))

    -- Match the native three-card index assignment exactly, including
    -- the data received by a peer before the real reward is available.
    local cards = {}
    cards[card_id] = data.wait_for_lootdrop and 3 or loot[6]
    local two = math.max((#cards + 1) % 4, 1)
    cards[two] = loot[7]
    local three = math.max((#cards + 1) % 4, 1)
    cards[three] = loot[8]
    local fakes = tweak_data.lootdrop.card_fakes or {}
    for index, value in ipairs(cards) do
        if index ~= card_id then
            set_face(panel, index, fake_face(fakes[value]))
        elseif not data.wait_for_lootdrop then
            -- Real reward data and text stay untouched. Later-only rewards
            -- retain their native face rather than misrepresenting the item.
            set_face(panel, index, classic_face[loot[3]])
        end
    end
    return result
end

local native_begin_flip = HUDLootScreen.begin_flip_card
function HUDLootScreen:begin_flip_card(peer_id, ...)
    local data = self._peer_data[peer_id]
    local selected = data and data.chosen_card_id
    local result = native_begin_flip(self, peer_id, ...)
    if selected and data.lootdrops then
        set_face(self._peers_panel:child("peer" .. tostring(peer_id)), selected, classic_face[data.lootdrops[3]])
    end
    return result
end

-- Native and U2 timings/easing/sounds are identical. Omit the later optional
-- celebration effects; keep the entire native animation and ready callback.
local native_flipcard = HUDLootScreen.flipcard
function HUDLootScreen:flipcard(card_panel, timer, done_clbk, peer_id, effects)
    return native_flipcard(self, card_panel, timer, done_clbk, peer_id)
end

-- U2's peer label was the ordinary name and level only.
local function classic_peer_label(self, peer, peer_id)
    local panel = self._peers_panel:child("peer" .. tostring(peer_id))
    local info = panel and panel:child("peer_info")
    if not info then return end
    local name = info:child("peer_name")
    local infamy = info:child("peer_infamy")
    local local_peer = peer_id == self:get_local_peer_id()
    local peer_name = local_peer and tostring(managers.network.account:username() or managers.blackmarket:get_preferred_character_real_name())
        or peer and peer:name() or ""
    local level = local_peer and managers.experience:current_level() or peer and peer:level()
    if name and level ~= nil then
        local text = peer_name .. " (" .. tostring(level) .. ")"
        name:set_text(text)
        if name.clear_range_color then name:clear_range_color(1, utf8.len(text)) end
        self:make_fine_text(name)
        name:set_right(info:w())
    end
    if infamy then infamy:set_visible(false) end
end

local native_init = HUDLootScreen.init
function HUDLootScreen:init(...)
    native_init(self, ...)
    classic_peer_label(self, nil, self:get_local_peer_id())
end

local native_make_cards = HUDLootScreen.make_cards
function HUDLootScreen:make_cards(peer, ...)
    local result = native_make_cards(self, peer, ...)
    classic_peer_label(self, peer, peer and peer:id() or 1)
    return result
end

-- Preserve actual reward names, categories, icon generation and readiness
-- logic; only restore the original label row spacing.
local native_show_item = HUDLootScreen.show_item
function HUDLootScreen:show_item(peer_id, ...)
    local result = native_show_item(self, peer_id, ...)
    local data = self._peer_data[peer_id]
    local panel = alive(self._peers_panel) and self._peers_panel:child("peer" .. tostring(peer_id))
    if data and data.active and data.ready and alive(panel) then
        local info = panel:child("card_info")
        local quality = info:child("quality_text")
        local global_value = info:child("global_value_text")
        global_value:set_y(quality:bottom())
        info:set_h(global_value:visible() and global_value:bottom() or quality:bottom())
        info:set_center_y(panel:h() * 0.5)
    end
    return result
end
