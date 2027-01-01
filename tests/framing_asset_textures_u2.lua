-- Exact user-supplied DDS cards through native DB:create_entry only.
ModPath="./"
local n=0
local function eq(a,b,msg)n=n+1;assert(a==b,(msg or "").." "..tostring(a).." ~= "..tostring(b))end
local files={}
local hashes={}
local calls={}
local messages={}
log=function(msg)messages[#messages+1]=msg end
Idstring=function(x)return x end
Setup={load_packages=function()return "native" end}
dofile("hooks/mission_assets/framing_texture_manifest.lua")
local manifest=OriginalPackU2FramingTextureManifest
eq(#manifest,12)
for i,row in ipairs(manifest)do
    local path="assets/framing_assets/"..row[1]..".texture"
    local file=assert(io.open(path,"rb"))
    local data=file:read("*all");file:close()
    eq(#data,row[2],"exact DDS byte length")
    eq(data:sub(1,4),"DDS ")
    eq(data:sub(85,88),"DXT5")
    eq(files[row[1]],nil,"unique DB name")
    files[row[1]]=data
end
-- Native database has half the texture names. A missing DB entry may be
-- restored from its exact DDS; already present native entries are not changed.
local present={}
for i,row in ipairs(manifest)do if i%2==0 then present[row[1]]=true end end
DB={
    has=function(_,kind,name)eq(kind,"texture");return present[name]~=nil end,
    create_entry=function(_,kind,name,path)
        eq(kind,"texture");eq(present[name],nil,"do not replace existing DB entries")
        local file=assert(io.open(path,"rb"));local data=file:read("*all");file:close()
        eq(data,files[name],"exact source bytes sent to DB")
        present[name]=true
        calls[#calls+1]=name
        return true
    end
}
dofile("hooks/mission_assets/framing_texture_entry.lua")
eq(#calls,6,"only missing DB cards restored")
eq(Setup:load_packages(),"native","native package path preserved")
eq(#calls,6,"registration idempotent")
eq(#messages,2)
check=messages[#messages]:find("READY 12/12",1,true)
assert(check)
-- A delayed DB initialization retries before package loading.
DB=nil
Setup={load_packages=function()return "native later" end}
dofile("hooks/mission_assets/framing_texture_entry.lua")
local created=0
DB={
    has=function(_,kind,name)return name==manifest[1][1] end,
    create_entry=function()created=created+1;return false end
}
eq(Setup:load_packages(),"native later")
eq(created,11,"one DB-ready texture skipped and seven attempted")
assert(messages[#messages]:find("READY 1/12",1,true),"failed entries are visible in log")
print("PASS: "..n.." exact DDS card texture validation, native entry registration, no overwrite, startup retry and failure diagnostics")
