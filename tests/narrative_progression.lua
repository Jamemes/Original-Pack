-- Run from the mod root with Lua 5.1/LuaJIT or texlua.
-- Fixture IDs and original metadata are derived from the source commits used by the port.
local stream=assert(io.open("lib/managers/crimenetmanager.lua", "rb"))
local crime=stream:read("*a")
stream:close()
local load_chunk = loadstring or load
assert(load_chunk(crime))
local function run_section(from,to)
	local start=assert(crime:find(from,1,true))
	local finish=to and assert(crime:find(to,start+1,true))-1 or #crime
	assert(load_chunk(crime:sub(start,finish)))()
end
local jobs, idx = {}, {"jewelry_store","four_stores","nightclub","mallcrasher","ukrainian_job_prof","branchbank_deposit","branchbank_cash","branchbank_prof","branchbank_gold_prof","firestarter","alex","watchdogs_wrapper","watchdogs","watchdogs_night","framing_frame","welcome_to_the_jungle_wrapper_prof","welcome_to_the_jungle_prof","welcome_to_the_jungle_night_prof","family","election_day","kosugi","arm_fac","arm_par","arm_hcm","arm_und","arm_cro","arm_for","big","mia","gallery","hox","hox_xmas","hox_wrapper","hox_3","pines","cage","mus","crojob1","crojob_wrapper","crojob2","crojob2_night","rat","shoutout_raid","arena","kenaz","jolly","red2","dinner","nail","cane","pbr","pbr2","peta","pal","man","mad","dark","born","chill","chill_combat","friend","flat","help","haunted","spa","fish","moon","run","glace","dah","rvd","crime_spree","hvh","wwh","brb","tag","tag_xmas","tag_wrapper","des","nmh","sah","skm_mus","skm_red2","skm_run","skm_watchdogs_stage2","skm_cas","skm_big2","skm_mallcrasher","skm_arena","skm_bex","vit","bph","mex","mex_cooking","bex","pex","fex","fex_xmas","fex_wrapper","chas","sand","chca","pent","ranc","trai","corp","deep","auc","roberts"}
jobs["jewelry_store"] = {jc=10,contact="bain",asset={},dlc="preserve",chain={{level_id="jewelry_store"}}}
jobs["four_stores"] = {jc=20,contact="vlad",asset={},dlc="preserve",chain={{level_id="four_stores"}}}
jobs["nightclub"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="nightclub"}}}
jobs["mallcrasher"] = {jc=20,contact="vlad",asset={},dlc="preserve",chain={{level_id="mallcrasher"}}}
jobs["ukrainian_job_prof"] = {jc=20,contact="vlad",asset={},dlc="preserve",chain={{level_id="ukrainian_job_prof"}}}
jobs["branchbank_deposit"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="branchbank_deposit"}}}
jobs["branchbank_cash"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="branchbank_cash"}}}
jobs["branchbank_prof"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="branchbank_prof"}}}
jobs["branchbank_gold_prof"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="branchbank_gold_prof"}}}
jobs["firestarter"] = {jc=50,contact="hector",asset={},dlc="preserve",chain={{level_id="firestarter"}}}
jobs["alex"] = {jc=40,contact="hector",asset={},dlc="preserve",chain={{level_id="alex"}}}
jobs["watchdogs_wrapper"] = {jc=50,contact="hector",asset={},dlc="preserve",chain={{level_id="watchdogs_wrapper"}}}
jobs["watchdogs"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="watchdogs"}}}
jobs["watchdogs_night"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="watchdogs_night"}}}
jobs["framing_frame"] = {jc=50,contact="the_elephant",asset={},dlc="preserve",chain={{level_id="framing_frame"}}}
jobs["welcome_to_the_jungle_wrapper_prof"] = {jc=70,contact="the_elephant",asset={},dlc="preserve",chain={{level_id="welcome_to_the_jungle_wrapper_prof"}}}
jobs["welcome_to_the_jungle_prof"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="welcome_to_the_jungle_prof"}}}
jobs["welcome_to_the_jungle_night_prof"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="welcome_to_the_jungle_night_prof"}}}
jobs["family"] = {jc=20,contact="bain",asset={},dlc="preserve",chain={{level_id="family"}}}
jobs["election_day"] = {jc=40,contact="the_elephant",asset={},dlc="preserve",chain={{level_id="election_day"}}}
jobs["kosugi"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="kosugi"}}}
jobs["arm_fac"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_fac"}}}
jobs["arm_par"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_par"}}}
jobs["arm_hcm"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_hcm"}}}
jobs["arm_und"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_und"}}}
jobs["arm_cro"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_cro"}}}
jobs["arm_for"] = {jc=70,contact="bain",asset={},dlc="preserve",chain={{level_id="arm_for"}}}
jobs["big"] = {jc=60,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="big"}}}
jobs["mia"] = {jc=60,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="mia"}}}
jobs["gallery"] = {jc=20,contact="bain",asset={},dlc="preserve",chain={{level_id="gallery"}}}
jobs["hox"] = {jc=60,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="hox"}}}
jobs["hox_xmas"] = {jc=60,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="hox_xmas"}}}
jobs["hox_wrapper"] = {jc=0,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="hox_wrapper"}}}
jobs["hox_3"] = {jc=40,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="hox_3"}}}
jobs["pines"] = {jc=40,contact="vlad",asset={},dlc="preserve",chain={{level_id="pines"}}}
jobs["cage"] = {jc=30,contact="bain",asset={},dlc="preserve",chain={{level_id="cage"}}}
jobs["mus"] = {jc=50,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="mus"}}}
jobs["crojob1"] = {jc=60,contact="the_butcher",asset={},dlc="preserve",chain={{level_id="crojob1"}}}
jobs["crojob_wrapper"] = {jc=60,contact="the_butcher",asset={},dlc="preserve",chain={{level_id="crojob_wrapper"}}}
jobs["crojob2"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="crojob2"}}}
jobs["crojob2_night"] = {jc=nil,contact=nil,asset={},dlc="preserve",chain={{level_id="crojob2_night"}}}
jobs["rat"] = {jc=60,contact="bain",asset={},dlc="preserve",chain={{level_id="rat"}}}
jobs["shoutout_raid"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="shoutout_raid"}}}
jobs["arena"] = {jc=60,contact="bain",asset={},dlc="preserve",chain={{level_id="arena"}}}
jobs["kenaz"] = {jc=70,contact="the_dentist",asset={},dlc="preserve",chain={{level_id="kenaz"}}}
jobs["jolly"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="jolly"}}}
jobs["red2"] = {jc=60,contact="classic",asset={},dlc="preserve",chain={{level_id="red2"}}}
jobs["dinner"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="dinner"}}}
jobs["nail"] = {jc=30,contact="events",asset={},dlc="preserve",chain={{level_id="nail"}}}
jobs["cane"] = {jc=10,contact="vlad",asset={},dlc="preserve",chain={{level_id="cane"}}}
jobs["pbr"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="pbr"}}}
jobs["pbr2"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="pbr2"}}}
jobs["peta"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="peta"}}}
jobs["pal"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="pal"}}}
jobs["man"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="man"}}}
jobs["mad"] = {jc=30,contact="jimmy",asset={},dlc="preserve",chain={{level_id="mad"}}}
jobs["dark"] = {jc=30,contact="jimmy",asset={},dlc="preserve",chain={{level_id="dark"}}}
jobs["born"] = {jc=30,contact="the_elephant",asset={},dlc="preserve",chain={{level_id="born"}}}
jobs["chill"] = {jc=30,contact="hoxton",asset={},dlc="preserve",chain={{level_id="chill"}}}
jobs["chill_combat"] = {jc=30,contact="hoxton",asset={},dlc="preserve",chain={{level_id="chill_combat"}}}
jobs["friend"] = {jc=30,contact="the_butcher",asset={},dlc="preserve",chain={{level_id="friend"}}}
jobs["flat"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="flat"}}}
jobs["help"] = {jc=30,contact="events",asset={},dlc="preserve",chain={{level_id="help"}}}
jobs["haunted"] = {jc=10,contact="events",asset={},dlc="preserve",chain={{level_id="haunted"}}}
jobs["spa"] = {jc=30,contact="the_continental",asset={},dlc="preserve",chain={{level_id="spa"}}}
jobs["fish"] = {jc=30,contact="the_continental",asset={},dlc="preserve",chain={{level_id="fish"}}}
jobs["moon"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="moon"}}}
jobs["run"] = {jc=50,contact="classic",asset={},dlc="preserve",chain={{level_id="run"}}}
jobs["glace"] = {jc=50,contact="classic",asset={},dlc="preserve",chain={{level_id="glace"}}}
jobs["dah"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="dah"}}}
jobs["rvd"] = {jc=60,contact="bain",asset={},dlc="preserve",chain={{level_id="rvd"}}}
jobs["crime_spree"] = {jc=0,contact="hoxton",asset={},dlc="preserve",chain={{level_id="crime_spree"}}}
jobs["hvh"] = {jc=30,contact="events",asset={},dlc="preserve",chain={{level_id="hvh"}}}
jobs["wwh"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="wwh"}}}
jobs["brb"] = {jc=10,contact="locke",asset={},dlc="preserve",chain={{level_id="brb"}}}
jobs["tag"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="tag"}}}
jobs["tag_xmas"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="tag_xmas"}}}
jobs["tag_wrapper"] = {jc=nil,contact="locke",asset={},dlc="preserve",chain={{level_id="tag_wrapper"}}}
jobs["des"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="des"}}}
jobs["nmh"] = {jc=30,contact="classic",asset={},dlc="preserve",chain={{level_id="nmh"}}}
jobs["sah"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="sah"}}}
jobs["skm_mus"] = {jc=50,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_mus"}}}
jobs["skm_red2"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_red2"}}}
jobs["skm_run"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_run"}}}
jobs["skm_watchdogs_stage2"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_watchdogs_stage2"}}}
jobs["skm_cas"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_cas"}}}
jobs["skm_big2"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_big2"}}}
jobs["skm_mallcrasher"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_mallcrasher"}}}
jobs["skm_arena"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_arena"}}}
jobs["skm_bex"] = {jc=60,contact="skirmish",asset={},dlc="preserve",chain={{level_id="skm_bex"}}}
jobs["vit"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="vit"}}}
jobs["bph"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="bph"}}}
jobs["mex"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="mex"}}}
jobs["mex_cooking"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="mex_cooking"}}}
jobs["bex"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="bex"}}}
jobs["pex"] = {jc=30,contact="locke",asset={},dlc="preserve",chain={{level_id="pex"}}}
jobs["fex"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="fex"}}}
jobs["fex_xmas"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="fex_xmas"}}}
jobs["fex_wrapper"] = {jc=nil,contact="vlad",asset={},dlc="preserve",chain={{level_id="fex_wrapper"}}}
jobs["chas"] = {jc=30,contact="jiufeng",asset={},dlc="preserve",chain={{level_id="chas"}}}
jobs["sand"] = {jc=30,contact="jiufeng",asset={},dlc="preserve",chain={{level_id="sand"}}}
jobs["chca"] = {jc=30,contact="vlad",asset={},dlc="preserve",chain={{level_id="chca"}}}
jobs["pent"] = {jc=30,contact="shayu",asset={},dlc="preserve",chain={{level_id="pent"}}}
jobs["ranc"] = {jc=30,contact="mcshay",asset={},dlc="preserve",chain={{level_id="ranc"}}}
jobs["trai"] = {jc=30,contact="mcshay",asset={},dlc="preserve",chain={{level_id="trai"}}}
jobs["corp"] = {jc=30,contact="blaine",asset={},dlc="preserve",chain={{level_id="corp"}}}
jobs["deep"] = {jc=30,contact="blaine",asset={},dlc="preserve",chain={{level_id="deep"}}}
jobs["auc"] = {jc=50,contact="bain",asset={},dlc="preserve",chain={{level_id="auc"}}}
jobs["roberts"] = {jc=40,contact="bain",asset={},dlc="preserve",chain={{level_id="roberts"}}}
jobs["firestarter"] = jobs["firestarter"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="firestarter"}}}
jobs["firestarter_prof"] = jobs["firestarter_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="firestarter_prof"}}}
jobs["alex"] = jobs["alex"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="alex"}}}
jobs["alex_prof"] = jobs["alex_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="alex_prof"}}}
jobs["welcome_to_the_jungle"] = jobs["welcome_to_the_jungle"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="welcome_to_the_jungle"}}}
jobs["welcome_to_the_jungle_prof"] = jobs["welcome_to_the_jungle_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="welcome_to_the_jungle_prof"}}}
jobs["framing_frame"] = jobs["framing_frame"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="framing_frame"}}}
jobs["framing_frame_prof"] = jobs["framing_frame_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="framing_frame_prof"}}}
jobs["watchdogs"] = jobs["watchdogs"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="watchdogs"}}}
jobs["watchdogs_prof"] = jobs["watchdogs_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="watchdogs_prof"}}}
jobs["nightclub"] = jobs["nightclub"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="nightclub"}}}
jobs["nightclub_prof"] = jobs["nightclub_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="nightclub_prof"}}}
jobs["ukrainian_job"] = jobs["ukrainian_job"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="ukrainian_job"}}}
jobs["ukrainian_job_prof"] = jobs["ukrainian_job_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="ukrainian_job_prof"}}}
jobs["jewelry_store"] = jobs["jewelry_store"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="jewelry_store"}}}
jobs["jewelry_store_prof"] = jobs["jewelry_store_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="jewelry_store_prof"}}}
jobs["four_stores"] = jobs["four_stores"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="four_stores"}}}
jobs["four_stores_prof"] = jobs["four_stores_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="four_stores_prof"}}}
jobs["mallcrasher"] = jobs["mallcrasher"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="mallcrasher"}}}
jobs["mallcrasher_prof"] = jobs["mallcrasher_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="mallcrasher_prof"}}}
jobs["branchbank"] = jobs["branchbank"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank"}}}
jobs["branchbank_prof"] = jobs["branchbank_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_prof"}}}
jobs["branchbank_deposit"] = jobs["branchbank_deposit"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_deposit"}}}
jobs["branchbank_deposit_prof"] = jobs["branchbank_deposit_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_deposit_prof"}}}
jobs["branchbank_cash"] = jobs["branchbank_cash"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_cash"}}}
jobs["branchbank_cash_prof"] = jobs["branchbank_cash_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_cash_prof"}}}
jobs["branchbank_gold"] = jobs["branchbank_gold"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_gold"}}}
jobs["branchbank_gold_prof"] = jobs["branchbank_gold_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="branchbank_gold_prof"}}}
jobs["election_day"] = jobs["election_day"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="election_day"}}}
jobs["election_day_prof"] = jobs["election_day_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="election_day_prof"}}}
jobs["safehouse"] = jobs["safehouse"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="safehouse"}}}
jobs["escape_chain_test"] = jobs["escape_chain_test"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="escape_chain_test"}}}
jobs["escape_chain_test_prof"] = jobs["escape_chain_test_prof"] or {jc=99,region="old-placeholder",asset={},dlc="preserve",chain={{level_id="escape_chain_test_prof"}}}
jobs.watchdogs_wrapper.job_wrapper={"watchdogs","watchdogs_night"}
jobs.watchdogs_wrapper.variation_wrapper={{id="watchdogs_wrapper"},{id="watchdogs"},{id="watchdogs_night"}}
jobs.watchdogs_wrapper.chain={{}}
jobs.watchdogs.chain={{level_id="watchdogs_1"},{level_id="watchdogs_2"}}
jobs.watchdogs_night.chain={{level_id="watchdogs_1_night"},{level_id="watchdogs_2_day"}}
jobs.watchdogs.wrapped_to_job="watchdogs_wrapper"
jobs.hox_wrapper.variation_wrapper={{id="hox"}}
jobs.hox_wrapper.chain={{}}
jobs.hox.chain={{level_id="hox_1"},{level_id="hox_2"}}
jobs.tag_wrapper.variation_wrapper={{id="tag_wrapper"},{id="tag"}}
jobs.tag_wrapper.chain={{}}
jobs.tag.chain={{level_id="tag"}}
jobs.framing_frame_prof.professional=true
jobs.firestarter_prof.professional=true
jobs.alex_prof.professional=true
jobs.ukrainian_job_prof.professional=true
local refs={}
for id,j in pairs(jobs) do refs[id]=j end
local n
NarrativeTweakData={}
function NarrativeTweakData:init()
	self.jobs=jobs;self._jobs_index=idx
