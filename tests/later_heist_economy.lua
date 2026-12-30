-- Modern native bag and regular post-U2 contract fixtures, extracted from
-- f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6. The overlaid JC/day values
-- are from the recreation's NarrativeTweakData with actual wrapper chains.
local bags = {
 artifact_statue=600,
 black_tablet=600,
 box_unknown=450,
 circuit=150,
 cloaker_cocaine=500,
 cloaker_gold=600,
 cloaker_money=450,
 coke=500,
 coke_pure=700,
 corp_papers=150,
 corp_prototype=700,
 counterfeit_money=350,
 cro_loot=600,
 default=150,
 diamond_necklace=300,
 diamonds=125,
 drk_bomb_part=700,
 drone_control_helmet=700,
 evidence_bag=150,
 expensive_vine=450,
 faberge_egg=600,
 garden_gnome=3,
 gold=600,
 hope_diamond=1400,
 lost_artifact=700,
 mad_master_server_value_1=250,
 mad_master_server_value_2=500,
 mad_master_server_value_3=750,
 mad_master_server_value_4=1000,
 master_server=700,
 masterpiece_painting=600,
 meth=600,
 meth_half=300,
 money=450,
 mus_artifact_bag=150,
 old_wine=300,
 ordinary_wine=150,
 painting=150,
 present=150,
 prototype=700,
 ranc_weapon=700,
 red_diamond=900,
 robot_toy=150,
 rubies=250,
 safe=600,
 samurai_suit=600,
 sandwich=150,
 shells=350,
 toothbrush=150,
 treasure=600,
 turret=700,
 turret_part=350,
 unknown=450,
 vehicle_falcogini=1000,
 vr_headset=300,
 warhead=700,
 weapon=700,
 weapon_glock=350,
 weapon_scar=450,
 weapons=700,
 women_shoes=150,
}
local jobs = {
 family={20,1,125400,312900,519150,725400},
 kosugi={30,1,162400,442400,750400,1058400},
 arm_fac={30,1,162400,442400,750400,1058400},
 arm_par={30,1,162400,442400,750400,1058400},
 arm_hcm={30,1,162400,442400,750400,1058400},
 arm_und={30,1,162400,442400,750400,1058400},
 arm_cro={30,1,162400,442400,750400,1058400},
 arm_for={70,1,310400,960400,1675400,2390400},
 big={60,1,273400,830900,1444150,2057400},
 mia={60,2,483800,1441300,2494550,3547800},
 gallery={20,1,125400,312900,519150,725400},
 hox_wrapper={60,2,483800,1441300,2494550,3547800},
 hox_3={40,1,199400,571900,981650,1391400},
 pines={40,1,199400,571900,981650,1391400},
 cage={30,1,162400,442400,750400,1058400},
 mus={50,1,236400,701400,1212900,1724400},
 crojob1={60,1,273400,830900,1444150,2057400},
 crojob_wrapper={60,1,273400,830900,1444150,2057400},
 rat={60,1,273400,830900,1444150,2057400},
 shoutout_raid={30,1,162400,442400,750400,1058400},
 arena={60,1,273400,830900,1444150,2057400},
 kenaz={70,1,310400,960400,1675400,2390400},
 jolly={30,1,162400,442400,750400,1058400},
 red2={60,1,273400,830900,1444150,2057400},
 dinner={30,1,162400,442400,750400,1058400},
 nail={40,1,199400,571900,981650,1391400},
 cane={10,1,88400,183400,287900,392400},
 pbr={60,1,273400,830900,1444150,2057400},
 pbr2={60,1,273400,830900,1444150,2057400},
 peta={50,2,420800,1220800,2100800,2980800},
 pal={40,1,199400,571900,981650,1391400},
 man={60,1,273400,830900,1444150,2057400},
 mad={50,1,236400,701400,1212900,1724400},
 dark={50,1,236400,701400,1212900,1724400},
 born={60,2,483800,1441300,2494550,3547800},
 friend={60,1,273400,830900,1444150,2057400},
 flat={40,1,199400,571900,981650,1391400},
 help={40,1,199400,571900,981650,1391400},
 haunted={10,1,88400,183400,287900,392400},
 spa={50,1,236400,701400,1212900,1724400},
 fish={60,1,273400,830900,1444150,2057400},
 moon={40,1,199400,571900,981650,1391400},
 run={50,1,236400,701400,1212900,1724400},
 glace={50,1,236400,701400,1212900,1724400},
 dah={30,1,162400,442400,750400,1058400},
 rvd={60,2,483800,1441300,2494550,3547800},
 hvh={50,1,236400,701400,1212900,1724400},
 wwh={50,1,236400,701400,1212900,1724400},
 brb={10,1,88400,183400,287900,392400},
 tag_wrapper={60,1,273400,830900,1444150,2057400},
 des={60,1,273400,830900,1444150,2057400},
 nmh={60,1,273400,830900,1444150,2057400},
 sah={60,1,273400,830900,1444150,2057400},
 vit={70,1,310400,960400,1675400,2390400},
 bph={70,1,310400,960400,1675400,2390400},
 mex={60,1,273400,830900,1444150,2057400},
 mex_cooking={50,1,236400,701400,1212900,1724400},
 bex={60,1,273400,830900,1444150,2057400},
 pex={70,1,310400,960400,1675400,2390400},
 fex_wrapper={60,1,273400,830900,1444150,2057400},
 chas={60,1,273400,830900,1444150,2057400},
 sand={60,1,273400,830900,1444150,2057400},
 chca={70,1,310400,960400,1675400,2390400},
 pent={70,1,310400,960400,1675400,2390400},
 ranc={70,1,310400,960400,1675400,2390400},
 trai={70,1,310400,960400,1675400,2390400},
 corp={80,1,310400,960400,1675400,2390400},
 deep={80,1,310400,960400,1675400,2390400},
 auc={80,1,310400,960400,1675400,2390400},
 roberts={40,1,199400,571900,981650,1391400},
}

