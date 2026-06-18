--!strict

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local UpgradeConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.UpgradeConfig)
local Net = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Net)

local function fireDataUpdated(player: Player): ()
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return
	end
	Net.GetRemoteEvent("DataUpdated"):FireClient(player, data)
end

local UpgradeService = {}

function UpgradeService.Init(): ()
	print("[UpgradeService] Initialized")
end

function UpgradeService.Start(): ()
	print("[UpgradeService] Started")
end

function UpgradeService.BuyUpgrade(player: Player, upgradeId: string): (boolean, string?)
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, "No player data"
	end

	if upgradeId == "Luck" then
		local currentLevel: number = data.LuckLevel :: number or 0
		local maxLevel: number = UpgradeConfig.Luck.MaxLevel
		if currentLevel >= maxLevel then
			return false, "Already max level"
		end
		local cost: number = UpgradeConfig.Luck.Costs[currentLevel + 1]
		if cost == nil then
			return false, "Invalid cost"
		end
		if not EconomyService.SpendCoins(player, cost) then
			return false, "Not enough coins"
		end
		data.LuckLevel = currentLevel + 1
		DataService.SetDirty(player)
		fireDataUpdated(player)
		return true, nil

	elseif upgradeId == "RollSpeed" then
		local currentLevel: number = data.RollSpeedLevel :: number or 0
		local maxLevel: number = UpgradeConfig.RollSpeed.MaxLevel
		if currentLevel >= maxLevel then
			return false, "Already max level"
		end
		local cost: number = UpgradeConfig.RollSpeed.Costs[currentLevel + 2]
		if cost == nil then
			return false, "Invalid cost"
		end
		if not EconomyService.SpendCoins(player, cost) then
			return false, "Not enough coins"
		end
		data.RollSpeedLevel = currentLevel + 1
		DataService.SetDirty(player)
		fireDataUpdated(player)
		return true, nil

	elseif upgradeId == "Storage" then
		local currentLevel: number = data.StorageLevel :: number or 0
		local maxLevel: number = UpgradeConfig.Storage.MaxLevel
		if currentLevel >= maxLevel then
			return false, "Already max level"
		end
		local cost: number = UpgradeConfig.Storage.Costs[currentLevel + 2]
		if cost == nil then
			return false, "Invalid cost"
		end
		if not EconomyService.SpendCoins(player, cost) then
			return false, "Not enough coins"
		end
		data.StorageLevel = currentLevel + 1
		DataService.SetDirty(player)
		fireDataUpdated(player)
		return true, nil

	else
		return false, "Unknown upgrade"
	end
end

function UpgradeService.GetRollCooldown(player: Player): number
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return 3.0
	end
	local level: number = data.RollSpeedLevel :: number or 0
	local values: { number } = UpgradeConfig.RollSpeed.Values
	if level >= #values then
		return values[#values]
	end
	return values[level + 1] or 3.0
end

function UpgradeService.GetStorageLimit(player: Player): number
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return 30
	end
	local level: number = data.StorageLevel :: number or 0
	local values: { number } = UpgradeConfig.Storage.Values
	if level >= #values then
		return values[#values]
	end
	return values[level + 1] or 30
end

return UpgradeService
