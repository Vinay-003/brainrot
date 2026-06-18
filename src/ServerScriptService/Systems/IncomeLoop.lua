--!strict

local Players = game:GetService("Players")

local Constants = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Constants)
local InventoryService = require(script.Parent.Parent.Services.InventoryService)
local EconomyService = require(script.Parent.Parent.Services.EconomyService)

local started: boolean = false

local IncomeLoop = {}

function IncomeLoop.Init(): ()
	print("[IncomeLoop] Initialized")
end

function IncomeLoop.Start(): ()
	if started then
		return
	end
	started = true

	task.spawn(function()
		while true do
			task.wait(Constants.INCOME_INTERVAL)
			for _, player in Players:GetPlayers() do
				local cps: number = InventoryService.GetEquippedCps(player)
				if cps > 0 then
					local coinsToAdd: number = cps * Constants.INCOME_INTERVAL
					EconomyService.AddCoins(player, coinsToAdd)
				end
			end
		end
	end)

	print("[IncomeLoop] Started")
end

return IncomeLoop
