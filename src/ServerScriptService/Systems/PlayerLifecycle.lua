--!strict

local Players = game:GetService("Players")

local DataService = require(script.Parent.Parent.Services.DataService)
local LeaderboardService = require(script.Parent.Parent.Services.LeaderboardService)
local EconomyService = require(script.Parent.Parent.Services.EconomyService)
local ZoneService = require(script.Parent.Parent.Services.ZoneService)

local started: boolean = false

local PlayerLifecycle = {}

function PlayerLifecycle.Init(): ()
	print("[PlayerLifecycle] Initialized")
end

function PlayerLifecycle.Start(): ()
	if started then
		return
	end
	started = true

	Players.PlayerAdded:Connect(function(player: Player)
		local loaded: boolean = DataService.LoadPlayer(player)
		if not loaded then
			player:Kick("Your data failed to load. Please rejoin.")
			return
		end
		LeaderboardService.SetupPlayer(player)
		LeaderboardService.UpdatePlayer(player)
		EconomyService.PushCoinsUpdate(player)
		ZoneService.SetCurrentZone(player, "Zone1")
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		DataService.SavePlayer(player)
		ZoneService.ClearPlayer(player)
		DataService.ClearPlayer(player)
	end)

	game:BindToClose(function()
		DataService.SaveAll()
	end)

	for _, player in Players:GetPlayers() do
		local loaded: boolean = DataService.LoadPlayer(player)
		if not loaded then
			player:Kick("Your data failed to load. Please rejoin.")
		else
			LeaderboardService.SetupPlayer(player)
			LeaderboardService.UpdatePlayer(player)
			EconomyService.PushCoinsUpdate(player)
			ZoneService.SetCurrentZone(player, "Zone1")
		end
	end

	print("[PlayerLifecycle] Started")
end

return PlayerLifecycle