end
function NarrativeTweakData:job_data(id, unique)
	local j=self.jobs[id]
	if j and j.wrapped_to_job and not unique then return self.jobs[j.wrapped_to_job] end
	return j
end
function NarrativeTweakData:job_chain(id)
	local j=self.jobs[id]
	if not j then return {} end
	if j.job_wrapper then return self.jobs[j.job_wrapper[1]].chain end
	return j.chain or {}
end
function NarrativeTweakData:is_job_locked(id) return id=="native_locked" end
Hooks={}
function Hooks:PostHook(cl, method, id, callback)
	local before=cl[method]
	cl[method]=function(self,...) before(self,...); callback(self,...) end
end
local lvl=0
managers={experience={current_level=function() return lvl end}}
ModPath="./"
dofile("hooks/narrative/progression.lua")

n=setmetatable({}, {__index=NarrativeTweakData})
n:init()
assert(n._jobs_index==idx)
for id,j in pairs(refs) do assert(n.jobs[id]==j and j.dlc=="preserve" and j.asset~=nil) end
assert(n.jobs["firestarter"].jc==50); assert(n.jobs["firestarter"].region==nil)
assert(n.jobs["firestarter_prof"].jc==70); assert(n.jobs["firestarter_prof"].region=="professional")
assert(n.jobs["alex"].jc==50); assert(n.jobs["alex"].region==nil)
assert(n.jobs["alex_prof"].jc==70); assert(n.jobs["alex_prof"].region=="professional")
assert(n.jobs["welcome_to_the_jungle"].jc==50); assert(n.jobs["welcome_to_the_jungle"].region==nil)
assert(n.jobs["welcome_to_the_jungle_prof"].jc==70); assert(n.jobs["welcome_to_the_jungle_prof"].region=="professional")
assert(n.jobs["framing_frame"].jc==40); assert(n.jobs["framing_frame"].region==nil)
assert(n.jobs["framing_frame_prof"].jc==60); assert(n.jobs["framing_frame_prof"].region=="professional")
assert(n.jobs["watchdogs"].jc==40); assert(n.jobs["watchdogs"].region=="dock")
assert(n.jobs["watchdogs_prof"].jc==60); assert(n.jobs["watchdogs_prof"].region=="professional")
assert(n.jobs["nightclub"].jc==30); assert(n.jobs["nightclub"].region=="street")
assert(n.jobs["nightclub_prof"].jc==40); assert(n.jobs["nightclub_prof"].region=="professional")
assert(n.jobs["ukrainian_job"].jc==30); assert(n.jobs["ukrainian_job"].region=="street")
assert(n.jobs["ukrainian_job_prof"].jc==30); assert(n.jobs["ukrainian_job_prof"].region=="professional")
assert(n.jobs["jewelry_store"].jc==10); assert(n.jobs["jewelry_store"].region=="street")
assert(n.jobs["jewelry_store_prof"].jc==20); assert(n.jobs["jewelry_store_prof"].region=="professional")
assert(n.jobs["four_stores"].jc==10); assert(n.jobs["four_stores"].region=="street")
assert(n.jobs["four_stores_prof"].jc==20); assert(n.jobs["four_stores_prof"].region=="professional")
assert(n.jobs["mallcrasher"].jc==20); assert(n.jobs["mallcrasher"].region=="street")
assert(n.jobs["mallcrasher_prof"].jc==30); assert(n.jobs["mallcrasher_prof"].region=="professional")
assert(n.jobs["branchbank"].jc==40); assert(n.jobs["branchbank"].region=="street")
assert(n.jobs["branchbank_prof"].jc==40); assert(n.jobs["branchbank_prof"].region=="professional")
assert(n.jobs["branchbank_deposit"].jc==30); assert(n.jobs["branchbank_deposit"].region=="street")
assert(n.jobs["branchbank_deposit_prof"].jc==40); assert(n.jobs["branchbank_deposit_prof"].region=="professional")
assert(n.jobs["branchbank_cash"].jc==30); assert(n.jobs["branchbank_cash"].region=="street")
assert(n.jobs["branchbank_cash_prof"].jc==40); assert(n.jobs["branchbank_cash_prof"].region=="professional")
assert(n.jobs["branchbank_gold"].jc==30); assert(n.jobs["branchbank_gold"].region=="street")
assert(n.jobs["branchbank_gold_prof"].jc==30); assert(n.jobs["branchbank_gold_prof"].region=="professional")
assert(n.jobs["election_day"].jc==50); assert(n.jobs["election_day"].region==nil)
assert(n.jobs["election_day_prof"].jc==60); assert(n.jobs["election_day_prof"].region=="professional")
assert(n.jobs["safehouse"].jc==5); assert(n.jobs["safehouse"].region==nil)
assert(n.jobs["escape_chain_test"].jc==20); assert(n.jobs["escape_chain_test"].region==nil)
assert(n.jobs["escape_chain_test_prof"].jc==50); assert(n.jobs["escape_chain_test_prof"].region==nil)
assert(n.jobs["family"].jc==20); assert(n.jobs["family"]._u2_unlock_level==0)
assert(n.jobs["gallery"].jc==20); assert(n.jobs["gallery"]._u2_unlock_level==0)
assert(n.jobs["cane"].jc==10); assert(n.jobs["cane"]._u2_unlock_level==0)
assert(n.jobs["haunted"].jc==10); assert(n.jobs["haunted"]._u2_unlock_level==0)
assert(n.jobs["brb"].jc==10); assert(n.jobs["brb"]._u2_unlock_level==0)
assert(n.jobs["arm_fac"].jc==30); assert(n.jobs["arm_fac"]._u2_unlock_level==10)
assert(n.jobs["arm_par"].jc==30); assert(n.jobs["arm_par"]._u2_unlock_level==10)
assert(n.jobs["arm_hcm"].jc==30); assert(n.jobs["arm_hcm"]._u2_unlock_level==10)
assert(n.jobs["arm_und"].jc==30); assert(n.jobs["arm_und"]._u2_unlock_level==10)
assert(n.jobs["arm_cro"].jc==30); assert(n.jobs["arm_cro"]._u2_unlock_level==10)
assert(n.jobs["kosugi"].jc==30); assert(n.jobs["kosugi"]._u2_unlock_level==10)
assert(n.jobs["roberts"].jc==40); assert(n.jobs["roberts"]._u2_unlock_level==10)
assert(n.jobs["cage"].jc==30); assert(n.jobs["cage"]._u2_unlock_level==10)
assert(n.jobs["jolly"].jc==30); assert(n.jobs["jolly"]._u2_unlock_level==10)
assert(n.jobs["dinner"].jc==30); assert(n.jobs["dinner"]._u2_unlock_level==10)
assert(n.jobs["dah"].jc==30); assert(n.jobs["dah"]._u2_unlock_level==10)
assert(n.jobs["pines"].jc==40); assert(n.jobs["pines"]._u2_unlock_level==20)
assert(n.jobs["shoutout_raid"].jc==30); assert(n.jobs["shoutout_raid"]._u2_unlock_level==20)
assert(n.jobs["hox_3"].jc==40); assert(n.jobs["hox_3"]._u2_unlock_level==20)
assert(n.jobs["nail"].jc==40); assert(n.jobs["nail"]._u2_unlock_level==20)
assert(n.jobs["help"].jc==40); assert(n.jobs["help"]._u2_unlock_level==20)
assert(n.jobs["moon"].jc==40); assert(n.jobs["moon"]._u2_unlock_level==20)
assert(n.jobs["flat"].jc==40); assert(n.jobs["flat"]._u2_unlock_level==20)
assert(n.jobs["pal"].jc==40); assert(n.jobs["pal"]._u2_unlock_level==20)
assert(n.jobs["big"].jc==60); assert(n.jobs["big"]._u2_unlock_level==30)
assert(n.jobs["mia"].jc==60); assert(n.jobs["mia"]._u2_unlock_level==30)
assert(n.jobs["hox"].jc==60); assert(n.jobs["hox"]._u2_unlock_level==30)
assert(n.jobs["hox_xmas"].jc==60); assert(n.jobs["hox_xmas"]._u2_unlock_level==30)
assert(n.jobs["hox_wrapper"].jc==60); assert(n.jobs["hox_wrapper"]._u2_unlock_level==30)
assert(n.jobs["mus"].jc==50); assert(n.jobs["mus"]._u2_unlock_level==30)
assert(n.jobs["red2"].jc==60); assert(n.jobs["red2"]._u2_unlock_level==30)
assert(n.jobs["arena"].jc==60); assert(n.jobs["arena"]._u2_unlock_level==30)
assert(n.jobs["run"].jc==50); assert(n.jobs["run"]._u2_unlock_level==30)
assert(n.jobs["glace"].jc==50); assert(n.jobs["glace"]._u2_unlock_level==30)
assert(n.jobs["rat"].jc==60); assert(n.jobs["rat"]._u2_unlock_level==30)
assert(n.jobs["arm_for"].jc==70); assert(n.jobs["arm_for"]._u2_unlock_level==40)
assert(n.jobs["kenaz"].jc==70); assert(n.jobs["kenaz"]._u2_unlock_level==40)
assert(n.jobs["crojob1"].jc==60); assert(n.jobs["crojob1"]._u2_unlock_level==40)
assert(n.jobs["crojob_wrapper"].jc==60); assert(n.jobs["crojob_wrapper"]._u2_unlock_level==40)
assert(n.jobs["crojob2"].jc==60); assert(n.jobs["crojob2"]._u2_unlock_level==40)
assert(n.jobs["crojob2_night"].jc==60); assert(n.jobs["crojob2_night"]._u2_unlock_level==40)
assert(n.jobs["pbr"].jc==60); assert(n.jobs["pbr"]._u2_unlock_level==40)
assert(n.jobs["pbr2"].jc==60); assert(n.jobs["pbr2"]._u2_unlock_level==40)
assert(n.jobs["rvd"].jc==60); assert(n.jobs["rvd"]._u2_unlock_level==40)
assert(n.jobs["born"].jc==60); assert(n.jobs["born"]._u2_unlock_level==40)
assert(n.jobs["mad"].jc==50); assert(n.jobs["mad"]._u2_unlock_level==40)
assert(n.jobs["dark"].jc==50); assert(n.jobs["dark"]._u2_unlock_level==40)
assert(n.jobs["peta"].jc==50); assert(n.jobs["peta"]._u2_unlock_level==50)
assert(n.jobs["man"].jc==60); assert(n.jobs["man"]._u2_unlock_level==50)
assert(n.jobs["friend"].jc==60); assert(n.jobs["friend"]._u2_unlock_level==50)
assert(n.jobs["spa"].jc==50); assert(n.jobs["spa"]._u2_unlock_level==50)
assert(n.jobs["fish"].jc==60); assert(n.jobs["fish"]._u2_unlock_level==50)
assert(n.jobs["wwh"].jc==50); assert(n.jobs["wwh"]._u2_unlock_level==50)
assert(n.jobs["hvh"].jc==50); assert(n.jobs["hvh"]._u2_unlock_level==50)
assert(n.jobs["mex_cooking"].jc==50); assert(n.jobs["mex_cooking"]._u2_unlock_level==50)
assert(n.jobs["nmh"].jc==60); assert(n.jobs["nmh"]._u2_unlock_level==50)
assert(n.jobs["tag"].jc==60); assert(n.jobs["tag"]._u2_unlock_level==60)
assert(n.jobs["tag_xmas"].jc==60); assert(n.jobs["tag_xmas"]._u2_unlock_level==60)
assert(n.jobs["tag_wrapper"].jc==60); assert(n.jobs["tag_wrapper"]._u2_unlock_level==60)
assert(n.jobs["des"].jc==60); assert(n.jobs["des"]._u2_unlock_level==60)
assert(n.jobs["sah"].jc==60); assert(n.jobs["sah"]._u2_unlock_level==60)
assert(n.jobs["mex"].jc==60); assert(n.jobs["mex"]._u2_unlock_level==60)
assert(n.jobs["bex"].jc==60); assert(n.jobs["bex"]._u2_unlock_level==60)
assert(n.jobs["pex"].jc==70); assert(n.jobs["pex"]._u2_unlock_level==60)
assert(n.jobs["vit"].jc==70); assert(n.jobs["vit"]._u2_unlock_level==70)
assert(n.jobs["bph"].jc==70); assert(n.jobs["bph"]._u2_unlock_level==70)
assert(n.jobs["fex"].jc==60); assert(n.jobs["fex"]._u2_unlock_level==70)
assert(n.jobs["fex_xmas"].jc==60); assert(n.jobs["fex_xmas"]._u2_unlock_level==70)
assert(n.jobs["fex_wrapper"].jc==60); assert(n.jobs["fex_wrapper"]._u2_unlock_level==70)
assert(n.jobs["chas"].jc==60); assert(n.jobs["chas"]._u2_unlock_level==70)
assert(n.jobs["sand"].jc==60); assert(n.jobs["sand"]._u2_unlock_level==70)
assert(n.jobs["chca"].jc==70); assert(n.jobs["chca"]._u2_unlock_level==70)
assert(n.jobs["pent"].jc==70); assert(n.jobs["pent"]._u2_unlock_level==70)
assert(n.jobs["ranc"].jc==70); assert(n.jobs["ranc"]._u2_unlock_level==80)
assert(n.jobs["trai"].jc==70); assert(n.jobs["trai"]._u2_unlock_level==80)
assert(n.jobs["corp"].jc==80); assert(n.jobs["corp"]._u2_unlock_level==80)
assert(n.jobs["deep"].jc==80); assert(n.jobs["deep"]._u2_unlock_level==90)
assert(n.jobs["auc"].jc==80); assert(n.jobs["auc"]._u2_unlock_level==90)
assert(n.jobs.watchdogs_wrapper.jc==40)
assert(n.jobs.watchdogs_night.jc==40)
assert(n.jobs.watchdogs_night.chain[1].level_id=="watchdogs_1" and n.jobs.watchdogs_night.chain[2].level_id=="watchdogs_2")
assert(n.jobs.watchdogs_night.chain~=n.jobs.watchdogs.chain)
assert(n.jobs.welcome_to_the_jungle_wrapper_prof.jc==70)
local max={50,70,80,90,100,100,100,100,100,100}
for i=1,10 do assert(n.STARS[i].jcs[1]==max[i]);assert(n.INFAMY_STARS[i].jcs[1]==max[i]);assert(n:get_jcs_from_stars(i,true)[1]==max[i]) end
assert(n:u2_job_unlock_level("jewelry_store")==0)
assert(n:u2_job_unlock_level("firestarter_prof")==20)
assert(n:u2_job_unlock_level("framing_frame_prof")==10)
assert(n:is_job_locked("firestarter_prof"))
lvl=20
assert(not n:is_job_locked("firestarter_prof"))
lvl=89
assert(n:is_job_locked("deep"))
lvl=90
assert(not n:is_job_locked("deep"))
lvl=0
assert(n:is_job_locked("deep"))
assert(n:is_job_locked("native_locked"))
-- A native multiplayer search or join checks this same engine method.
-- Host progression must not become a remote lobby restriction (native
-- refusal 5 is displayed as "not available in VR").
tweak_data={narrative=n}
local now_joining=true
local function actual_native_check(self, friends, room, attrs, invite)
 local nums=attrs.numbers or attrs
 if nums[6]==0 and nums[4]~=1 then return false,1 end
 if lvl<nums[7] then return false,3 end
 if nums[3]==3 and not invite then return false,2 end
 if n:is_job_locked(room.job) then return false,5 end
 return true,nil,"native_tail"
