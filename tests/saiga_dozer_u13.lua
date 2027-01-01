-- Mock the modern equip -> native callback -> action init ordering.
local function deep(t)
    local r={} for k,v in pairs(t) do r[k]=type(v)=="table" and deep(v) or v end return r
end
deep_clone=deep
alive=function(v) return v~=nil and v~=false end
local function row(r)
    return {RELOAD_SPEED=1, FALLOFF={{r=r,dmg_mul=2}}, modern_field=123, melee_retry_delay={1,2}}
end
local shared={HEALTH_INIT=125,headshot_dmg_mul=125/24,ecm_vulnerability=0.1,
    player_health_scaling_mul=2, deathguard=true, damage={explosion_damage_mul=2,modern=9},
    move_speed={stand={walk={fwd=144,strafe=120,bwd=113},run={fwd=360,strafe=300,bwd=355}}},
    weapon={is_shotgun_mag=row(700),is_shotgun_pump=row(800)},
    _u2_weapon_rows={r870=row(900)}}
local saiga={usage="is_shotgun_mag",DAMAGE=5,CLIP_AMMO_MAX=6,NR_CLIPS_MAX=4,AMMO_MAX=24,auto={fire_rate=.14},hold="rifle"}
local green={usage="is_shotgun_pump",DAMAGE=4,CLIP_AMMO_MAX=6,NR_CLIPS_MAX=4,AMMO_MAX=24,auto={fire_rate=.8}}
local very_slow={stand={walk={cbt={fwd=144,strafe=120,bwd=113}},run={cbt={fwd=144,strafe=100,bwd=125}}},
    crouch={walk={cbt={fwd=144,strafe=120,bwd=113}},run={cbt={fwd=144,strafe=100,bwd=125}}},
    panic={walk={cbt={fwd=144,strafe=120,bwd=113}},run={cbt={fwd=144,strafe=100,bwd=125}}}}
tweak_data={character={tank=shared,presets={move_speed={very_slow=very_slow}}},weapon={saiga_npc=saiga,r870_npc=green,npc_melee={fists={damage=2}}}}
CopMovement={
    clbk_inventory=function(self,unit,event)
        if not self._ext_inventory:equipped_unit() then return "native" end
        local w=self._ext_inventory:equipped_unit():base()
        self._reload_speed_multiplier=self._tweak_data.weapon[w:weapon_tweak_data().usage].RELOAD_SPEED
        return "native"
    end,
    post_init=function(self)
        self._tweak_data=self._unit:base()._char_tweak
        self:clbk_inventory(self._unit,"equip")
        self._action_common_data={char_tweak=self._tweak_data,ext_inventory=self._ext_inventory}
        return "post"
    end,
    tweak_data_clbk_reload=function(self)
        self._tweak_data=shared
        self._action_common_data=self._action_common_data or {}
        self._action_common_data.char_tweak=shared
    end
}
CopActionShoot={
    init=function(self,desc,common)
        self._common_data=common
        local w=common.ext_inventory:equipped_unit():base()
        self.chosen=common.char_tweak.weapon[w:weapon_tweak_data().usage]
        return true
    end,
    on_inventory_event=function(self,event)
        return self:init({},self._common_data)
    end
}
local function weapon(id,td,clip,total)
    local w={_name_id=id,_clip=clip or td.CLIP_AMMO_MAX,_total=total or td.AMMO_MAX,
        _max=td.AMMO_MAX,_clip_max=td.CLIP_AMMO_MAX,_damage=td.DAMAGE,
        weapon_tweak_data=function() return td end}
    for _,p in ipairs({{"ammo_max","_max"},{"ammo_total","_total"},{"ammo_max_per_clip","_clip_max"},{"ammo_remaining_in_clip","_clip"}}) do
        local field=p[2]
        w["get_"..p[1]]=function(self) return self[field] end
        w["set_"..p[1]]=function(self,v) self[field]=v end
    end
    return {base=function() return w end},w
end
local function unit(id,w,hp)
    local base={_tweak_table=id,_char_tweak=shared,melee_weapon=function() return "fists" end}
    local damage={_char_tweak=shared,_HEALTH_INIT=125,_health=hp or 125,_health_ratio=(hp or 125)/125,_HEALTH_GRANULARITY=512}
    local inv={weapon=w,equipped_unit=function(self)return self.weapon end}
    local u={base=function() return base end}
    local m=setmetatable({_unit=u,_ext_damage=damage,_ext_inventory=inv},{__index=CopMovement})
    return m,base,damage,inv
