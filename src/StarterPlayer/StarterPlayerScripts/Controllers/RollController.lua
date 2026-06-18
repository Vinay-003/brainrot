--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local UIController = require(script.Parent.UIController)
local NotificationController = require(script.Parent.NotificationController)

local RollController = {}

function RollController.Init(): ()
end

function RollController.Start(): ()
	local rollButton: TextButton = UIController.GetRollButton()

	rollButton.MouseButton1Click:Connect(function()
		rollButton.Text = "ROLLING..."
		rollButton.Active = false

		local ok: boolean, response: any = pcall(function()
			return Net.GetRemoteFunction("RequestRoll"):InvokeServer()
		end)

		if ok and response.Success then
			UIController.ShowRollResult(response.Result.Character, response.Result.Item)
			local dataOk: boolean, dataResponse: any = pcall(function()
				return Net.GetRemoteFunction("RequestPlayerData"):InvokeServer()
			end)
			if dataOk and dataResponse.Success then
				UIController.SetCoins(dataResponse.Data.Coins or 0)
			end
		else
			local errMsg: string = "Roll failed"
			if response and response.Error then
				errMsg = response.Error
			end
			NotificationController.Notify(errMsg)
		end

		task.delay(1, function()
			rollButton.Text = "ROLL"
			rollButton.Active = true
		end)
	end)
end

return RollController
