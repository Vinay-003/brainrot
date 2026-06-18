--!strict

local ZoneConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.ZoneConfig)
local Net = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Net)
local DataService = require(script.Parent.DataService)

local defaultZoneId: string = "Zone1"

local ZoneService = {
	currentZoneByUserId = {} :: { [number]: string },
}

function ZoneService.Init(): ()
	print("[ZoneService] Initialized")
end

function ZoneService.Start(): ()
	print("[ZoneService] Started")
end

function ZoneService.ClearPlayer(player: Player): ()
	ZoneService.currentZoneByUserId[player.UserId] = nil
end

function ZoneService.GetCurrentZone(player: Player): string
	return ZoneService.currentZoneByUserId[player.UserId] or defaultZoneId
end

function ZoneService.SetCurrentZone(player: Player, zoneId: string): boolean
	local zoneConfig = ZoneConfig[zoneId]
	if zoneConfig == nil then
		return false
	end
	if not ZoneService.IsZoneUnlocked(player, zoneId) then
		return false
	end
	ZoneService.currentZoneByUserId[player.UserId] = zoneId
	Net.GetRemoteEvent("CurrentZoneChanged"):FireClient(player, zoneId)
	return true
end

function ZoneService.IsZoneUnlocked(player: Player, zoneId: string): boolean
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false
	end
	local unlockedZones: { [string]: any }? = data.UnlockedZones :: { [string]: any }?
	if unlockedZones == nil then
		return false
	end
	return unlockedZones[zoneId] == true
end

function ZoneService.UnlockZone(player: Player, zoneId: string): (boolean, string?)
	local zoneConfig = ZoneConfig[zoneId]
	if zoneConfig == nil then
		return false, "Zone does not exist"
	end
	if ZoneService.IsZoneUnlocked(player, zoneId) then
		return true, "Already unlocked"
	end
	local cost: number = zoneConfig.Cost :: number
	if not DataService.HasCoins(player, cost) then
		return false, "Not enough coins"
	end
	if not DataService.SpendCoins(player, cost) then
		return false, "Failed to spend coins"
	end
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, "No player data"
	end
	data.UnlockedZones[zoneId] = true
	DataService.SetDirty(player)
	Net.GetRemoteEvent("ZoneUnlocked"):FireClient(player, zoneId)
	return true, nil
end

function ZoneService.GetZoneMultipliers(player: Player): { [string]: number }
	local zoneId: string = ZoneService.GetCurrentZone(player)
	local zoneConfig = ZoneConfig[zoneId]
	if zoneConfig == nil then
		return ZoneConfig[defaultZoneId].Multipliers :: { [string]: number }
	end
	return zoneConfig.Multipliers :: { [string]: number }
end

return ZoneService
