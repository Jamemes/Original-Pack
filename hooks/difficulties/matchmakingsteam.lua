-- PAYDAY 2's engine/BLT dofile may execute the chunk without forwarding
-- its return value. Read the shared global after loading, not dofile's result.
if not _G.OriginalPackUpdate2DifficultyPolicy then
	dofile(ModPath .. "hooks/difficulties/policy.lua")
end
local policy = _G.OriginalPackUpdate2DifficultyPolicy
if not policy then
	if log then log("[Original Pack U2] difficulty policy was not initialized; keeping native hook entry point") end
	return
end
-- Apply this after each platform matchmaking class is defined.
local class = NetworkMatchMakingSTEAM
if class then
	local native=class.is_server_ok
	if native then function class:is_server_ok(friends_only, room, attributes, is_invite, ...)
		-- Steam uses a structured attribute table, the base platform API
		-- uses a raw numbers array. Preserve the native argument shape.
		local numbers = type(attributes) == "table" and (attributes.numbers or attributes)
		if type(numbers) ~= "table" or not policy.allowed(numbers[2]) then return false, 1 end
		return policy.check_remote_lobby(native,self,friends_only,room,attributes,is_invite,...)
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
