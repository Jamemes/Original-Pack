local policy = dofile(ModPath .. "hooks/difficulties/policy.lua")
-- Apply this after each platform matchmaking class is defined.
local class = NetworkMatchMakingSTEAM
if class then
	local native=class.is_server_ok
	if native then function class:is_server_ok(friends_only, room, attributes, is_invite)
		if not attributes or not attributes.numbers or not policy.allowed(attributes.numbers[2]) then return false, 1 end
		return native(self,friends_only,room,attributes,is_invite)
	end end
	local add=class.add_lobby_filter
	if add then function class:add_lobby_filter(key,value,...)
		if key=="difficulty" and not policy.valid_filter(value) then value=-1 end
		return add(self,key,value,...)
	end end
	local load=class.load_user_filters
	if load then function class:load_user_filters(...)
		local value=managers.user:get_setting("crimenet_filter_difficulty")
		if not policy.valid_filter(value) then
			managers.user:set_setting("crimenet_filter_difficulty",-1)
		end
		return load(self,...)
	end end
end
