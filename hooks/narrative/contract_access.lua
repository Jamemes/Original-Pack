-- Level gating for the older contact/premium contract selector.
-- Modern ContractBrokerGui already uses NarrativeTweakData:is_job_locked.
-- Guard both confirmation stages as well, so a stale UI cannot charge offshore
-- money or host a locked heist. Existing online server joining remains unchanged.
local function locked_host_contract(data)
	return data and not data.server and data.job_id
		and tweak_data.narrative:is_job_locked(data.job_id)
end

local function reject()
	if managers.menu and managers.menu.post_event then
		managers.menu:post_event("menu_error")
	end
end

local function contract_data(item)
	local params = item and item.parameters and item:parameters()
	local node = params and params.gui_node and params.gui_node.node
	local node_params = node and node.parameters and node:parameters()
	return node_params and node_params.menu_component_data
end

if MenuCrimeNetSpecialInitiator and MenuCrimeNetSpecialInitiator.create_job then
	local native_create_job = MenuCrimeNetSpecialInitiator.create_job
	function MenuCrimeNetSpecialInitiator:create_job(node, contract)
		-- Smart Matchmaking explicitly selects any job to search for existing
		-- lobbies; it is not a contract purchase/hosting path.
		if contract and not self.choose_any_job and tweak_data.narrative:is_job_locked(contract.id) then
			contract.enabled = false
		end
		return native_create_job(self, node, contract)
	end
end

if MenuCallbackHandler and MenuCallbackHandler.open_contract_node then
	local native_open_contract = MenuCallbackHandler.open_contract_node
	function MenuCallbackHandler:open_contract_node(item, ...)
		local params = item and item.parameters and item:parameters()
		if params and locked_host_contract({job_id = params.id}) then
			reject()
			return
		end
		return native_open_contract(self, item, ...)
	end
end

if MenuCallbackHandler then
	for _, method in ipairs({"buy_crimenet_contract", "_buy_crimenet_contract", "accept_crimenet_contract"}) do
		local native = MenuCallbackHandler[method]
		if native then
			MenuCallbackHandler[method] = function(self, item, ...)
				if locked_host_contract(contract_data(item)) then
					reject()
					return
				end
				return native(self, item, ...)
			end
		end
	end
end
