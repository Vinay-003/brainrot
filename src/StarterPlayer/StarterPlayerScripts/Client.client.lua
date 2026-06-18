--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UIController = require(script.Parent.Controllers.UIController)
local NotificationController = require(script.Parent.Controllers.NotificationController)
local RollController = require(script.Parent.Controllers.RollController)
local InventoryController = require(script.Parent.Controllers.InventoryController)
local ShopController = require(script.Parent.Controllers.ShopController)
local ZoneController = require(script.Parent.Controllers.ZoneController)

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))

UIController.Init()
NotificationController.Init()
RollController.Init()
InventoryController.Init()
ShopController.Init()
ZoneController.Init()

UIController.Start()
NotificationController.Start()
RollController.Start()
InventoryController.Start()
ShopController.Start()
ZoneController.Start()

local ok: boolean, response: any = pcall(function()
	return Net.GetRemoteFunction("RequestPlayerData"):InvokeServer()
end)
if ok and response.Success then
	local data: any = response.Data
	UIController.SetCoins(data.Coins or 0)
	UIController.SetGems(data.Gems or 0)
	UIController.SetCurrentZone(response.CurrentZone or "Zone1")
end

print("[RollForBrainrot] Client started")
