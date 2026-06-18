--!strict

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ZoneService = require(ServerScriptService.Services.ZoneService)
local ZoneConfig = require(ReplicatedStorage.Shared.Config.ZoneConfig)
local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

----- Helpers -----

local function createPart(name: string, size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function createBillboard(part: Part, text: string, yOffset: number): BillboardGui
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(200, 50)
	billboard.StudsOffset = Vector3.new(0, yOffset, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.TextScaled = true
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.SourceSansBold
	label.Parent = billboard

	return billboard
end

local function createPrompt(parent: Instance, name: string, actionText: string, objectText: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.MaxActivationDistance = 12
	prompt.HoldDuration = 0
	prompt.Parent = parent
	return prompt
end

local function setupZonePad(pad: Part, zoneId: string): ()
	pad.Touched:Connect(function(hit: BasePart)
		local character: Model? = hit.Parent as Model?
		if character == nil then
			return
		end
		local player: Player? = Players:GetPlayerFromCharacter(character)
		if player == nil then
			return
		end
		ZoneService.SetCurrentZone(player, zoneId)
	end)
end

local function createNPC(name: string, position: Vector3, size: Vector3, color: Color3, promptName: string, actionText: string, objectText: string, parent: Instance): Part
	local npc = createPart(name, size, position, color, parent)
	createPrompt(npc, promptName, actionText, objectText)
	return npc
end

local function createCharacterStatue(charConfig: any, position: Vector3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = "Statue_" .. (charConfig.Id or "unknown")
	part.Size = Vector3.new(2, 4, 2)
	part.Position = position
	part.Color = charConfig.Color or Color3.fromRGB(200, 200, 200)
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(160, 70)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(1, 0.5)
	nameLabel.Position = UDim2.fromScale(0, 0)
	nameLabel.Text = charConfig.Name or "???"
	nameLabel.TextScaled = true
	nameLabel.BackgroundTransparency = 1
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.Font = Enum.Font.SourceSansBold
	nameLabel.Parent = billboard

	local infoLabel = Instance.new("TextLabel")
	infoLabel.Size = UDim2.fromScale(1, 0.5)
	infoLabel.Position = UDim2.fromScale(0, 0.5)
	infoLabel.Text = (charConfig.Rarity or "") .. " | " .. tostring(charConfig.CoinsPerSecond or 0) .. "/s"
	infoLabel.TextScaled = true
	infoLabel.BackgroundTransparency = 1
	infoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	infoLabel.Font = Enum.Font.SourceSans
	infoLabel.Parent = billboard

	return part
end

----- Setup folder -----

local mapFolder: Folder? = Workspace:FindFirstChild("GeneratedMap") as Folder?
if mapFolder ~= nil then
	for _, child in mapFolder:GetChildren() do
		child:Destroy()
	end
else
	mapFolder = Instance.new("Folder")
	mapFolder.Name = "GeneratedMap"
	mapFolder.Parent = Workspace
end

----- Baseplate -----

createPart("Baseplate", Vector3.new(220, 1, 220), Vector3.new(0, 0, 0), Color3.fromRGB(35, 35, 40), mapFolder)

----- Spawn pad -----

local spawnPad: Part = createPart("SpawnPad", Vector3.new(24, 1, 24), Vector3.new(0, 1, 0), Color3.fromRGB(50, 150, 50), mapFolder)

----- Roll platform -----

local rollPlatform: Part = createPart("RollPlatform", Vector3.new(34, 1, 24), Vector3.new(0, 1, -35), Color3.fromRGB(200, 50, 50), mapFolder)

----- Upgrade shop -----

createPart("UpgradeShop", Vector3.new(36, 1, 30), Vector3.new(-55, 1, -15), Color3.fromRGB(50, 80, 180), mapFolder)

----- Collection gallery -----

createPart("CollectionGallery", Vector3.new(44, 1, 34), Vector3.new(55, 1, -15), Color3.fromRGB(120, 40, 160), mapFolder)

----- Leaderboard wall -----

createPart("LeaderboardWall", Vector3.new(70, 28, 2), Vector3.new(0, 14, 55), Color3.fromRGB(20, 20, 20), mapFolder)

----- Zone pads -----

local zonePadData: { { zoneId: string, position: Vector3, size: Vector3, color: Color3 } } = {
	{ zoneId = "Zone1", position = Vector3.new(0, 1, -55), size = Vector3.new(24, 1, 18), color = Color3.fromRGB(50, 200, 50) },
	{ zoneId = "Zone2", position = Vector3.new(-35, 1, -80), size = Vector3.new(26, 1, 18), color = Color3.fromRGB(200, 200, 50) },
	{ zoneId = "Zone3", position = Vector3.new(0, 1, -90), size = Vector3.new(26, 1, 18), color = Color3.fromRGB(200, 100, 50) },
	{ zoneId = "Zone4", position = Vector3.new(35, 1, -80), size = Vector3.new(26, 1, 18), color = Color3.fromRGB(150, 50, 200) },
}

for _, zd in zonePadData do
	local pad: Part = createPart("ZonePad_" .. zd.zoneId, zd.size, zd.position, zd.color, mapFolder)
	setupZonePad(pad, zd.zoneId)
end

----- Zone gates with unlock prompts -----

local zoneGateData: { { zoneId: string, position: Vector3, size: Vector3, color: Color3 } } = {
	{ zoneId = "Zone2", position = Vector3.new(-35, 8, -80), size = Vector3.new(26, 16, 4), color = Color3.fromRGB(180, 180, 50) },
	{ zoneId = "Zone3", position = Vector3.new(0, 8, -90), size = Vector3.new(26, 16, 4), color = Color3.fromRGB(180, 100, 50) },
	{ zoneId = "Zone4", position = Vector3.new(35, 8, -80), size = Vector3.new(26, 16, 4), color = Color3.fromRGB(130, 50, 180) },
}

for _, gd in zoneGateData do
	local gate: Part = createPart("Gate_" .. gd.zoneId, gd.size, gd.position, gd.color, mapFolder)
	gate.Transparency = 0.3
	local zoneDef: any = ZoneConfig[gd.zoneId]
	local costStr: string = ""
	if zoneDef then
		costStr = tostring(zoneDef.Cost) .. " coins"
	end
	createPrompt(gate, "UnlockZone_" .. gd.zoneId, "Unlock", zoneDef.Name .. " - " .. costStr)
end

----- NPCs -----

createNPC("TutorialNPC", Vector3.new(15, 3, 0), Vector3.new(2, 5, 2), Color3.fromRGB(100, 150, 255), "TutorialPrompt", "Help", "Tutorial", mapFolder)
createNPC("UpgradeNPC", Vector3.new(-55, 3, 5), Vector3.new(2, 5, 2), Color3.fromRGB(255, 200, 50), "OpenShopPrompt", "Open", "Upgrade Shop", mapFolder)
createNPC("CollectionNPC", Vector3.new(55, 3, 5), Vector3.new(2, 5, 2), Color3.fromRGB(180, 100, 255), "OpenInventoryPrompt", "Open", "Collection", mapFolder)
createNPC("ZoneNPC", Vector3.new(0, 3, -70), Vector3.new(2, 5, 2), Color3.fromRGB(200, 200, 200), "ZoneInfoPrompt", "Info", "Zones", mapFolder)

----- Character display statues -----

local statueStartX: number = 35
local statueStartZ: number = 5
local statueSpacing: number = 4
local statuesPerRow: number = 8
local statueY: number = 3

for i, charConfig in CharacterConfig do
	local row: number = math.floor((i - 1) / statuesPerRow)
	local col: number = (i - 1) % statuesPerRow
	local pos: Vector3 = Vector3.new(statueStartX + col * statueSpacing, statueY, statueStartZ + row * statueSpacing)
	createCharacterStatue(charConfig, pos, mapFolder)
end

----- Signs -----

local signAnchor: Part = createPart("RollSignAnchor", Vector3.new(8, 1, 2), Vector3.new(0, 7, -35), Color3.fromRGB(40, 40, 40), mapFolder)
signAnchor.Transparency = 0.5
createBillboard(signAnchor, "ROLL FOR BRAINROT", 3)

local upgradeSignAnchor: Part = createPart("UpgradeSignAnchor", Vector3.new(8, 1, 2), Vector3.new(-55, 7, -15), Color3.fromRGB(40, 40, 40), mapFolder)
upgradeSignAnchor.Transparency = 0.5
createBillboard(upgradeSignAnchor, "UPGRADES", 3)

local collectionSignAnchor: Part = createPart("CollectionSignAnchor", Vector3.new(8, 1, 2), Vector3.new(55, 7, -15), Color3.fromRGB(40, 40, 40), mapFolder)
collectionSignAnchor.Transparency = 0.5
createBillboard(collectionSignAnchor, "COLLECTION", 3)

local zoneSignAnchor: Part = createPart("ZoneSignAnchor", Vector3.new(10, 1, 2), Vector3.new(0, 13, -55), Color3.fromRGB(40, 40, 40), mapFolder)
zoneSignAnchor.Transparency = 0.5
createBillboard(zoneSignAnchor, "UNLOCK BETTER ZONES", 3)

print("[MapBuilder] Map generated")
