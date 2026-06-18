--!strict

local Players = game:GetService("Players")

local DataService = require(script.Parent.DataService)

local RARITY_VALUES: { [string]: number } = {
	None = 0,
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
}

local LeaderboardService = {}

function LeaderboardService.Init(): ()
	print("[LeaderboardService] Initialized")
end

function LeaderboardService.Start(): ()
	print("[LeaderboardService] Started")
end

function LeaderboardService.RarityToValue(rarity: string): number
	return RARITY_VALUES[rarity] or 0
end

function LeaderboardService.SetupPlayer(player: Player): ()
	local leaderstats: Folder = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coinsVal: IntValue = Instance.new("IntValue")
	coinsVal.Name = "Coins"
	coinsVal.Value = 0
	coinsVal.Parent = leaderstats

	local rollsVal: IntValue = Instance.new("IntValue")
	rollsVal.Name = "Rolls"
	rollsVal.Value = 0
	rollsVal.Parent = leaderstats

	local bestVal: IntValue = Instance.new("IntValue")
	bestVal.Name = "BestRarity"
	bestVal.Value = 0
	bestVal.Parent = leaderstats
end

function LeaderboardService.UpdatePlayer(player: Player): ()
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return
	end
	local leaderstats: Folder? = player:FindFirstChild("leaderstats") as Folder?
	if leaderstats == nil then
		return
	end
	local coinsVal: IntValue? = leaderstats:FindFirstChild("Coins") as IntValue?
	if coinsVal then
		coinsVal.Value = math.floor(data.Coins :: number)
	end
	local rollsVal: IntValue? = leaderstats:FindFirstChild("Rolls") as IntValue?
	if rollsVal then
		rollsVal.Value = math.floor(data.Rolls :: number)
	end
	local bestVal: IntValue? = leaderstats:FindFirstChild("BestRarity") as IntValue?
	if bestVal then
		bestVal.Value = LeaderboardService.RarityToValue(data.BestRarity :: string)
	end
end

return LeaderboardService
