--!strict

local DataService = require(script.Parent.DataService)
local LeaderboardService = require(script.Parent.LeaderboardService)
local Net = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Net)

local EconomyService = {}

function EconomyService.Init(): ()
	print("[EconomyService] Initialized")
end

function EconomyService.Start(): ()
	print("[EconomyService] Started")
end

function EconomyService.AddCoins(player: Player, amount: number): boolean
	if not DataService.AddCoins(player, amount) then
		return false
	end
	LeaderboardService.UpdatePlayer(player)
	EconomyService.PushCoinsUpdate(player)
	return true
end

function EconomyService.SpendCoins(player: Player, amount: number): boolean
	if not DataService.SpendCoins(player, amount) then
		return false
	end
	LeaderboardService.UpdatePlayer(player)
	EconomyService.PushCoinsUpdate(player)
	return true
end

function EconomyService.HasCoins(player: Player, amount: number): boolean
	return DataService.HasCoins(player, amount)
end

function EconomyService.PushCoinsUpdate(player: Player): ()
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return
	end
	Net.GetRemoteEvent("CoinsUpdated"):FireClient(player, math.floor(data.Coins :: number))
end

return EconomyService
