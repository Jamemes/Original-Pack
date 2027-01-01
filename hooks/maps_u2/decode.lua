-- Data only. No Lua bytecode, ffi, native script_data pointers or DB overrides.
local byte, sub, floor = string.byte, string.sub, math.floor
local powers = {}
for i=0,254 do powers[i] = 2 ^ (math.max(i,1)-150) end

function OriginalPackU2Maps.decode(filename, world)
    local file = assert(io.open(filename, "rb"))
    local raw = file:read("*all")
    file:close()
    assert(raw and sub(raw,1,4) == "U2D1", "bad map header")
    local pos, strings, tables = 5, {}, {}
    local function uint()
        local a,b,c,d = byte(raw,pos,pos+3)
        pos = pos+4
        return a + b*256 + c*65536 + d*16777216
    end
    local function float()
        local v = uint()
        local exponent = floor(v/8388608) % 256
        local mantissa = v % 8388608
        if exponent ~= 0 then mantissa = mantissa+8388608 end
        return (v >= 2147483648 and -mantissa or mantissa)*powers[exponent]
    end
    local function read(depth)
        local tag = byte(raw,pos)
        pos = pos+1
        if tag == 0 then return false end
        if tag == 1 then return true end
        if tag == 2 then return uint() end
        if tag == 3 then return float() end
        if tag == 4 then
            local n = uint()
            local s = sub(raw,pos,pos+n-1)
            pos = pos+n
            strings[#strings+1] = s
            return s
        end
        if tag == 5 then return assert(strings[uint()]) end
        if tag == 6 then return Vector3(float(),float(),float()) end
        if tag == 7 then return Rotation(float(),float(),float(),float()) end
        if tag == 8 then return Idstring(read(depth+1)) end
        if tag == 11 then return assert(tables[uint()]) end
        assert((tag == 9 or tag == 10) and depth < 64, "bad map record")
        local t,n = {},uint()
        tables[#tables+1] = t
        if tag == 9 then
            for i=1,n do t[i] = read(depth+1) end
        else
            for i=1,n do
                local k = read(depth+1)
                t[k] = read(depth+1)
            end
        end
        return t
    end
    local stage = read(0)
    assert(pos == #raw+1 and stage.path == world, "wrong map or length")
    assert(stage["world.world"].world_data and stage["nav_manager_data.nav_data"].version == 5)
    for name,meta in pairs(stage["continents.continents"]) do
        if not meta.editor_only then
            assert(stage[name.."/"..name..".continent"], name)
            assert(stage[stage["mission.mission"][name].file..".mission"],name)
        end
    end
    return stage
end
