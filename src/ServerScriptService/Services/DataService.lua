--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Constants = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Constants)

local DATASTORE_NAME: string = "RollForBrainrot_PlayerData_v1"
local MAX_RETRIES: number = 3
local RETRY_DELAY: number = 2

local dataStore: DataStore = DataStoreService:GetDataStore(DATASTORE_NAME)

local function defaultData(): { [string]: any }
	return {
		Version = Constants.DATA_VERSION,
		Coins = 0,
		Gems = 0,
		Rolls = 0,
		BestRarity = "None",
		LuckLevel = 0,
		RollSpeedLevel = 0,
		StorageLevel = 0,
		UnlockedZones = { Zone1 = true },
		Inventory = {},
		Equipped = {},
		Discovered = {},
		LastRollAt = 0,
		LastDailyRewardAt = 0,
	}
end

local function deepCopy(t: { [any]: any }): { [any]: any }
	local copy: { [any]: any } = {}
	for k, v in t do
		if typeof(v) == "table" then
			copy[k] = deepCopy(v :: { [any]: any })
		else
			copy[k] = v
		end
	end
	return copy
end

local function reconcileData(data: { [string]: any }, defaults: { [string]: any }): ()
	for k, defaultVal in defaults do
		if data[k] == nil then
			if typeof(defaultVal) == "table" then
				data[k] = deepCopy(defaultVal :: { [any]: any })
			else
				data[k] = defaultVal
			end
		elseif typeof(defaultVal) == "table" and typeof(data[k]) == "table" then
			reconcileData(data[k] :: { [string]: any }, defaultVal :: { [string]: any })
		end
	end
	if data.UnlockedZones ~= nil then
		(data.UnlockedZones :: { [string]: boolean }).Zone1 = true
	end
end

local DataService = {
	playerDataByUserId = {} :: { [number]: { [string]: any } },
	dirtyByUserId = {} :: { [number]: boolean },
	loadingByUserId = {} :: { [number]: boolean },
}

function DataService.Init(): ()
	print("[DataService] Initialized")
end

function DataService.Start(): ()
	print("[DataService] Started")
end

function DataService.LoadPlayer(player: Player): boolean
	local userId: number = player.UserId
	local key: string = "player_" .. tostring(userId)

	DataService.loadingByUserId[userId] = true

	local loadedData: { [string]: any }? = nil
	local success: boolean = false

	for attempt = 1, MAX_RETRIES do
		local ok: boolean, result: any = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if ok then
			if result ~= nil then
				loadedData = result :: { [string]: any }
			else
				loadedData = nil
			end
			success = true
			break
		else
			warn("[DataService] GetAsync failed for", player.Name, "attempt", attempt, ":", tostring(result))
			if attempt < MAX_RETRIES then
				task.wait(RETRY_DELAY)
			end
		end
	end

	if not success then
		warn("[DataService] Failed to load data for", player.Name, "after", MAX_RETRIES, "attempts")
		DataService.loadingByUserId[userId] = false
		return false
	end

	if loadedData == nil then
		loadedData = deepCopy(defaultData())
		print("[DataService] New player data created for", player.Name)
	else
		reconcileData(loadedData, defaultData())
		print("[DataService] Data loaded for", player.Name)
	end

	DataService.playerDataByUserId[userId] = loadedData
	DataService.dirtyByUserId[userId] = false
	DataService.loadingByUserId[userId] = false

	return true
end

function DataService.SavePlayer(player: Player): boolean
	local userId: number = player.UserId
	local data: { [string]: any }? = DataService.playerDataByUserId[userId]
	if data == nil then
		return false
	end

	local key: string = "player_" .. tostring(userId)
	local success: boolean = false

	for attempt = 1, MAX_RETRIES do
		local ok: boolean, err: any = pcall(function()
			dataStore:UpdateAsync(key, function(_old: any): { [string]: any }
				return data :: { [string]: any }
			end)
		end)
		if ok then
			success = true
			break
		else
			warn("[DataService] UpdateAsync failed for", player.Name, "attempt", attempt, ":", tostring(err))
			if attempt < MAX_RETRIES then
				task.wait(RETRY_DELAY)
			end
		end
	end

	if success then
		DataService.dirtyByUserId[userId] = false
	else
		warn("[DataService] Failed to save data for", player.Name, "after", MAX_RETRIES, "attempts")
	end

	return success
end

function DataService.SaveAll(): ()
	for _, player in Players:GetPlayers() do
		if DataService.playerDataByUserId[player.UserId] ~= nil then
			DataService.SavePlayer(player)
		end
	end
end

function DataService.SaveDirtyPlayers(): ()
	for _, player in Players:GetPlayers() do
		local userId: number = player.UserId
		if DataService.dirtyByUserId[userId] and DataService.playerDataByUserId[userId] ~= nil then
			DataService.SavePlayer(player)
		end
	end
end

function DataService.GetData(player: Player): { [string]: any }?
	return DataService.playerDataByUserId[player.UserId]
end

function DataService.SetDirty(player: Player): ()
	DataService.dirtyByUserId[player.UserId] = true
end

function DataService.ClearPlayer(player: Player): ()
	local userId: number = player.UserId
	DataService.playerDataByUserId[userId] = nil
	DataService.dirtyByUserId[userId] = nil
	DataService.loadingByUserId[userId] = nil
end

function DataService.AddCoins(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end
	local data: { [string]: any }? = DataService.playerDataByUserId[player.UserId]
	if data == nil then
		return false
	end
	data.Coins += math.floor(amount)
	DataService.dirtyByUserId[player.UserId] = true
	return true
end

function DataService.SpendCoins(player: Player, amount: number): boolean
	if amount <= 0 then
		return false
	end
	local data: { [string]: any }? = DataService.playerDataByUserId[player.UserId]
	if data == nil then
		return false
	end
	local cost: number = math.floor(amount)
	if data.Coins < cost then
		return false
	end
	data.Coins -= cost
	DataService.dirtyByUserId[player.UserId] = true
	return true
end

function DataService.HasCoins(player: Player, amount: number): boolean
	local data: { [string]: any }? = DataService.playerDataByUserId[player.UserId]
	if data == nil then
		return false
	end
	return data.Coins >= math.floor(amount)
end

return DataService
