--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local UIController = require(script.Parent.UIController)
local NotificationController = require(script.Parent.NotificationController)

local currentInventory: { any } = {}
local currentEquipped: { string } = {}
local currentStorageLimit: number = 30

local function refreshInventory(): ()
	local ok: boolean, response: any = pcall(function()
		return Net.GetRemoteFunction("RequestInventory"):InvokeServer()
	end)
	if ok and response.Success then
		currentInventory = response.Inventory
		currentEquipped = response.Equipped
		currentStorageLimit = response.StorageLimit
		UIController.RenderInventory(currentInventory, currentEquipped, currentStorageLimit)
	else
		local err: string = "Failed to load inventory"
		if response and response.Error then
			err = response.Error
		end
		NotificationController.Notify(err)
	end
end

local InventoryController = {}

function InventoryController.Init(): ()
end

function InventoryController.Start(): ()
	UIController.OnEquipRequest = function(uid: string)
		local ok: boolean, response: any = pcall(function()
			return Net.GetRemoteFunction("RequestEquip"):InvokeServer(uid)
		end)
		if ok and response.Success then
			refreshInventory()
		else
			local err: string = "Equip failed"
			if response and response.Error then
				err = response.Error
			end
			NotificationController.Notify(err)
		end
	end

	UIController.OnUnequipRequest = function(uid: string)
		local ok: boolean, response: any = pcall(function()
			return Net.GetRemoteFunction("RequestUnequip"):InvokeServer(uid)
		end)
		if ok and response.Success then
			refreshInventory()
		else
			local err: string = "Unequip failed"
			if response and response.Error then
				err = response.Error
			end
			NotificationController.Notify(err)
		end
	end

	UIController.GetInventoryButton().MouseButton1Click:Connect(function()
		if UIController.GetInventoryFrame().Visible then
			UIController.ShowInventoryFrame(false)
			return
		end
		UIController.ShowInventoryFrame(true)
		refreshInventory()
	end)

	Net.GetRemoteEvent("InventoryUpdated").OnClientEvent:Connect(function(inventory: { any }, equipped: { string })
		currentInventory = inventory
		currentEquipped = equipped
		if UIController.GetInventoryFrame().Visible then
			UIController.RenderInventory(currentInventory, currentEquipped, currentStorageLimit)
		end
	end)
end

return InventoryController
