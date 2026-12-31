-- Mock the native DB and package entry point, using the bundled model.
ModPath=""
Idstring=tostring
local entries,loaded,logs=0,0,{}
DB={
    has=function(_,ext,name) return ext=="model" and name=="units/payday2/architecture/bnk/bnk_int_ceiling" end,
    create_entry=function(_,ext,name,file)
        assert(ext=="model" and name=="units/payday2/architecture/bnk/bnk_int_ceiling")
        assert(file=="assets/firestarter_geometry/bnk_int_ceiling.model")
        entries=entries+1
    end
}
Setup={load_packages=function() assert(entries==1);loaded=loaded+1;return "native" end}
log=function(line) logs[#logs+1]=line end
dofile("hooks/maps_u2/bank_ceiling_entry.lua")
assert(entries==1)
assert(Setup:load_packages()=="native")
assert(Setup:load_packages()=="native")
dofile("hooks/maps_u2/bank_ceiling_entry.lua")
assert(entries==1 and loaded==2 and logs[1]:find("Registered converted model",1,true))
-- Missing/invalid model is never registered. Simulate a missing file
-- without altering any installed files or flags.
local real_open=io.open
io.open=function(path,mode) if path:find("bank_ceiling",1,true) or path:find("bnk_int_ceiling",1,true) then return nil end return real_open(path,mode) end
Setup={load_packages=function() return "native" end}
dofile("hooks/maps_u2/bank_ceiling_entry.lua")
assert(Setup:load_packages()=="native" and entries==1)
io.open=real_open
-- Native API can become available only when packages begin loading.
local original=DB
DB=nil
Setup={load_packages=function() assert(entries==2);return "ready" end}
dofile("hooks/maps_u2/bank_ceiling_entry.lua")
DB=original
assert(Setup:load_packages()=="ready" and entries==2)
print("PASS internal bank ceiling database entry, before packages, idempotence, missing asset, late native API")
