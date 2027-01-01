-- Keep the native entitlement and network checks. Labels on a card or saved
-- item can omit requirements that are present on its actual definition.
local B = BlackMarketManager
if B.u2_item_owned then return end
local inventory = {masks=true, colors=true, materials=true, textures=true, mask_colors=true,
    weapon_mods=true, weapon_skins=true}
local function allowed(d, row)
    if not row or row.unatainable or row.unattainable or row.name_id == "bm_msk_cheat_error" then return false end
    if row.dlc and not d:is_dlc_unlocked(row.dlc) then return false end
    if row.global_value and not d:is_global_value_unlocked(row.global_value) then return false end
    for _,id in ipairs(row.dlc_list or {}) do
        if not d:is_dlc_unlocked(id) then return false end
    end
    if row.dlcs and #row.dlcs > 0 and not row.dlc then
        for _,id in ipairs(row.dlcs) do
            if d:is_dlc_unlocked(id) then return true end
        end
        return false
    end
    return true
end

-- Some package-only rewards have no DLC label on their item. Index both
-- direct and bundled grants. A grant from any eligible package suffices.
local indexed, packages
local function package_owned(d, category, id)
    if not tweak_data.dlc then return true end
    if indexed ~= tweak_data.dlc then
        indexed,packages = tweak_data.dlc,{}
        local function record(name,drop)
            local cat,key = drop.type_items,drop.item_entry
            if inventory[cat] and key then
                packages[cat] = packages[cat] or {}
                packages[cat][key] = packages[cat][key] or {}
                packages[cat][key][name] = true
            end
        end
        for name,td in pairs(indexed) do
            if type(td)=="table" and td.content and not td.achievement_id and not td.milestone_id then
                for _,drop in ipairs(td.content.loot_drops or {}) do
                    record(name,drop)
                    for _,nested in ipairs(drop) do record(name,nested) end
                end
            end
        end
    end
    local grants = packages[category] and packages[category][id]
    if not grants then return true end
    for name in pairs(grants) do
        if d:is_dlc_unlocked(name) then return true end
    end
    return false
end

function B:u2_item_owned(category,id,gv)
    local d = managers.dlc
    local list = category=="weapon" and tweak_data.weapon or tweak_data.blackmarket[category]
    local row = list and list[id]
    if not row or not d or not allowed(d,row) or (gv and not d:is_global_value_unlocked(gv)) then return false end
    if category=="masks" and row.inaccessible and id~="character_locked" then return false end
    if category=="weapon" then
        if not self:u2_weapon_available(id) then return false end
        local def = tweak_data.upgrades and tweak_data.upgrades.definitions[id]
        return not def or allowed(d,def)
    end
    if category=="weapon_mods" and not allowed(d,tweak_data.weapon.factory.parts[id]) then return false end
    if category=="masks" and managers.event_jobs then
        local event=managers.event_jobs:get_challenge_from_reward(category,id)
        if event and not event.completed then return false end
    end
    if d:is_content_achievement_locked(category,id) or d:is_content_achievement_milestone_locked(category,id) then return false end
    if not row.dlc and not row.dlcs and not d:global_value_to_dlc(row.global_value) then
        return package_owned(d,category,id)
    end
    return true
end

local add = B.add_to_inventory
function B:add_to_inventory(gv,cat,id,...)
    if inventory[cat] and (id=="character_locked" or not self:u2_item_owned(cat,id,gv)) then return end
    return add(self,gv,cat,id,...)
end

local mask_keys = {pattern="textures", material="materials",color="colors",
    color_a="materials",color_b="materials",color_c="materials"}
local function mask_ok(self,mask,bp)
    if not mask or mask.invalid_unusable or not self:u2_item_owned("masks",mask.mask_id,mask.global_value) then return false end
    local defaults = tweak_data.blackmarket.masks[mask.mask_id].default_blueprint or {}
    if not bp or not bp.material or not bp.pattern then return false end
    -- Classic colour pairs must also resolve to real, owned 250.1 materials.
    local converted = {}
    if bp.color and (not bp.color_a or not bp.color_b) then
        local color = tweak_data.blackmarket.colors[bp.color.id]
        if not color or not color.color_ids then return false end
        for i,key in ipairs({"color_a","color_b"}) do
            local id = color.color_ids[i]
            local old = tweak_data.blackmarket.mask_colors[id]
            local mat = old and old.convert_to_material or id
            local row = tweak_data.blackmarket.materials[mat]
            if not row then return false end
            converted[key] = {id=mat,global_value=row.global_value or "normal"}
        end
    end
    for key,cat in pairs(mask_keys) do
        local part = bp[key] or converted[key]
        if part and (not part.id or (part.id~=defaults[cat] and part.id~=defaults[key] and
            not self:u2_item_owned(cat,part.id,part.global_value))) then return false end
    end
    for key,v in pairs(converted) do bp[key]=bp[key] or v end
    return bp.color_a and bp.color_b and true or false