end
NetworkMatchMaking={is_server_ok=actual_native_check}
NetworkMatchMakingSTEAM={is_server_ok=actual_native_check}
NetworkMatchMakingEPIC={is_server_ok=actual_native_check}
dofile("hooks/difficulties/matchmaking.lua")
dofile("hooks/difficulties/matchmakingsteam.lua")
dofile("hooks/difficulties/matchmakingepic.lua")
local nums={1,2,1,3,1,1,0}
for _,cls in ipairs({NetworkMatchMaking,NetworkMatchMakingSTEAM,NetworkMatchMakingEPIC}) do
 local attrs=cls==NetworkMatchMaking and nums or {numbers=nums}
 -- New low-level player entering or returning to a later host.
 local yes,why,tail=cls:is_server_ok(false,{job="deep"},attrs,false)
 assert(yes and why==nil and tail=="native_tail")
 assert(n:is_job_locked("deep") and n._u2_remote_lobby_check==nil)
 -- Real native restrictions remain active.
 local ok,reason=cls:is_server_ok(false,{job="native_locked"},attrs,false)
 assert(not ok and reason==5)
 nums[7]=10;ok,reason=cls:is_server_ok(false,{job="deep"},attrs,true)
 assert(not ok and reason==3);nums[7]=0
 nums[6]=0;ok,reason=cls:is_server_ok(false,{job="deep"},attrs,true)
 assert(not ok and reason==1);nums[6]=1
 nums[3]=3;ok,reason=cls:is_server_ok(false,{job="deep"},attrs,false)
 assert(not ok and reason==2);nums[3]=1
 nums[2]=7;ok,reason=cls:is_server_ok(false,{job="deep"},attrs,true)
 assert(not ok and reason==1);nums[2]=2
