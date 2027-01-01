--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Util.Net)

type Value = number | string | boolean
local sections: { [string]: { [string]: Value } } = {}
local revision = 0
local batching = false
local LiveConfig = {}
local raidAction: ((Player, boolean) -> boolean)? = nil

function LiveConfig.registerRaid(action: (Player, boolean) -> boolean)
	raidAction = action
end

function LiveConfig.extract(player: Player, move: boolean): boolean
	return if raidAction then raidAction(player, move) else false
end

function LiveConfig.snapshot(): ({ [string]: Value }, number)
	local diff = {}
	for _, section in sections do
		for key, value in section do
			diff[key] = value
		end
	end
	return diff, revision
end

function LiveConfig.send(player: Player)
	local diff, version = LiveConfig.snapshot()
	Net.event("DevConfigState"):FireClient(player, diff, version)
end

local function broadcast()
	revision += 1
	local diff, version = LiveConfig.snapshot()
	Net.event("DevConfigState"):FireAllClients(diff, version)
end

function LiveConfig.publish(name: string, values: { [string]: Value })
	sections[name] = values
	if not batching then
		broadcast()
	end
end

function LiveConfig.batch(apply: () -> ())
	batching = true
	local ok, problem = pcall(apply :: any)
	batching = false
	broadcast()
	if not ok then
		error(problem)
	end
end

return LiveConfig