end

local function crafted(self,category,slot)
    local items = self._global.crafted_items[category]
    return items and items[slot]
end
local mask_unlocked = B.crafted_mask_unlocked
function B:crafted_mask_unlocked(slot)
    local m=crafted(self,"masks",slot)
    if not mask_ok(self,m,m and m.blueprint) or (m.mask_id=="character_locked" and slot~=1) then return false end
    return mask_unlocked(self,slot)
end
local equip_mask = B.equip_mask
function B:equip_mask(slot,...)
    if not self:crafted_mask_unlocked(slot) then return false end
    return equip_mask(self,slot,...)
end
for _,name in ipairs({"on_buy_mask","on_buy_mask_to_inventory"}) do
    local original = B[name]
    B[name]=function(self,id,gv,slot,...)
        if id=="character_locked" then
            if slot~=1 or name~="on_buy_mask" then return false end
        elseif not self:u2_item_owned("masks",id,gv) then return false end
        return original(self,id,gv,slot,...)
    end
end
local can_finish, finish = B.can_finish_customize_mask, B.finish_customize_mask
function B:can_finish_customize_mask(...)
    return can_finish(self,...) and mask_ok(self,self._customize_mask,self:get_customized_mask_blueprint())
end
function B:finish_customize_mask(...)
    if not self:can_finish_customize_mask(true) then return false end
    return finish(self,...)
end
local set_mask = B.set_mask_blueprint
function B:set_mask_blueprint(slot,bp,...)
    if not mask_ok(self,crafted(self,"masks",slot),bp) then return false end
    bp.color=nil -- 250.1 validates only the separate material channels.
    return set_mask(self,slot,bp,...)
end

local function parts_ok(self,w)
    local factory = managers.weapon_factory
    if not w or w.invalid_unusable or not w.factory_id or not w.blueprint then return false end
    local id = factory:get_weapon_id_by_factory_id(w.factory_id)
    if not id or id~=w.weapon_id or not self:u2_item_owned("weapon",id) then return false end
    local stock = {}
    for _,part in ipairs(factory:get_default_blueprint_by_factory_id(w.factory_id) or {}) do stock[part]=true end
    if w.cosmetics and w.cosmetics.id then
        if not self:u2_item_owned("weapon_skins",w.cosmetics.id) then return false end
        for _,part in ipairs(factory:get_cosmetics_blueprint_by_weapon_id(id,w.cosmetics.id) or {}) do stock[part]=true end
    end
    for _,part in pairs(w.blueprint) do
        if not stock[part] and not self:u2_item_owned("weapon_mods",part,w.global_values and w.global_values[part]) then return false end
    end
    return true
end
local weapon_unlocked = B.weapon_unlocked_by_crafted
function B:weapon_unlocked_by_crafted(cat,slot)
    if not parts_ok(self,crafted(self,cat,slot)) then return false end
    return weapon_unlocked(self,cat,slot)
end
local buy_weapon = B.on_buy_weapon_platform
function B:on_buy_weapon_platform(cat,id,slot,...)
    local prior=crafted(self,cat,slot)
    if prior and not self:u2_weapon_available(prior.weapon_id) then return false end
    if not self:u2_item_owned("weapon",id) then return false end
    return buy_weapon(self,cat,id,slot,...)
end
for _,name in ipairs({"equip_weapon","equip_weapon_in_game"}) do
    local original = B[name]
    B[name]=function(self,cat,slot,...)
        if not self:weapon_unlocked_by_crafted(cat,slot) then return false end
        return original(self,cat,slot,...)
    end
end
local set_cosmetics = B._set_weapon_cosmetics
function B:_set_weapon_cosmetics(cat,slot,skin,...)
    if skin and skin.id and not self:u2_item_owned("weapon_skins",skin.id) then return false end
    return set_cosmetics(self,cat,slot,skin,...)
