-- Sanitize old saves/preferences, not native character/mask definitions.
-- Keep the user's valid original choices in order; drop later IDs and
-- duplicates, falling back to Dallas if no original preference survives.
local function is_original(name)
 return CriminalsManager.u2_is_original_character(name)
end

local function sanitize(self)
 local global = self._global
 if not global then return end
 local valid, used = {}, {}
 local old = type(global._preferred_characters) == "table" and global._preferred_characters or nil
 for i = 1, CriminalsManager.MAX_NR_CRIMINALS do
  local name = old and old[i]
  if is_original(name) and not used[name] then
   valid[#valid+1] = name
   used[name] = true
  end
 end
 if #valid == 0 then
  valid[1] = is_original(global._preferred_character) and global._preferred_character or "russian"
 end
 global._preferred_characters = valid
 global._preferred_character = valid[1]

 -- The native outfit serializer separately reads the equipped-character
 -- flags. Keep that field consistent even when loading a later-character
 -- save without invoking menu callbacks mid-load.
 local equipped = CriminalsManager.convert_old_to_new_character_workname(valid[1])
 if global.characters and global.characters[equipped] then
  for id, data in pairs(global.characters) do
   if type(data) == "table" then data.equipped = id == equipped end
  end
 end
end

for _, name in ipairs({"verify_dlc_items", "_verify_preferred_characters", "get_preferred_character",
 "get_preferred_characters_list",
 "num_preferred_characters", "outfit_string"}) do
 local native = BlackMarketManager[name]
 BlackMarketManager[name] = function(self, ...)
  sanitize(self)
  return native(self, ...)
 end
end

-- Native client sends this string to the host. If only Dallas is listed
-- and occupied, a pre-fix host chooses at random from ALL modern characters.
-- Advertise all four valid choices in preference order, without filling
-- extra saved/UI preference slots. This also works with the old allocator.
function BlackMarketManager:get_preferred_character_string()
 sanitize(self)
 local names, seen = {}, {}
 local preferred = self._global and self._global._preferred_characters or {}
 for _, name in ipairs(preferred) do
  if is_original(name) and not seen[name] then
   names[#names+1] = name
   seen[name] = true
  end
 end
 for _, name in ipairs(CriminalsManager.u2_original_character_names()) do
  if not seen[name] then names[#names+1] = name end
 end
 return table.concat(names, " ")
end

local native_set = BlackMarketManager.set_preferred_character
function BlackMarketManager:set_preferred_character(name, index, ...)
 if name ~= nil and not is_original(name) then return false end
 sanitize(self)
 return native_set(self, name, index, ...)
end

local native_equip = BlackMarketManager.equip_character
function BlackMarketManager:equip_character(name, ...)
 if not is_original(CriminalsManager.convert_new_to_old_character_workname(name)) then return false end
 return native_equip(self, name, ...)
end

local native_sorted = BlackMarketManager.get_sorted_characters
function BlackMarketManager:get_sorted_characters(...)
 local valid = {}
 for _, name in ipairs(native_sorted(self, ...)) do
  if is_original(name) then valid[#valid+1] = name end
 end
 return valid
end
