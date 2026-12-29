-- Update 2 domination: hands up -> kneel -> cuffs.
-- Native loud logic and final hostage/network registration remain untouched.
local native_start = CopLogicIntimidated._start_action_hands_up
local native_intimidated = CopLogicIntimidated.on_intimidated
local native_complete = CopLogicIntimidated.action_complete_clbk

local function action(variant, initial)
 local blocks = {heavy_hurt=-1, hurt=-1, light_hurt=-1, walk=-1}
 if not initial then blocks.action=-1 end
 if variant=="tied" then blocks.hurt_sick=-1 end
 return {body_part=1,clamp_to_graph=true,type="act",variant=variant,blocks=blocks}
end

function CopLogicIntimidated._start_action_hands_up(data)
 if not managers.groupai:state():whisper_mode() then return native_start(data) end
 local my_data = data.internal_data
 my_data.act_action = data.unit:brain():action_request(action("hands_up",true))
end

function CopLogicIntimidated.on_intimidated(data, amount, aggressor_unit)
 if not managers.groupai:state():whisper_mode() then return native_intimidated(data,amount,aggressor_unit) end
 local my_data = data.internal_data
 if my_data.tied then return end
 data.t = TimerManager:game():time()
 local break_time = data.char_tweak.surrender_break_time
 my_data.surrender_break_t = break_time and data.t+math.random(break_time[1],break_time[2])
 local anim = data.unit:anim_data()
 local variant = anim.hands_up and "hands_back" or anim.hands_back and "tied" or "hands_up"
 if variant=="tied" then
  my_data._u2_tie_pending=true
  my_data._u2_tie_aggressor=aggressor_unit
 end
 local requested=data.unit:brain():action_request(action(variant,false))
 if my_data~=data.internal_data then return end
 if data.unit:anim_data().hands_tied and not my_data.tied then
  my_data._u2_tie_pending=nil
  my_data._u2_tie_aggressor=nil
  CopLogicIntimidated._do_tied(data,aggressor_unit)
 elseif variant=="tied" and not requested then
  my_data._u2_tie_pending=nil
  my_data._u2_tie_aggressor=nil
 end
end

-- Some animation graphs expose hands_tied only when the action completes.
function CopLogicIntimidated.action_complete_clbk(data, action_done)
 local my_data=data.internal_data
 native_complete(data,action_done)
 if data.internal_data==my_data and my_data._u2_tie_pending and not my_data.tied and data.unit:anim_data().hands_tied then
  local aggressor=my_data._u2_tie_aggressor
  my_data._u2_tie_pending=nil
  my_data._u2_tie_aggressor=nil
  CopLogicIntimidated._do_tied(data,aggressor)
 end
end

-- U2 only starts alarm pagers for dead pager-equipped guards. The modern
-- corpse path calls CopBrain:begin_alarm_pager directly, so keep it intact.
function CopLogicIntimidated._chk_begin_alarm_pager(data)
end
