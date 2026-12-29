-- Old skill points cost and six tiers; no later infamy discounts / tree surcharge.
function SkillTreeManager:get_skill_points(skill,index)
 local data=tweak_data.skilltree.skills[skill]
 local step=data and data[index]
 local points=step and step.cost and Application:digest_value(step.cost,false) or 0
 return points,points
end
function SkillTreeManager:tier_cost(tree,tier)
 local v=tweak_data.skilltree.tier_unlocks[tier]
 return v and Application:digest_value(v,false) or math.huge
end
local old_unlock_tree=SkillTreeManager.unlock_tree
function SkillTreeManager:unlock_tree(tree)
 local data=tweak_data.skilltree.trees[tree]
 if not data or not self._global.trees[tree] or self._global.trees[tree].unlocked then return end
 local points=self:get_skill_points(data.skill,self:next_skill_step(data.skill))
 if points>self:points() or not managers.money:can_afford_spend_skillpoint(tree,nil,points) then return end
 return old_unlock_tree(self,tree)
end
local old_unlock=SkillTreeManager.unlock
function SkillTreeManager:unlock(tree,id)
 local data=tweak_data.skilltree.trees[tree]
 local skill=tweak_data.skilltree.skills[id]
 if not data or not skill or not self:tree_unlocked(tree) then return end
 local tier
 for i,ids in ipairs(data.tiers) do
  for _,skill_id in ipairs(ids) do if skill_id==id then tier=i break end end
 end
 if not tier or not self:tier_unlocked(tree,tier) then return end
 local step=self:next_skill_step(id)
 if not step or not skill[step] then return end
 local points=self:get_skill_points(id,step)
 if points>self:points() or not managers.money:can_afford_spend_skillpoint(tree,tier,points) then return end
 return old_unlock(self,tree,id)
end