end
assert(loadfile("hooks/combat/saiga_dozer_u13.lua"))()
assert(loadfile("hooks/combat/saiga_dozer_u13.lua"))() -- duplicate load safe
assert(loadfile("hooks/combat/copactionshoot.lua"))()
local count=0
local function test(name,fn) fn(); count=count+1; print("PASS "..name) end
local black,bb=weapon("saiga_npc",saiga)
local m,b,d,inv=unit("tank",black)
test("host equip before native reload callback: exact U13 profile and ammo",function()
    assert(m:post_init()=="post")
    assert(b._tweak_table=="tank" and b._char_tweak~=shared and b._char_tweak==m._action_common_data.char_tweak)
    assert(d._HEALTH_INIT==275 and d._health==275 and d._HEALTH_INIT_PRECENT==275/512)
    assert(b._char_tweak.headshot_dmg_mul==275/24 and b._char_tweak.ecm_vulnerability==.85)
    assert(b._char_tweak.damage.explosion_damage_mul==1 and b._char_tweak.damage.modern==9)
    assert(b._char_tweak.melee_weapon_dmg_multiplier==3)
    assert(bb._max==80 and bb._total==80 and bb._clip==20 and bb._clip_max==20 and bb._damage==5)
    assert(bb:weapon_tweak_data().auto.fire_rate==.14 and bb:weapon_tweak_data().hold=="rifle")
    assert(m._reload_speed_multiplier==.5)
    local r=b._char_tweak.weapon.is_shotgun_mag
    assert(r.focus_delay==5 and r.melee_dmg==6 and r.modern_field==123)
    assert(r.FALLOFF[1].dmg_mul==1.75 and r.FALLOFF[4].dmg_mul==1 and r.FALLOFF[2].mode[2]==3/5)
    assert(r.autofire_rounds[1]==6 and r.autofire_rounds[2]==11)
end)
test("green, other NPCs, medics and minigun never acquire profile",function()
    for _,id in ipairs({"tank","tank_medic","tank_mini","gangster","team_ai"}) do
        local w,wb=weapon(id=="tank" and "r870_npc" or "saiga_npc",id=="tank" and green or saiga)
        local other,ob,od=unit(id,w)
        other:post_init()
        assert(ob._char_tweak==shared and od._HEALTH_INIT==125 and wb._clip==6)
    end
    assert(shared.HEALTH_INIT==125 and shared.damage.explosion_damage_mul==2 and shared.weapon.is_shotgun_mag.RELOAD_SPEED==1)
    assert(saiga.CLIP_AMMO_MAX==6 and saiga.AMMO_MAX==24 and green.DAMAGE==4)
end)
test("shoot action uses U13 Saiga row, not U2 pump row",function()
    local action=setmetatable({},{__index=CopActionShoot})
    assert(action:init({},m._action_common_data))
    assert(action.chosen.FALLOFF[1].r==500 and action.chosen.FALLOFF[1].dmg_mul==1.75)
    assert(action:on_inventory_event("equip") and action.chosen.RELOAD_SPEED==.5)
end)
test("duplicate equip/reload never refills or heals; restores existing profile",function()
    bb._clip,bb._total=8,40
    d._health,d._health_ratio=137.5,.5
    local prior=b._char_tweak
    m:clbk_inventory(m._unit,"equip")
    m:tweak_data_clbk_reload()
    assert(bb._clip==8 and bb._total==40 and d._health==137.5 and d._health_ratio==.5)
    assert(b._char_tweak==prior and m._action_common_data.char_tweak==prior)
end)
test("late client equip preserves damage ratio and partial ammo",function()
    local late,lb,ld,li=unit("tank",nil,50)
    late:post_init()
    local w,wb=weapon("saiga_npc",saiga,2,7)
    li.weapon=w
    late:clbk_inventory(late._unit,"equip")
    assert(ld._health==110 and ld._health_ratio==.4 and wb._clip==2 and wb._total==7)
    assert(lb._char_tweak.HEALTH_INIT==275)
end)
test("temporary unequip and weapon switch do not reset health or modify green gun",function()
    inv.weapon=nil
    m:clbk_inventory(m._unit,"unequip")
    assert(d._health==137.5 and b._char_tweak.HEALTH_INIT==275)
    local g,gb=weapon("r870_npc",green)
    inv.weapon=g
    m:clbk_inventory(m._unit,"equip")
    assert(gb._clip==6 and gb._damage==4 and m._reload_speed_multiplier==1)
    inv.weapon=black
    m:clbk_inventory(m._unit,"equip")
    assert(bb._clip==8 and m._reload_speed_multiplier==.5)
end)
test("native very_slow movement profile is per-instance; green retains original speed",function()
    local v=b._char_tweak.move_speed
    assert(v~=very_slow and v.stand~=very_slow.stand and v.stand.run.cbt.fwd==144)
    assert(v.stand.walk.cbt.fwd==144 and v.stand.run.cbt.strafe==100 and v.stand.run.cbt.bwd==125)
    assert(v.crouch.run.cbt.fwd==144 and v.panic.run.cbt.fwd==144)
    assert(shared.move_speed.stand.run.fwd==360)
    v.stand.run.cbt.fwd=99
    assert(very_slow.stand.run.cbt.fwd==144)
    m:tweak_data_clbk_reload()
    assert(b._char_tweak.move_speed.stand.run.cbt.fwd==144)
end)
print(count.." Saiga Bulldozer regressions passed")
