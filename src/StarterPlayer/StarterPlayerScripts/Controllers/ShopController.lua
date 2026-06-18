--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local UIController = require(script.Parent.UIController)
local NotificationController = require(script.Parent.NotificationController)

local currentPlayerData: any = nil

local function refreshShop(): ()
	local ok: boolean, response: any = pcall(function()
		return Net.GetRemoteFunction("RequestPlayerData"):InvokeServer()
	end)
	if ok and response.Success then
		currentPlayerData = response.Data
		UIController.SetCoins(currentPlayerData.Coins or 0)
		UIController.RenderShop(currentPlayerData)
	else
		NotificationController.Notify("Failed to load shop data")
	end
end

local ShopController = {}

function ShopController.Init(): ()
end

function ShopController.Start(): ()
	UIController.OnBuyUpgrade = function(upgradeId: string)
		local ok: boolean, response: any = pcall(function()
			return Net.GetRemoteFunction("RequestUpgrade"):InvokeServer(upgradeId)
		end)
		if ok and response.Success then
			NotificationController.Notify(tostring(upgradeId) .. " upgraded!")
			refreshShop()
		else
			local err: string = "Purchase failed"
			if response and response.Error then
				err = response.Error
			end
			NotificationController.Notify(err)
		end
	end

	UIController.GetShopButton().MouseButton1Click:Connect(function()
		if UIController.GetShopFrame().Visible then
			UIController.ShowShopFrame(false)
			return
		end
		UIController.ShowShopFrame(true)
		refreshShop()
	end)

	Net.GetRemoteEvent("DataUpdated").OnClientEvent:Connect(function(_data: any)
		if UIController.GetShopFrame().Visible then
			refreshShop()
		end
	end)
end

return ShopController
