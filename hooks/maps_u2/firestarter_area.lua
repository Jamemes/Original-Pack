-- Historical "loot" list from U2 ElementAreaTrigger; use it only while
-- a Firestarter U2 world is active and never replace the shared cache.
local loot={gold=true,money=true,diamonds=true,coke=true,weapon=true,painting=true,
    circuit=true,meth=true,lance_bag=true}
for i=1,12 do loot[string.format("engine_%02d",i)]=true end
local E=ElementAreaTrigger
if not E or E._op_fire_loot then return end
local project=E.project_instigators
function E:project_instigators(...)
    local world=managers and managers.worlddefinition
    local id=world and world._op_u2_id
    if id=="framing_frame_2" and self._id==101764 and self._values
        and self._values.instigator=="loot" and self._values.trigger_on=="while_inside" then
        -- Money from the trade shares this box but must not consume the
        -- one-shot painting trigger. Never alter other loot zones.
        local out={}
        for _,unit in ipairs(project(self,...)) do
            local carry=alive(unit) and unit:carry_data()
            if carry and carry:carry_id()=="painting" then out[#out+1]=unit end
        end
        return out
    end
    if (id=="firestarter_1" or id=="firestarter_2" or id=="firestarter_3")
        and self._values and self._values.instigator=="loot" then
        local old=E.carry_list
        E.carry_list=loot
        local ok,result=pcall(project,self,...)
        E.carry_list=old
        if not ok then error(result,0) end
        return result
    end
    return project(self,...)
end
E._op_fire_loot=true
