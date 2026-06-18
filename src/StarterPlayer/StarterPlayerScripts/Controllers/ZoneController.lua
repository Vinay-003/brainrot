--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")

local Net = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Net"))
local UIController = require(script.Parent.UIController)
local NotificationController = require(script.Parent.NotificationController)

local localPlayer: Player = Players.LocalPlayer

local ZoneController = {}

function ZoneController.Init(): ()
end

function ZoneController.Start(): ()
	Net.GetRemoteEvent("CurrentZoneChanged").OnClientEvent:Connect(function(zoneId: string)
		UIController.SetCurrentZone(zoneId)
		NotificationController.Notify("Switched to " .. (zoneId or "unknown"))
	end)

	Net.GetRemoteEvent("ZoneUnlocked").OnClientEvent:Connect(function(zoneId: string)
		NotificationController.Notify("Zone unlocked: " .. (zoneId or "unknown"))
		local ok: boolean, response: any = pcall(function()
			return Net.GetRemoteFunction("RequestPlayerData"):InvokeServer()
		end)
		if ok and response.Success then
			UIController.SetCoins(response.Data.Coins or 0)
		end
	end)

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, player: Player)
		if player ~= localPlayer then
			return
		end
		local promptName: string = prompt.Name or ""
		if string.sub(promptName, 1, 11) == "UnlockZone_" then
			local zoneId: string = string.sub(promptName, 12)
			ZoneController.RequestUnlock(zoneId)
		elseif string.sub(promptName, 1, 9) == "SetZone_" then
			NotificationController.Notify("Walk to the zone platform to switch zones")
		end
	end)
end

function ZoneController.RequestUnlock(zoneId: string): ()
	local ok: boolean, response: any = pcall(function()
		return Net.GetRemoteFunction("RequestUnlockZone"):InvokeServer(zoneId)
	end)
	if ok and response.Success then
		NotificationController.Notify("Zone unlocked!")
	else
		local err: string = "Failed to unlock zone"
		if response and response.Error then
			err = response.Error
		end
		NotificationController.Notify(err)
	end
end

return ZoneController