math.round=function(v)return math.floor(v+0.5)end
math.lerp=function(a,b,x)return a+(b-a)*x end
math.pow=math.pow or function(a,b)return a^b end
MoneyTweakData={init=function()end}
Hooks={PostHook=function(_,cls,key,id,fn)local native=cls[key];cls[key]=function(self,...)native(self,...);fn(self,...)end end}
dofile("hooks/economy/moneytweakdata.lua")
local td={difficulty_multiplier={4,9,12,20,35,40,45},difficulty_multiplier_payout={1,2,5,10,11,13,14},bag_values={},small_loot={slot_machine_payout=250000,spawn_bucket_of_money=200000}}
for id in pairs(bags) do td.bag_values[id]=9999 end
MoneyTweakData.init(td)
for id,value in pairs(bags)do assert(td.bag_values[id]==value,id)end
assert(td.bag_values.meth_half==td.bag_values.meth/2)
assert(td.bag_values.cloaker_money==td.bag_values.money)
assert(td.bag_values.cloaker_gold==td.bag_values.gold)
assert(td.bag_values.cloaker_cocaine==td.bag_values.coke)
assert(td.small_loot.slot_machine_payout==22000 and td.small_loot.spawn_bucket_of_money==10000)
MoneyManager={}
dofile("hooks/economy/moneymanager.lua")
local money=setmetatable({},{__index=MoneyManager})
local level=100
managers={experience={current_level=function()return level end}}
tweak_data={money_manager=td,narrative={}}
function tweak_data.narrative:job_data(id)return jobs[id] and {jc=jobs[id][1]} end
function tweak_data.narrative:job_chain(id)return {{}} end -- native variation placeholder
function tweak_data.narrative:u2_display_job_chain(id)
 local chain={};for i=1,jobs[id][2] do chain[i]={level_id=id..i} end;return chain
end
local n=0
for id,r in pairs(jobs)do
 for risk=0,3 do
  local total,base,bonus=money:get_money_by_job(id,risk+1)
  assert(total==r[3+risk] and total==base+bonus,id..":"..risk)
  assert(money:get_cost_of_premium_contract(id,risk+2)==0)
  n=n+1
 end
end
-- Preserve uncapped count and original final-day rule for later jobs; 30 bags
-- must pay exactly five times a six-bag payload, excluding fixed contract pay.
local function payout(raw,last)
 return select(7,money:get_money_by_params({job_stars=7,difficulty_stars=3,bonus_bags_value=raw,mandatory_bags_value=0,vehicle_value=0,small_value=0,num_winners=1,on_last_stage=last}))
end
local fixed=payout(0,true)
assert(payout(30*td.bag_values.money,true)-fixed==5*(payout(6*td.bag_values.money,true)-fixed))
assert(payout(30*td.bag_values.money,false)==payout(0,false))
level=20
assert(payout(0,true)<fixed)
print("PASS: "..n.." later-contract difficulty quotes; all bag classes, wrapper day counts, level penalty and unlimited final loot")