end
local pcall_ok=pcall(function()
 n:u2_with_remote_lobby_check(function()
  assert(not n:is_job_locked("deep"))
  n:u2_with_remote_lobby_check(function() error("native failure") end)
 end)
end)
assert(not pcall_ok and n._u2_remote_lobby_check==nil and n:is_job_locked("deep"))
print("PASS remote rejoin bypass only for U2 hosting level lock, native VR/reputation/private/drop-in/difficulty guards and scoped cleanup")

assert(#n:u2_display_job_chain("watchdogs_wrapper")==2)
assert(#n:u2_display_job_chain("hox_wrapper")==2)
assert(#n:u2_display_job_chain("tag_wrapper")==1)
assert(#n:u2_display_job_chain("missing")==0)
print("PASS original 33 JC/regions, 78 later mappings, all index/object identity preserved, stars/rank, threshold/reset, native lock, and 3 wrapper chains")
CrimeNetManager={start=function(self,flag)
	if not self._presets then self._presets={refresh=true}; self.refreshes=(self.refreshes or 0)+1 end
	return flag
end}
run_section("-- Both online and offline CrimeNet call start()")

local c=setmetatable({_presets={stale=true}},{__index=CrimeNetManager})
lvl=0
assert(c:start(false)==false and c.refreshes==1 and c._presets.refresh)
assert(c:start(true)==true and c.refreshes==1)
lvl=10
c:start(true);assert(c.refreshes==2)
lvl=0
c:start(false);assert(c.refreshes==3)
print("PASS start cache refresh on level progress and reset; unchanged level keeps presets")

local calls, errors, opened, joins = {},0,0,0
MenuCrimeNetSpecialInitiator = {}
function MenuCrimeNetSpecialInitiator:create_job(node,row) self.latest=row.enabled end
MenuCallbackHandler = {}
for _,m in ipairs({"open_contract_node","buy_crimenet_contract","_buy_crimenet_contract","accept_crimenet_contract","start_job"}) do
 MenuCallbackHandler[m]=function(self,...) calls[m]=(calls[m] or 0)+1 end
end
tweak_data={narrative={is_job_locked=function(self,id) return id=="locked" end}}
managers={menu={post_event=function(self,e) if e=="menu_error" then errors=errors+1 end end,open_node=function(self,node,data) opened=opened+1;assert(node=="crimenet_contract_join");assert(data[1].server) end},
menu_component={post_event=function(self,e) if e=="menu_error" then errors=errors+1 end end},
network={matchmake={join_server_with_check=function() joins=joins+1 end}}}
Global={game_settings={single_player=false}}
CrimeNetGui={}
dofile("hooks/narrative/contract_access.lua")

run_section("function CrimeNetGui:check_job_pressed", "function CrimeNetGui:mouse_pressed")

run_section("function CrimeNetGui:start_job", "function CrimeNetGui:mouse_released")

local m=setmetatable({}, {__index=MenuCrimeNetSpecialInitiator})
m:create_job({}, {id="locked",enabled=true}); assert(m.latest==false)
m.choose_any_job=true
m:create_job({}, {id="locked",enabled=true}); assert(m.latest==true)
local function item(data)
 return {parameters=function() return {id=data.job_id,gui_node={node={parameters=function() return {menu_component_data=data} end}}} end}
end
for _,method in ipairs({"open_contract_node","buy_crimenet_contract","_buy_crimenet_contract","accept_crimenet_contract"}) do
 MenuCallbackHandler[method](MenuCallbackHandler,item({job_id="locked"}));assert(not calls[method])
 MenuCallbackHandler[method](MenuCallbackHandler,item({job_id="allowed"}));assert(calls[method]==1)
end
MenuCallbackHandler:accept_crimenet_contract(item({job_id="locked",server=true}));assert(calls.accept_crimenet_contract==2)
assert(errors==4)
local gui=setmetatable({_jobs={a={mouse_over=1,job_id="locked",preset_id=5,expanded=true}}}, {__index=CrimeNetGui})
assert(gui:check_job_pressed(0,0)); assert(opened==0)
assert(gui:start_job()); assert(not calls.start_job)
gui._jobs.a={mouse_over=1,job_id="locked",server=true,room_id="r",expanded=false}
assert(gui:check_job_pressed(0,0)); assert(opened==1)
gui:start_job(); assert(joins==1)
assert(errors==6)
print("PASS premium rows, smart matchmaking preserved, all buy/open/accept guards, hosting dots and online join")

