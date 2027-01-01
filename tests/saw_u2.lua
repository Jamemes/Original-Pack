-- Optional native-source comparison:
-- texlua tests/saw_u2.lua <250.1 sawweaponbase.lua> <U2 sawweaponbase.lua>
local path=arg and arg[0] or ""
ModPath=path:match("^(.*[/\\])tests[/\\]") or "./"
math.clamp=function(v,a,b)return math.max(a,math.min(b,v))end
local skill,enemy_slicer=1,false
local synced={}
local player_class={
    upgrade_value=function(_,category,key,default)
        if category=="saw" and key=="lock_damage_multiplier" then return skill end
        return default
    end,
    has_category_upgrade=function(_,cat,key)return cat=="saw" and key=="enemy_slicer" and enemy_slicer end
}
local player=setmetatable({},{__index=player_class})
managers={player=player,network={session=function()
    return {send_to_peers_synched=function(_,name,body,damage)
        assert(name=="sync_body_damage_lock");synced[#synced+1]=damage
    end}
end}}
local damage_bullet={}
InstantBulletBase={on_collision=function(self,ray,weapon,user,damage)
    damage_bullet[#damage_bullet+1]=damage
    return ray.enemy and {type="hurt"} or nil
end}
local lock_damage={}
local function ray(id,has_damage,is_enemy)
    local body={extension=function() return has_damage and {damage={damage_lock=function(_,user,normal,pos,direction,dmg)
        lock_damage[#lock_damage+1]=dmg
    end}} or nil end}
    return {body=body,enemy=is_enemy,unit={damage=function()return has_damage and {} or nil end,
        dead=function()return false end,base=function()return {get_tags=function()return {} end}end,id=function()return id end,
        name=function()return "door" end}}
end
local function load_function(file,signature,next_signature,prefix)
    local f=assert(io.open(file,"rb"));local src=f:read("*a");f:close()
    local a=assert(src:find(signature,1,true));local b=assert(src:find(next_signature,a+1,true))
    assert((loadstring or load)((prefix or "")..src:sub(a,b-1)))()
end
SawWeaponBase={}
SawHit={TAG_DAMAGE_MULTIPLIERS={tank=1.5}}
if arg[1] then
    load_function(arg[1],"function SawHit:on_collision(","function SawHit:play_impact_sound_and_effects(")
else
    -- Native 250.1 collision contract: bullet damage, upgrade, clamp, sync.
    function SawHit:on_collision(r,w,u,d)
        local result=InstantBulletBase.on_collision(self,r,w,u,d)
        if r.unit:damage() and r.body:extension() and r.body:extension().damage then
            local amount=math.clamp(d*managers.player:upgrade_value("saw","lock_damage_multiplier",1),0,200)
            r.body:extension().damage:damage_lock(u,r.normal,r.position,r.direction,amount)
            if r.unit:id()~=-1 then managers.network:session():send_to_peers_synched("sync_body_damage_lock",r.body,amount) end
        end
        return result
    end
end
local current=SawHit.on_collision
local old_collision,old_fire
if arg[2] then
    load_function(arg[2],"function SawHit:on_collision(","function SawHit:play_impact_sound_and_effects(",'local tank_name_server,tank_name_client="green_host","green_husk"\n')
    old_collision=SawHit.on_collision
    SawHit.on_collision=current
    load_function(arg[2],"function SawWeaponBase:fire(","local mvec_to = Vector3()")
    old_fire=SawWeaponBase.fire
end
assert(loadfile(ModPath.."hooks/combat/saw_u2.lua"))()
assert(loadfile(ModPath.."hooks/combat/saw_u2.lua"))()
local count=0
local function test(name,fn)fn();count=count+1;print("PASS "..name)end
test("restores fourfold lock damage and exact skill multipliers with one network event",function()
    for _,mult in ipairs({1,1.2,1.4})do
        skill=mult
        local n=#synced;SawHit:on_collision(ray(1,true),{}, {},2.25)
        assert(math.abs(lock_damage[#lock_damage]-9*mult)<0.0001)
        assert(damage_bullet[#damage_bullet]==2.25 and #synced==n+1 and synced[#synced]==lock_damage[#lock_damage])
        assert(player:upgrade_value("saw","lock_damage_multiplier",1)==mult and rawget(player,"upgrade_value")==nil)
        if old_collision then
            local patched=lock_damage[#lock_damage]
            old_collision(SawHit,ray(1,true),{},{},2.25)
            assert(lock_damage[#lock_damage]==patched,"U2 exact lock damage mismatch")
        end
    end
end)
test("host-only local object and ordinary enemies retain native damage path",function()
    local n=#synced;local l=#lock_damage
    SawHit:on_collision(ray(-1,true),{},{},2.25)
    assert(#synced==n and #lock_damage==l+1)
    local r=SawHit:on_collision(ray(1,false,true),{},{},2.25)
    assert(r.type=="hurt" and #lock_damage==l+1 and damage_bullet[#damage_bullet]==2.25)
end)
test("modern network limit stays in force, no double synchronization",function()
    local n=#synced;SawHit:on_collision(ray(1,true),{},{},1000)
    assert(#synced==n+1 and synced[#synced]==200)
end)
test("collision errors never leak the temporary skill multiplier",function()
    local r=ray(1,true)
    r.body.extension=function()error("simulated lock failure")end
    local ok=pcall(SawHit.on_collision,SawHit,r,{},{},2.25)
    assert(not ok and rawget(player,"upgrade_value")==nil and player:upgrade_value("saw","lock_damage_multiplier",1)==skill)
end)
local function weapon(clip,enemy,hit)
    local w={clip=clip,total=200,_setup={user_unit={}},_alert_events=true,_hit_alert_size=100,_no_hit_alert_size=20,_current_stats={},rays=0}
    w.get_ammo_remaining_in_clip=function(self)return self.clip end
    w.get_ammo_total=function(self)return self.total end
    w.set_ammo_remaining_in_clip=function(self,val)self.clip=val end
    w.set_ammo_total=function(self,val)self.total=val end
    w._fire_raycast=function(self)self.rays=self.rays+1;return {hit_enemy=enemy,rays={1}},hit end
    w._start_sawing_effect=function(self)self.started=true end
    w._stop_sawing_effect=function(self)self.stopped=true end
    w._check_ammo_total=function(self)self.checked=true end
    w._check_alert=function(self)self.alerted=true end
    return setmetatable(w,{__index=SawWeaponBase})
end
local rng=math.random
test("object, ordinary enemy and skilled enemy blade consumption matches U2",function()
    for _,r in ipairs({0.00001,.5,1})do
        math.random=function()return r end
        for _,case in ipairs({{false,false,5},{true,false,15},{true,true,10}}) do
            enemy_slicer=case[2]
            local w=weapon(100,case[1],true)
            w:fire({},{});local cost=case[3]+math.ceil(r*10)
            assert(w.clip==100-cost and w.total==200-cost and w.started and w.checked and w.alerted)
            assert(w._alert_size==100)
            if old_fire then
                local old=weapon(100,case[1],true)
                old_fire(old,{},{})
                assert(old.clip==w.clip and old.total==w.total and old._alert_size==w._alert_size)
            end
        end
    end
end)
test("no contact consumes nothing; empty clip stops, low clip never becomes negative",function()
    local miss=weapon(10,false,false);miss:fire({},{});assert(miss.clip==10 and miss.total==200 and miss.stopped and miss._alert_size==20)
    local empty=weapon(0,false,true);assert(empty:fire({},{})==nil and empty.rays==0)
    local low=weapon(1,false,true);low:fire({},{});assert(low.clip==0 and low.total==185)
end)
math.random=rng
print(count.." saw regression suites passed")
