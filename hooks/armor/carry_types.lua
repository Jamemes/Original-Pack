-- Update 2 (2090684d) CarryTweakData original weight classes and carry IDs.
-- Preserve the modern bag definitions, networking, visual models, and all
-- post-U2 bags; only the historical movement/throw classes are restored.
local carry=tweak_data.carry
if not carry or not carry.types then return end
local classes={
    being={0.5,0.5,false,0.5},
    mega_heavy={0.25,0.25,false,0.125},
    heavy={0.5,0.5,false,0.5},
    medium={0.75,1,false,1},
    light={1,1,true,1},
    coke_light={1,1,true,1}
}
for id,v in pairs(classes) do
    local t=carry.types[id]
    if t then
        t.move_speed_modifier=v[1]
        t.jump_modifier=v[2]
        t.can_run=v[3]
        t.throw_distance_multiplier=v[4]
    end
end
local historical={
    gold="heavy",money="medium",diamonds="light",painting="light",
    coke="coke_light",meth="coke_light",lance_bag="medium",
    weapon="heavy",weapons="heavy",person="being",special_person="being",
    circuit="heavy"
}
for i=1,12 do historical[string.format("engine_%02d",i)]="mega_heavy" end
for id,weight in pairs(historical) do
    if carry[id] and carry.types[weight] then carry[id].type=weight end
end
