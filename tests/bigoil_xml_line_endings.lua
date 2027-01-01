-- Reproduce a Windows checkout converting LF XML into CRLF.
-- The former preflight failed exactly the first XML in each Big Oil family.
ModPath=""
Idstring=tostring
local sd=dofile
dofile=function(p)sd(p)end
sd("hooks/maps_u2/bigoil_asset_manifest.lua")
sd("hooks/maps_u2/watchdogs_container_manifest.lua")
sd("hooks/maps_u2/watchdogs2_wall_manifest.lua")
sd("hooks/maps_u2/asset_validation.lua")
local validation=OriginalPackU2AssetValidation
local groups=OriginalPackU2BigOilAssets
local orig_open=io.open
local redirects,temps={},{}
local function get(path)
    local f=assert(orig_open(path,"rb"));local d=f:read("*a");f:close();return d
end
local function redirect(path,data)
    local tmp=redirects[path] or os.tmpname()
    if not redirects[path] then temps[#temps+1]=tmp end
    redirects[path]=tmp
    local f=assert(orig_open(tmp,"wb"));f:write(data);f:close()
end
local function restore()
    io.open=orig_open
    for _,tmp in ipairs(temps)do os.remove(tmp)end
end
local function crlf(path,row)
    local d=get(path)
    local win=d:gsub("\r\n","\n"):gsub("\n","\r\n")
    redirect(path,win)
    local ok,why=validation.check(redirects[path],row)
    assert(ok,why)
    return #win~=#d
end
local function run()
    local expected={
        "str_ext_road_16x16m_end_a.object",
        "originalpack_u2_ind_ext_junkyard_ground.material_config",
        "originalpack_u2_ind_prop_scrapyard_wall.material_config",
        "originalpack_u2_man_cover_int_fridge.material_config",
        "originalpack_u2_stove.material_config"
    }
    local xml=0
    for i,g in ipairs(groups)do
        local first
        for _,r in ipairs(g.entries)do
            if r[5] then
                local path="assets/bigoil_u2/"..r[2].."."..r[1]
                if crlf(path,r) and not first then first=r[2]:match("([^/]+)$").."."..r[1] end
                xml=xml+1
            end
        end
        assert(first==expected[i],"old validation mismatch: "..tostring(first))
    end
    assert(xml==14)
    for _,pair in ipairs({{"watchdogs_containers_u2",OriginalPackU2WatchdogsContainerManifest},
        {"watchdogs_wall_u2",OriginalPackU2WatchdogsWallManifest}})do
        for _,r in ipairs(pair[2])do
            if r[5] then crlf("assets/"..pair[1].."/"..r[2].."."..r[1],r);xml=xml+1 end
        end
    end
    assert(xml==28)
    io.open=function(path,mode)return orig_open(redirects[path] or path,mode)end
    local function boot()
        local db,count,logs={},0,{}
        for _,g in ipairs(groups)do
            for _,dep in ipairs(g.dependencies)do db[dep[1]..":"..dep[2]]=true end
        end
        DB={has=function(_,k,n)return db[k..":"..n] end,
            create_entry=function(_,k,n,p)
                local f=assert(io.open(p,"rb"));f:close()
                db[k..":"..n]=true;count=count+1;return true
            end}
        log=function(s)logs[#logs+1]=s end
        Setup={load_packages=function(_,name)return name end}
        sd("hooks/maps_u2/bigoil_asset_entry.lua")
        assert(Setup:load_packages("native")=="native")
        return count,table.concat(logs,"\n")
    end
    local count,logs=boot()
    assert(count==36 and not next(OriginalPackU2BigOilUnavailable))
    assert(logs:find("READY 5/5",1,true))
    assert(logs:find("XML line endings normalized",1,true))
    -- Same length but real XML edit must not bypass validation.
    local r=groups[1].entries[3]
    local path="assets/bigoil_u2/"..r[2].."."..r[1]
    local original=get(redirects[path])
    local corrupt=original:gsub("static_body","xtatic_body",1)
    if corrupt==original then corrupt=original:gsub("dynamic_object","xynamic_object",1) end
    assert(corrupt~=original and #corrupt==#original)
    redirect(path,corrupt)
    count,logs=boot()
    assert(count==32 and OriginalPackU2BigOilUnavailable[groups[1].name])
    assert(logs:find("READY 4/5",1,true) and logs:find("invalid XML",1,true))
    print("PASS: reproduced all five obsolete Windows XML rejections; 28 canonical XML resources, Big Oil 36 registrations, rejects same-length altered XML")
end
local ok,err=pcall(run)
restore()
assert(ok,err)
