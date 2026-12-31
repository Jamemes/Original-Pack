-- The converted ceiling was already verified visually via native
-- mod_overrides. Use the game's own DB:create_entry path, which opens a
-- native FileDataStore, rather than Wren plain_file/BLTAbstractDataStore.
-- Register before Setup loads packages, using the exact shared bank model.
if not Setup or Setup._op_u2_bank_ceiling_hook then return end
Setup._op_u2_bank_ceiling_hook=true
local root=ModPath or ""
local filename=root.."assets/firestarter_geometry/bnk_int_ceiling.model"
local registered,finished=false,false
local function note(s)
    if log then log("[Original Pack U2 bank ceiling] "..s) end
end
local function register()
    if registered or finished then return registered end
    local flag=io.open(root.."disable_bank_ceiling_override.txt","rb")
    if flag then
        flag:close()
        finished=true
        note("Disabled; keeping native model")
        return false
    end
    if not DB or not DB.create_entry or not Idstring then return false end
    local file=io.open(filename,"rb")
    if not file then
        finished=true
        note("Converted model missing; keeping native model")
        return false
    end
    local header=file:read(8)
    local size=file:seek("end")
    file:close()
    -- Exact length and DODB v1 header of the visually verified x64 model.
    if header~=("DODB"..string.char(1,0,0,0)) or size~=58830 then
        finished=true
        note("Unexpected model format/size; keeping native model")
        return false
    end
    local ext=Idstring("model")
    local name=Idstring("units/payday2/architecture/bnk/bnk_int_ceiling")
    if not DB:has(ext,name) then return false end
    local ok,result=pcall(DB.create_entry,DB,ext,name,filename)
    finished=true
    if not ok or result==false then
        note("Native database registration failed; keeping native model: "..tostring(result))
        return false
    end
    registered=true
    note("Registered converted model from inside Original-Pack via native DB:create_entry")
    return true
end

-- The setup module is required before menu/game package initialization.
-- A pre-package retry handles Lua states in which DB was not ready yet.
local load_packages=Setup.load_packages
if load_packages then
    function Setup:load_packages(...)
        if not register() and not finished then
            note("Native database entry API unavailable; using native ceiling")
        end
        return load_packages(self,...)
    end
end
register()
