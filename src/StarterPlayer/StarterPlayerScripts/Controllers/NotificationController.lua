--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local UIController = require(script.Parent.UIController)

local NotificationController = {}

function NotificationController.Init(): ()
end

function NotificationController.Start(): ()
	Net.GetRemoteEvent("Notify").OnClientEvent:Connect(function(message: string)
		NotificationController.Notify(message)
	end)
end

function NotificationController.Notify(message: string): ()
	UIController.Notify(message)
end

return NotificationController
