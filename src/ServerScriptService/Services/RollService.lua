--!strict

local CharacterConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.CharacterConfig)
local RarityConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.RarityConfig)
local WeightedRandom = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Util.WeightedRandom)
local Net = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Net)
local DataService = require(script.Parent.DataService)
local InventoryService = require(script.Parent.InventoryService)
local UpgradeService = require(script.Parent.UpgradeService)
local ZoneService = require(script.Parent.ZoneService)
local LeaderboardService = require(script.Parent.LeaderboardService)

local RARITY_RANK: { [string]: number } = {
	None = 0,
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
}

local RollService = {}

function RollService.Init(): ()
	print("[RollService] Initialized")
end

function RollService.Start(): ()
	print("[RollService] Started")
end

function RollService.GetEffectiveRarityWeights(player: Player): { [string]: number }
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return {}
	end
	local luckLevel: number = data.LuckLevel :: number or 0
	local multipliers: { [string]: number } = ZoneService.GetZoneMultipliers(player)
	local weights: { [string]: number } = {}
	for rarityName, rarityData in RarityConfig do
		local baseWeight: number = rarityData.BaseWeight
		local luckMultiplier: number = rarityData.LuckMultiplier(luckLevel)
		local zoneMultiplier: number = multipliers[rarityName] or 1.0
		weights[rarityName] = baseWeight * luckMultiplier * zoneMultiplier
	end
	return weights
end

function RollService.PickRarity(player: Player): string?
	local weights: { [string]: number } = RollService.GetEffectiveRarityWeights(player)
	return WeightedRandom.Choose(weights, Random.new())
end

function RollService.PickCharacterByRarity(rarity: string): any?
	local candidates: { any } = {}
	for _, char in CharacterConfig do
		if char.Rarity == rarity then
			table.insert(candidates, char)
		end
	end
	if #candidates == 0 then
		return nil
	end
	local rng: Random = Random.new()
	local index: number = rng:NextInteger(1, #candidates)
	return candidates[index]
end

function RollService.GetRarityRank(rarity: string): number
	return RARITY_RANK[rarity] or 0
end

function RollService.Roll(player: Player): (boolean, any?, string?)
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, nil, "Data not loaded"
	end

	local now: number = os.clock()
	local cooldown: number = UpgradeService.GetRollCooldown(player)
	if now - (data.LastRollAt :: number or 0) < cooldown then
		return false, nil, "Rolling too fast"
	end

	if not InventoryService.HasInventorySpace(player) then
		return false, nil, "Inventory full"
	end

	local rarity: string? = RollService.PickRarity(player)
	if rarity == nil then
		return false, nil, "Roll failed"
	end

	local character: any? = RollService.PickCharacterByRarity(rarity)
	if character == nil then
		return false, nil, "No character for rarity"
	end

	local added: boolean, item: any?, addError: string? = InventoryService.AddItem(player, character.Id)
	if not added then
		return false, nil, addError or "Failed to add item"
	end

	data.LastRollAt = now
	data.Rolls = (data.Rolls :: number or 0) + 1

	local newRank: number = RollService.GetRarityRank(rarity)
	local currentBest: string = data.BestRarity :: string or "None"
	local currentRank: number = RollService.GetRarityRank(currentBest)
	if newRank > currentRank then
		data.BestRarity = rarity
	end

	DataService.SetDirty(player)
	LeaderboardService.UpdatePlayer(player)

	local resultTable: { [string]: any } = {
		Item = item,
		Character = character,
		Rarity = rarity,
		Rolls = data.Rolls,
	}

	Net.GetRemoteEvent("RollResult"):FireClient(player, resultTable)
	Net.GetRemoteEvent("InventoryUpdated"):FireClient(player, data.Inventory, data.Equipped)
	Net.GetRemoteEvent("DataUpdated"):FireClient(player, data)

	return true, resultTable, nil
end

return RollService
