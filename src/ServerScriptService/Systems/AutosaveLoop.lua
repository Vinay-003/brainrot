--!strict

local Constants = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Constants)
local DataService = require(script.Parent.Parent.Services.DataService)

local started: boolean = false

local AutosaveLoop = {}

function AutosaveLoop.Init(): ()
	print("[AutosaveLoop] Initialized")
end

function AutosaveLoop.Start(): ()
	if started then
		return
	end
	started = true

	task.spawn(function()
		while true do
			task.wait(Constants.AUTOSAVE_INTERVAL)
			DataService.SaveDirtyPlayers()
		end
	end)

	print("[AutosaveLoop] Started")
end

return AutosaveLoop
