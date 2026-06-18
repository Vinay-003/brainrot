--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE_FUNCTION_NAMES: { string } = {
	"RequestRoll",
	"RequestInventory",
	"RequestEquip",
	"RequestUnequip",
	"RequestUpgrade",
	"RequestUnlockZone",
	"RequestPlayerData",
}

local REMOTE_EVENT_NAMES: { string } = {
	"DataUpdated",
	"RollResult",
	"Notify",
	"InventoryUpdated",
	"CoinsUpdated",
	"ZoneUnlocked",
	"CurrentZoneChanged",
}

local remotesFolder: Folder? = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

local RemoteFunctions: { [string]: RemoteFunction } = {}
for _, name in REMOTE_FUNCTION_NAMES do
	local existing: RemoteFunction? = remotesFolder:FindFirstChild(name) as RemoteFunction?
	if existing then
		RemoteFunctions[name] = existing
	else
		local remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = remotesFolder
		RemoteFunctions[name] = remote
	end
end

local RemoteEvents: { [string]: RemoteEvent } = {}
for _, name in REMOTE_EVENT_NAMES do
	local existing: RemoteEvent? = remotesFolder:FindFirstChild(name) as RemoteEvent?
	if existing then
		RemoteEvents[name] = existing
	else
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotesFolder
		RemoteEvents[name] = remote
	end
end

local Net = {}

function Net.GetRemoteFunction(name: string): RemoteFunction
	local remote = RemoteFunctions[name]
	assert(remote ~= nil, "Unknown RemoteFunction: " .. name)
	return remote
end

function Net.GetRemoteEvent(name: string): RemoteEvent
	local remote = RemoteEvents[name]
	assert(remote ~= nil, "Unknown RemoteEvent: " .. name)
	return remote
end

Net.RemoteFunctions = RemoteFunctions
Net.RemoteEvents = RemoteEvents

return Net
