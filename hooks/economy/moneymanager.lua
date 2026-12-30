-- U2 payout rules, using 250.1 method signatures, save/telemetry and mission award path.
-- TweakData digests money/experience scalars after init and difficulty changes.
-- Decode individual values at the read boundary; do not mutate native tables.
local function numeric(value)
 if type(value) == "string" then return Application:digest_value(value, false) end
 return value
end

local function td() return tweak_data.money_manager end
local function round(v) return math.round(v) end
local function entry(t,i) return numeric(t[math.max(1, math.min(#t, math.ceil(i or 1)))]) or 0 end
local function player_stars() return math.max(1, math.ceil(managers.experience:current_level()/10)) end
local function difficulty(stars)
 local values = td().difficulty_multiplier
 return numeric(values[math.max(0, math.ceil(stars or 0)) + 1] or values[#values]) or 0
end
local function calc(params, risk)
 local t = td()
 local job = math.max(1, params.job_stars or 1)
 local player = math.max(1, params.player_stars or player_stars())
 local last = params.on_last_stage
 local bags = (params.bonus_bags_value or 0) + (params.mandatory_bags_value or 0)
 local vehicles = params.vehicle_value or 0
 local raw_small = params.small_value or 0
 local function values(stars,r)
  local mul=1+difficulty(r)
  local bag_mul=entry(t.bag_value_multiplier,stars)
  return {round(entry(t.stage_completion,stars)*mul),
   last and round(entry(t.job_completion,stars)*mul) or 0,
   last and round(bags*bag_mul*mul) or 0,
   last and round(vehicles*bag_mul*mul) or 0, round(raw_small)}
 end
 local limited_stars=math.min(job+risk,player)
 local a=values(math.min(job,limited_stars), math.max(0,limited_stars-job))
 if player < job+risk then
  local b=values(job,risk)
  local gap=math.ceil(job+risk-player)
  local mult=numeric(t.level_limit.pc_difference_multipliers[gap]) or 0
  -- U2 low-cap branch is unreachable for normal levels (configured at -1).
  if managers.experience:current_level() <= numeric(t.level_limit.low_cap_level) then mult=numeric(t.level_limit.low_cap_multiplier) end
  local total_a,total_b=0,0
  for i=1,5 do total_a=total_a+a[i]; total_b=total_b+b[i] end
  local unlimited = round((entry(t.stage_completion,job) + (last and (entry(t.job_completion,job)+(bags+vehicles)*entry(t.bag_value_multiplier,job)) or 0))*(1+difficulty(risk))) + raw_small
  local total=round(math.min(total_a+(unlimited-total_a)*mult,unlimited))
  for i=1,5 do a[i]=round(math.min(a[i]+(b[i]-a[i])*mult,b[i])) end
  -- Reconcile independent line rounding to actual awarded total; original had a sign typo.
  local sum=0 for i=1,5 do sum=sum+a[i] end
  a[1]=a[1]+total-sum
 end
 local before=0 for i=1,5 do before=before+a[i] end
 local crew=round(before*(numeric(t.alive_humans_multiplier[params.num_winners or 1]) or 1))-before
 a[1]=a[1]+numeric(t.flat_stage_completion)
 if last then a[2]=a[2]+numeric(t.flat_job_completion) end
 a[6]=crew
 local total=0 for i=1,6 do total=total+a[i] end
 a[7]=total
 return a
end
local function secured(self)
 -- Original includes mandatory bags and every secured bag, not 250.1's max-bags limit.
 local bags,vehicles=0,0
 for _,data in ipairs(managers.loot._global and managers.loot._global.secured or {}) do
  if not tweak_data.carry.small_loot[data.carry_id] then
   local value=self:get_bag_value(data.carry_id,data.multiplier)
   if tweak_data.carry[data.carry_id] and tweak_data.carry[data.carry_id].is_vehicle then vehicles=vehicles+value else bags=bags+value end
  end
 end
 return bags,vehicles
end
function MoneyManager:get_job_payout_by_stars(stars) return entry(td().job_completion,stars) end
function MoneyManager:get_stage_payout_by_stars(stars) return entry(td().stage_completion,stars) end
function MoneyManager:get_contract_difficulty_multiplier(stars) return difficulty(stars) end
function MoneyManager:get_small_loot_difficulty_multiplier(stars) return 0 end
function MoneyManager:get_job_bag_value()
 local stars=managers.job:has_active_job() and managers.job:current_job_and_difficulty_stars() or 1
 return entry(td().bag_value_multiplier,stars)
end
function MoneyManager:get_money_by_params(params)
 local p={}
 for k,v in pairs(params) do p[k]=v end
 if p.bonus_bags_value == nil or p.vehicle_value == nil then
  local bags,vehicles=secured(self)
  if p.bonus_bags_value == nil then p.bonus_bags_value=bags; p.mandatory_bags_value=0 end
  if p.vehicle_value == nil then p.vehicle_value=vehicles end
 end
 if p.small_value == nil then
  p.small_value=round(managers.loot:get_real_total_small_loot_value() + (managers.loot:get_real_total_postponed_small_loot_value() or 0))
 end
 local risk=math.max(0,p.difficulty_stars or p.risk_stars or 0)
 local actual,base=calc(p,risk),calc(p,0)
 local keys={"stage_risk","job_risk","bag_risk","vehicle_risk","small_risk"}
 local risk_table={}
 for i,key in ipairs(keys) do
  risk_table[key]=math.max(0,actual[i]-base[i])
  actual[i]=actual[i]-risk_table[key]
 end
 return actual[1],actual[2],actual[3],actual[4],actual[5],actual[6],actual[7],risk_table,{job_base_payout=actual[2],job_risk_payout=risk_table.job_risk},0
end
function MoneyManager:get_contract_money_by_stars(job_stars,risk_stars,job_days,job_id,level_id,extra_params)
 local total,base,risk=0,0,0
 local days=math.max(1,job_days or 1)
 for day=1,days do
  local a,b,c,d,e,f,g,r=self:get_money_by_params({
   job_stars=job_stars, difficulty_stars=risk_stars, num_winners=1, on_last_stage=day==days,
   bonus_bags_value=extra_params and extra_params.bonus_bags_value or 0,
   mandatory_bags_value=extra_params and extra_params.mandatory_bags_value or 0,
   vehicle_value=extra_params and extra_params.vehicle_value or 0,
   small_value=day==days and extra_params and extra_params.small_value or 0
  })
  total=total+g; base=base+a+b+c+d+e+f
  risk=risk+r.stage_risk+r.job_risk+r.bag_risk+r.vehicle_risk+r.small_risk
 end
 return total,base,risk
end
function MoneyManager:get_money_by_job(job_id,difficulty_id)
 local job=job_id and tweak_data.narrative:job_data(job_id)
 if not job then return 0,0,0 end
 local narrative=tweak_data.narrative
 local chain=narrative.u2_display_job_chain and narrative:u2_display_job_chain(job_id) or narrative:job_chain(job_id)
 -- Native get_money_by_job receives payout difficulty index (risk + 1),
 -- whereas JobManager's engine difficulty index is risk + 2.
 return self:get_contract_money_by_stars(math.max(1,math.ceil((job.jc or 10)/10)),math.max(0,(difficulty_id or 1)-1),#chain,job_id)
end
-- Native HUD and loot hints use cash gross values; do not divide by modern offshore rate.
function MoneyManager:get_secured_bonus_bags_money()
 local bags,vehicles=secured(self)
 local stars=managers.job:has_active_job() and managers.job:current_job_stars() or 1
 return round((bags+vehicles)*entry(td().bag_value_multiplier,stars))
end
function MoneyManager:get_secured_mandatory_bags_money()
 -- Original includes mandatory bags in the common bag line.
 return 0
end
function MoneyManager:get_secured_bonus_bag_value(carry_id,multiplier)
 local stars=managers.job:has_active_job() and managers.job:current_job_stars() or 1
 return round(self:get_bag_value(carry_id,multiplier)*entry(td().bag_value_multiplier,stars))
end
-- U2 awards the original stage before an escape and does not pay a second stage
-- reward for the escape itself. Keep native save, cash/offshore split and telemetry APIs.
function MoneyManager:on_mission_completed(num_winners)
 if managers.crime_spree:is_active() or managers.job:interupt_stage() then
  managers.loot:clear_postponed_small_loot()
  return
 end
 local stage,job,bag,vehicle,small,crew,total,risk,payout,mutators=self:get_real_job_money_values(num_winners)
 managers.loot:clear_postponed_small_loot()
 self:_set_stage_payout(stage+risk.stage_risk)
 self:_set_job_payout(job+risk.job_risk)
 self:_set_bag_payout(bag+risk.bag_risk)
 self:_set_vehicle_payout(vehicle+risk.vehicle_risk)
 self:_set_small_loot_payout(small+risk.small_risk)
 self:_set_crew_payout(crew)
 self._mutators_reduction=mutators
 Telemetry:set_mission_payout(total)
 self:_add_to_total(total,nil,TelemetryConst.economy_origin.mission_complete_reward)
end

-- Contract broker is a retained modern selection interface, not an extra U2 fee.
function MoneyManager:get_cost_of_premium_contract(job_id,difficulty_id) return 0 end
function MoneyManager:can_afford_buy_premium_contract(job_id,difficulty_id) return true end
function MoneyManager:on_buy_premium_contract(job_id,difficulty_id) end