end
local function can_install(self,cat,slot,gv,part)
    local w = crafted(self,cat,slot)
    if not w then return false end
    for _,id in ipairs(managers.weapon_factory:get_default_blueprint_by_factory_id(w.factory_id) or {}) do
        if id==part then return true end
    end
    return self:u2_item_owned("weapon_mods",part,gv)
end
local buy_mod,modify = B.buy_and_modify_weapon,B.modify_weapon
function B:buy_and_modify_weapon(cat,slot,gv,part,...)
    if not can_install(self,cat,slot,gv,part) then return false end
    return buy_mod(self,cat,slot,gv,part,...)
end
function B:modify_weapon(cat,slot,gv,part,remove,...)
    if not remove and not can_install(self,cat,slot,gv,part) then return false end
    return modify(self,cat,slot,gv,part,remove,...)
end

-- Repair the real active selection, including after an entitlement changes.
-- Avoid equip callbacks during serialization (they broadcast the outfit again).
local function check_category(self,cat)
    local slots=self._global.crafted_items[cat]
    if not slots or not next(slots) then return end
    local masks=cat=="masks"
    local function usable(slot)
        if masks then return self:crafted_mask_unlocked(slot) end
        return self:weapon_unlocked_by_crafted(cat,slot)
    end
    local active, replacement
    for i,row in pairs(slots) do
        if row.equipped then active=i break end
    end
    if active and usable(active) then return end
    for n in pairs(slots) do
        if (not replacement or n<replacement) and usable(n) then replacement=n end
    end
    local stock
    if not replacement and not masks then
        local id=cat=="primaries" and "amcar" or "glock_17"
        if not self:weapon_unlocked(id) or not self:u2_item_owned("weapon",id) then return end
        local factory=managers.weapon_factory
        local fid=factory:get_factory_id_by_weapon_id(id)
        stock={weapon_id=id,factory_id=fid,blueprint=deep_clone(factory:get_default_blueprint_by_factory_id(fid)),global_values={},equipped=true}
        local n=self:_get_free_weapon_slot(cat)
        if n and not slots[n] then
            slots[n],replacement=stock,n
            stock=nil
        end
    end
    if not replacement and not stock then return end
    if active and log then log("[Original Pack U2] Locked "..cat.." slot "..active..", fallback "..(replacement or "stock")) end
    for n,row in pairs(slots) do row.equipped=n==replacement end
    if not masks then self:clean_weapon_equipped_cache() end
    return stock
end
local function recheck(self)
    if not (self._global and self._global.crafted_items and managers.dlc and managers.weapon_factory) then return end
    for _,cat in ipairs({"masks","primaries","secondaries"}) do check_category(self,cat) end
end

-- All unlocked slots can be full of now-locked weapons. Use a real stock
-- loadout for gameplay and the lobby without selling the player's first gun.
local equipped,verify_category=B.equipped_weapon,B._verfify_equipped_category
function B:equipped_weapon(cat,kind)
    if self._global.crafted_items[cat] and not self:equipped_weapon_slot(cat) and not self:forced_weapon(kind) then
        local stock=check_category(self,cat)
        if stock then
            self:set_weapon_equipped_cache(kind,stock)
            return stock
        end
    end
    return equipped(self,cat,kind)
end
function B:_verfify_equipped_category(cat,...)
    if (cat=="primaries" or cat=="secondaries") and check_category(self,cat) then return end
    return verify_category(self,cat,...)
end

-- Upgrade eligible legacy pairs before the native cleanup examines the
-- modern blueprint. Keep the saved pair untouched if its DLC is missing.
local cleanup=B._cleanup_blackmarket
function B:_cleanup_blackmarket(...)
    local ci=self._global.crafted_items
    for _,m in pairs(ci and ci.masks or {}) do
        local bp=m.blueprint
        if bp and bp.color and mask_ok(self,m,bp) then bp.color=nil end
    end
    return cleanup(self,...)
end
local verify, outfit = B._verify_dlc_items, B.outfit_string
function B:_verify_dlc_items(...)
    recheck(self)
    local result=verify(self,...)
    recheck(self)
    return result
end
function B:outfit_string(...)
    recheck(self)
    return outfit(self,...)
end
