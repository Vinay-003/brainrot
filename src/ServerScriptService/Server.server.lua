--!strict

local Net = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Net"))

local DataService = require(script.Parent.Services.DataService)
local LeaderboardService = require(script.Parent.Services.LeaderboardService)
local ZoneService = require(script.Parent.Services.ZoneService)
local InventoryService = require(script.Parent.Services.InventoryService)
local EconomyService = require(script.Parent.Services.EconomyService)
local UpgradeService = require(script.Parent.Services.UpgradeService)
local RollService = require(script.Parent.Services.RollService)
local RewardService = require(script.Parent.Services.RewardService)

local PlayerLifecycle = require(script.Parent.Systems.PlayerLifecycle)
local IncomeLoop = require(script.Parent.Systems.IncomeLoop)
local AutosaveLoop = require(script.Parent.Systems.AutosaveLoop)

----- Init -----

DataService.Init()
LeaderboardService.Init()
ZoneService.Init()
InventoryService.Init()
EconomyService.Init()
UpgradeService.Init()
RollService.Init()
RewardService.Init()
PlayerLifecycle.Init()
IncomeLoop.Init()
AutosaveLoop.Init()

----- Safety wrapper -----

local function safeInvoke(handler: (Player, ...any) -> any): (Player, ...any) -> any
	return function(player: Player, ...: any): any
		local ok: boolean, result: any = pcall(handler, player, ...)
		if ok then
			return result
		end
		warn("[RollForBrainrot] Remote error:", tostring(result))
		return { Success = false, Error = "Server error" }
	end
end

----- RemoteFunction handlers -----

Net.GetRemoteFunction("RequestRoll").OnServerInvoke = safeInvoke(function(player: Player): { [string]: any }
	local success: boolean, result: any, error: string? = RollService.Roll(player)
	return {
		Success = success,
		Result = result,
		Error = error,
	}
end)

Net.GetRemoteFunction("RequestInventory").OnServerInvoke = safeInvoke(function(player: Player): { [string]: any }
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return { Success = false, Error = "Data not loaded" }
	end
	return {
		Success = true,
		Inventory = data.Inventory,
		Equipped = data.Equipped,
		StorageLimit = UpgradeService.GetStorageLimit(player),
	}
end)

Net.GetRemoteFunction("RequestEquip").OnServerInvoke = safeInvoke(function(player: Player, uid: any): { [string]: any }
	if typeof(uid) ~= "string" then
		return { Success = false, Error = "Invalid uid" }
	end
	local success: boolean, error: string? = InventoryService.EquipItem(player, uid)
	if success then
		local data: { [string]: any }? = DataService.GetData(player)
		if data then
			Net.GetRemoteEvent("InventoryUpdated"):FireClient(player, data.Inventory, data.Equipped)
			Net.GetRemoteEvent("DataUpdated"):FireClient(player, data)
		end
	end
	return { Success = success, Error = error }
end)

Net.GetRemoteFunction("RequestUnequip").OnServerInvoke = safeInvoke(function(player: Player, uid: any): { [string]: any }
	if typeof(uid) ~= "string" then
		return { Success = false, Error = "Invalid uid" }
	end
	local success: boolean, error: string? = InventoryService.UnequipItem(player, uid)
	if success then
		local data: { [string]: any }? = DataService.GetData(player)
		if data then
			Net.GetRemoteEvent("InventoryUpdated"):FireClient(player, data.Inventory, data.Equipped)
			Net.GetRemoteEvent("DataUpdated"):FireClient(player, data)
		end
	end
	return { Success = success, Error = error }
end)

Net.GetRemoteFunction("RequestUpgrade").OnServerInvoke = safeInvoke(function(player: Player, upgradeId: any): { [string]: any }
	if typeof(upgradeId) ~= "string" then
		return { Success = false, Error = "Invalid upgradeId" }
	end
	local success: boolean, error: string? = UpgradeService.BuyUpgrade(player, upgradeId)
	if success then
		LeaderboardService.UpdatePlayer(player)
	end
	return { Success = success, Error = error }
end)

Net.GetRemoteFunction("RequestUnlockZone").OnServerInvoke = safeInvoke(function(player: Player, zoneId: any): { [string]: any }
	if typeof(zoneId) ~= "string" then
		return { Success = false, Error = "Invalid zoneId" }
	end
	local success: boolean, error: string? = ZoneService.UnlockZone(player, zoneId)
	if success then
		LeaderboardService.UpdatePlayer(player)
		EconomyService.PushCoinsUpdate(player)
		local data: { [string]: any }? = DataService.GetData(player)
		if data then
			Net.GetRemoteEvent("DataUpdated"):FireClient(player, data)
		end
	end
	return { Success = success, Error = error }
end)

Net.GetRemoteFunction("RequestPlayerData").OnServerInvoke = safeInvoke(function(player: Player): { [string]: any }
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return { Success = false, Error = "Data not loaded" }
	end
	return {
		Success = true,
		Data = data,
		CurrentZone = ZoneService.GetCurrentZone(player),
		StorageLimit = UpgradeService.GetStorageLimit(player),
		RollCooldown = UpgradeService.GetRollCooldown(player),
	}
end)

----- Start -----

DataService.Start()
LeaderboardService.Start()
ZoneService.Start()
InventoryService.Start()
EconomyService.Start()
UpgradeService.Start()
RollService.Start()
RewardService.Start()
PlayerLifecycle.Start()
IncomeLoop.Start()
AutosaveLoop.Start()

print("[RollForBrainrot] Server started")
