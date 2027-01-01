-- Keep native matching asset textures. If a current build removed a card,
-- restore the exact original-named user-supplied DDS through the same native
-- DB entry mechanism as the converted bank ceiling, before package loading.
if not Setup or Setup._op_u2_framing_texture_hook then return end
Setup._op_u2_framing_texture_hook = true
local root = ModPath or ""
dofile(root .. "hooks/mission_assets/framing_texture_manifest.lua")
local entries = OriginalPackU2FramingTextureManifest
local complete = {}
local function note(msg)
    if type(log) == "function" then log("[Original Pack U2 Framing assets] " .. msg) end
end
local function register(final)
    if not DB or not DB.has or not Idstring then return false end
    local ready, restored = 0, 0
    for _, row in ipairs(entries) do
        local path, size = row[1], row[2]
        local ext, name = Idstring("texture"), Idstring(path)
        if DB:has(ext, name) then
            complete[path] = true
            ready = ready + 1
        elseif DB.create_entry then
            local filename = root .. "assets/framing_assets/" .. path .. ".texture"
            local file = io.open(filename, "rb")
            local valid = false
            if file then
                local h = file:read(88) or ""
                local actual_size = file:seek("end")
                file:close()
                valid = #h == 88 and h:sub(1,4) == "DDS "
                    and h:sub(85,88) == "DXT5" and actual_size == size
            end
            if valid then
                local ok, result = pcall(DB.create_entry, DB, ext, name, filename)
                if ok and result ~= false and DB:has(ext, name) then
                    complete[path] = true
                    ready, restored = ready + 1, restored + 1
                end
            end
        end
        if final and not complete[path] then note("CARD TEXTURE unavailable " .. path) end
    end
    if final or ready == #entries then
        note("CARD TEXTURES READY " .. ready .. "/" .. #entries .. " (native/restored; " .. restored .. " registered this pass)")
    end
    return ready == #entries
end
local load_packages = Setup.load_packages
if load_packages then
    function Setup:load_packages(...)
        register(true)
        return load_packages(self, ...)
    end
end
register(false)
