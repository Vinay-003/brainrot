--!strict

local Constants = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Constants)
local CharacterConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.CharacterConfig)
local UpgradeConfig = require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config.UpgradeConfig)
local DataService = require(script.Parent.DataService)

local characterById: { [string]: any } = {}
for _, char in CharacterConfig do
	characterById[char.Id] = char
end

local uidRng: Random = Random.new()

local function generateUid(player: Player): string
	return tostring(player.UserId) .. "_" .. tostring(os.time()) .. "_" .. tostring(uidRng:NextInteger(100000, 999999))
end

local InventoryService = {}

function InventoryService.Init(): ()
	print("[InventoryService] Initialized")
end

function InventoryService.Start(): ()
	print("[InventoryService] Started")
end

function InventoryService.GetInventory(player: Player): { any }
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return {}
	end
	return data.Inventory :: { any }
end

function InventoryService.GetEquipped(player: Player): { string }
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return {}
	end
	return data.Equipped :: { string }
end

function InventoryService.FindItem(player: Player, uid: string): any?
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return nil
	end
	local inventory: { any } = data.Inventory :: { any }
	for _, item in inventory do
		if item.Uid == uid then
			return item
		end
	end
	return nil
end

function InventoryService.AddItem(player: Player, characterId: string): (boolean, any?, string?)
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, nil, "No player data"
	end
	local charDef = characterById[characterId]
	if charDef == nil then
		return false, nil, "Invalid character"
	end
	if not InventoryService.HasInventorySpace(player) then
		return false, nil, "Inventory full"
	end
	local item: { [string]: any } = {
		Uid = generateUid(player),
		CharacterId = characterId,
		CreatedAt = os.time(),
	}
	local inventory: { any } = data.Inventory :: { any }
	table.insert(inventory, item)
	local discovered: { [string]: any } = data.Discovered :: { [string]: any }
	discovered[characterId] = true
	DataService.SetDirty(player)
	return true, item, nil
end

function InventoryService.EquipItem(player: Player, uid: string): (boolean, string?)
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, "No player data"
	end
	local item = InventoryService.FindItem(player, uid)
	if item == nil then
		return false, "Item not found"
	end
	local equipped: { string } = data.Equipped :: { string }
	for _, equippedUid in equipped do
		if equippedUid == uid then
			return true, nil
		end
	end
	if #equipped >= Constants.EQUIP_SLOT_COUNT then
		return false, "Equip slots full"
	end
	table.insert(equipped, uid)
	DataService.SetDirty(player)
	return true, nil
end

function InventoryService.UnequipItem(player: Player, uid: string): (boolean, string?)
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false, "No player data"
	end
	local equipped: { string } = data.Equipped :: { string }
	for i, equippedUid in equipped do
		if equippedUid == uid then
			table.remove(equipped, i)
			DataService.SetDirty(player)
			return true, nil
		end
	end
	return false, "Item not equipped"
end

function InventoryService.GetInventoryLimit(player: Player): number
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return 30
	end
	local level: number = data.StorageLevel :: number or 0
	local values: { number } = UpgradeConfig.Storage.Values
	if level >= #values then
		return values[#values]
	end
	return values[level + 1] or 30
end

function InventoryService.HasInventorySpace(player: Player): boolean
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return false
	end
	local inventorySize: number = #(data.Inventory :: { any })
	local limit: number = InventoryService.GetInventoryLimit(player)
	return inventorySize < limit
end

function InventoryService.GetEquippedCps(player: Player): number
	local data: { [string]: any }? = DataService.GetData(player)
	if data == nil then
		return 0
	end
	local equipped: { string } = data.Equipped :: { string }
	local inventory: { any } = data.Inventory :: { any }
	local total: number = 0
	for _, uid in equipped do
		for _, item in inventory do
			if item.Uid == uid then
				local charDef = characterById[item.CharacterId]
				if charDef then
					total += charDef.CoinsPerSecond :: number
				end
				break
			end
		end
	end
	return total
end

return InventoryService
