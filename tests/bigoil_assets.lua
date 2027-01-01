-- Native DB stub for complete new model/object/unit families, including zero-byte cooked physics.
local sd=dofile
dofile=function(p)sd(p)end
ModPath=""
Idstring=tostring
local messages={}
log=function(s)messages[#messages+1]=s end
sd("hooks/maps_u2/bigoil_asset_manifest.lua")
local groups=OriginalPackU2BigOilAssets
local function contains(s)
 for _,v in ipairs(messages) do if v:find(s,1,true) then return true end end
end
local function case(missing,failed,restored)
 local db,order={},{}
 local function key(k,n)return k..":"..n end
 for _,g in ipairs(groups)do
  for _,d in ipairs(g.dependencies)do
    if d[2]~=missing then db[key(d[1],d[2])]=true end
  end
  if g.name==restored then db[key("unit",g.name)]=true end
 end
 DB={has=function(_,k,n)return db[key(k,n)]==true end,
    create_entry=function(_,k,n,file)
       local f=assert(io.open(file,"rb"));local size=f:seek("end");f:close()
       if k=="cooked_physics" then assert(size==0) end
       order[#order+1]=key(k,n)
       if failed and key(k,n)==failed then return false end
       if k=="unit" then
          for _,g in ipairs(groups) do if g.name==n then
             for i=1,#g.entries-1 do local r=g.entries[i];assert(db[key(r[1],r[2])],r[2]) end
          end end
       end
       db[key(k,n)]=true;return true
    end}
 Setup={load_packages=function(_,v)return v end}
 messages={}
 sd("hooks/maps_u2/bigoil_asset_entry.lua")
 assert(Setup:load_packages("stock")=="stock")
 return db,order
end
local db,order=case()
assert(#order==36 and contains("READY 5/5") and not next(OriginalPackU2BigOilUnavailable))
for _,g in ipairs(groups) do assert(db["unit:"..g.name]) end
db,order=case(groups[2].dependencies[1][2])
assert(#order==25 and contains("BLOCKED") and contains("READY 4/5"))
assert(not db["unit:"..groups[2].name] and OriginalPackU2BigOilUnavailable[groups[2].name])
db,order=case(nil,"model:"..groups[1].name)
assert(not db["unit:"..groups[1].name] and contains("FAILED") and contains("READY 4/5"))
db,order=case(nil,nil,groups[1].name)
assert(#order==32 and contains("READY 5/5"))
print("PASS 36 files; 5 units; dependency-first, no old cooked physics, missing dependency guard, native fallback")
