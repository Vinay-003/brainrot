--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local CharacterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("CharacterConfig"))
local UpgradeConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("UpgradeConfig"))

local localPlayer: Player = Players.LocalPlayer

local RARITY_COLORS: { [string]: Color3 } = {
	Common = Color3.fromRGB(128, 128, 128),
	Uncommon = Color3.fromRGB(0, 170, 0),
	Rare = Color3.fromRGB(0, 130, 255),
	Epic = Color3.fromRGB(160, 32, 240),
	Legendary = Color3.fromRGB(255, 170, 0),
	Mythic = Color3.fromRGB(255, 50, 100),
}

local gui: ScreenGui
local mainFrame: Frame
local currencyPanel: Frame
local coinsLabel: TextLabel
local gemsLabel: TextLabel
local zoneLabel: TextLabel
local rollButton: TextButton
local inventoryButton: TextButton
local shopButton: TextButton
local rollResultFrame: Frame
local inventoryFrame: Frame
local shopFrame: Frame
local notificationFrame: Frame
local notificationLabel: TextLabel

local lastNotifyTime: number = 0

local function createFont(name: string): EnumItem
	return Enum.Font[name] or Enum.Font.SourceSansBold
end

local function makeButton(name: string, text: string, size: UDim2, pos: UDim2, parent: Instance): TextButton
	local btn: TextButton = Instance.new("TextButton")
	btn.Name = name
	btn.Text = text
	btn.Size = size
	btn.Position = pos
	btn.Parent = parent
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = createFont("SourceSansBold")
	btn.TextScaled = true
	btn.BorderSizePixel = 2
	btn.BorderColor3 = Color3.fromRGB(80, 80, 80)
	return btn
end

local function makeLabel(name: string, text: string, size: UDim2, pos: UDim2, parent: Instance): TextLabel
	local lbl: TextLabel = Instance.new("TextLabel")
	lbl.Name = name
	lbl.Text = text
	lbl.Size = size
	lbl.Position = pos
	lbl.Parent = parent
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Font = createFont("SourceSansBold")
	lbl.TextScaled = true
	return lbl
end

local function makeFrame(name: string, size: UDim2, pos: UDim2, color: Color3, parent: Instance): Frame
	local f: Frame = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = pos
	f.Parent = parent
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	return f
end

local function buildCurrencyPanel(): ()
	currencyPanel = makeFrame("CurrencyPanel", UDim2.fromOffset(220, 90), UDim2.fromOffset(10, 10), Color3.fromRGB(25, 25, 25), mainFrame)
	currencyPanel.BackgroundTransparency = 0.3

	coinsLabel = makeLabel("CoinsLabel", "Coins: 0", UDim2.fromScale(1, 0.33), UDim2.fromScale(0, 0.05), currencyPanel)
	gemsLabel = makeLabel("GemsLabel", "Gems: 0", UDim2.fromScale(1, 0.33), UDim2.fromScale(0, 0.38), currencyPanel)
	zoneLabel = makeLabel("ZoneLabel", "Zone: Meme Meadow", UDim2.fromScale(1, 0.33), UDim2.fromScale(0, 0.71), currencyPanel)
	zoneLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
end

local function buildRollButton(): ()
	rollButton = makeButton("RollButton", "ROLL", UDim2.fromOffset(180, 80), UDim2.new(0.5, -90, 0.85, -40), mainFrame)
	rollButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	rollButton.BorderColor3 = Color3.fromRGB(255, 100, 100)
	rollButton.Font = createFont("SourceSansBold")
	rollButton.TextSize = 36
	rollButton.TextScaled = false
end

local function buildSideButtons(): ()
	inventoryButton = makeButton("InventoryButton", "INVENTORY", UDim2.fromOffset(130, 50), UDim2.fromOffset(10, 120), mainFrame)
	shopButton = makeButton("ShopButton", "SHOP", UDim2.fromOffset(130, 50), UDim2.fromOffset(10, 180), mainFrame)
end

local function buildRollResultFrame(): ()
	rollResultFrame = makeFrame("RollResultFrame", UDim2.new(0.6, 0, 0.45, 0), UDim2.new(0.2, 0, 0.25, 0), Color3.fromRGB(30, 30, 30), mainFrame)
	rollResultFrame.Visible = false

	makeLabel("ResultTitle", "YOU ROLLED!", UDim2.new(1, 0, 0.15, 0), UDim2.fromScale(0, 0.05), rollResultFrame)
	local closeBtn: TextButton = makeButton("CloseResultBtn", "X", UDim2.fromOffset(40, 40), UDim2.new(1, -45, 0, 5), rollResultFrame)
	closeBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
	closeBtn.MouseButton1Click:Connect(function()
		rollResultFrame.Visible = false
	end)

	local charNameLabel: TextLabel = makeLabel("ResultCharacterName", "", UDim2.new(1, 0, 0.2, 0), UDim2.fromScale(0, 0.22), rollResultFrame)
	charNameLabel.TextScaled = true
	charNameLabel.Font = createFont("SourceSansBold")

	local rarityLabel: TextLabel = makeLabel("ResultRarity", "", UDim2.new(1, 0, 0.15, 0), UDim2.fromScale(0, 0.44), rollResultFrame)
	rarityLabel.TextScaled = true

	local cpsLabel: TextLabel = makeLabel("ResultCps", "", UDim2.new(1, 0, 0.15, 0), UDim2.fromScale(0, 0.61), rollResultFrame)
	cpsLabel.TextScaled = true
	cpsLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
end

local function buildInventoryFrame(): ()
	inventoryFrame = makeFrame("InventoryFrame", UDim2.new(0.9, 0, 0.85, 0), UDim2.new(0.05, 0, 0.05, 0), Color3.fromRGB(20, 20, 20), mainFrame)
	inventoryFrame.Visible = false

	makeLabel("InventoryTitle", "INVENTORY", UDim2.new(1, 0, 0.06, 0), UDim2.fromScale(0, 0.01), inventoryFrame)

	local storageLabel: TextLabel = makeLabel("StorageLabel", "0 / 0", UDim2.new(0.3, 0, 0.04, 0), UDim2.fromScale(0.35, 0.07), inventoryFrame)
	storageLabel.TextColor3 = Color3.fromRGB(200, 200, 200)

	local closeBtn: TextButton = makeButton("CloseInventoryBtn", "CLOSE", UDim2.fromOffset(100, 40), UDim2.new(1, -110, 0, 5), inventoryFrame)
	closeBtn.MouseButton1Click:Connect(function()
		inventoryFrame.Visible = false
	end)

	local scrollingFrame: ScrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "CardScroller"
	scrollingFrame.Size = UDim2.new(1, -20, 0.82, 0)
	scrollingFrame.Position = UDim2.fromScale(0.01, 0.14)
	scrollingFrame.Parent = inventoryFrame
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.ScrollBarThickness = 8
	scrollingFrame.CanvasSize = UDim2.fromScale(0, 0)

	local gridLayout: UIGridLayout = Instance.new("UIGridLayout")
	gridLayout.Parent = scrollingFrame
	gridLayout.CellSize = UDim2.fromOffset(170, 130)
	gridLayout.CellPadding = UDim2.fromOffset(8, 8)
	gridLayout.FillDirection = Enum.FillDirection.Horizontal
	gridLayout.StartCorner = Enum.StartCorner.TopLeft
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
end

local function buildShopFrame(): ()
	shopFrame = makeFrame("ShopFrame", UDim2.new(0.9, 0, 0.85, 0), UDim2.new(0.05, 0, 0.05, 0), Color3.fromRGB(20, 20, 20), mainFrame)
	shopFrame.Visible = false

	makeLabel("ShopTitle", "SHOP", UDim2.new(1, 0, 0.06, 0), UDim2.fromScale(0, 0.01), shopFrame)

	local closeBtn: TextButton = makeButton("CloseShopBtn", "CLOSE", UDim2.fromOffset(100, 40), UDim2.new(1, -110, 0, 5), shopFrame)
	closeBtn.MouseButton1Click:Connect(function()
		shopFrame.Visible = false
	end)

	local contentFrame: ScrollingFrame = Instance.new("ScrollingFrame")
	contentFrame.Name = "ShopContent"
	contentFrame.Size = UDim2.new(1, -20, 0.82, 0)
	contentFrame.Position = UDim2.fromScale(0.01, 0.14)
	contentFrame.Parent = shopFrame
	contentFrame.BackgroundTransparency = 1
	contentFrame.ScrollBarThickness = 8
	contentFrame.CanvasSize = UDim2.fromScale(0, 0)
end

local function buildNotificationFrame(): ()
	notificationFrame = makeFrame("NotificationFrame", UDim2.new(0.7, 0, 0.08, 0), UDim2.new(0.15, 0, 0.46, 0), Color3.fromRGB(30, 30, 30), mainFrame)
	notificationFrame.Visible = false
	notificationFrame.BackgroundTransparency = 0.2

	notificationLabel = makeLabel("NotificationLabel", "", UDim2.new(1, -10, 1, 0), UDim2.fromScale(0.02, 0), notificationFrame)
	notificationLabel.TextWrapped = true
end

local function buildGui(): ()
	gui = Instance.new("ScreenGui")
	gui.Name = "RollForBrainrotGui"
	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	gui.ResetOnSpawn = false

	mainFrame = makeFrame("MainFrame", UDim2.new(1, 0, 1, 0), UDim2.fromScale(0, 0), Color3.fromRGB(15, 15, 15), gui)
	mainFrame.BackgroundTransparency = 0.5

	buildCurrencyPanel()
	buildRollButton()
	buildSideButtons()
	buildRollResultFrame()
	buildInventoryFrame()
	buildShopFrame()
	buildNotificationFrame()
end

local UIController = {}

function UIController.OnEquipRequest(uid: string): () end
function UIController.OnUnequipRequest(uid: string): () end
function UIController.OnBuyUpgrade(upgradeId: string): () end

function UIController.Init(): ()
end

function UIController.Start(): ()
	buildGui()
end

function UIController.GetRollButton(): TextButton
	return rollButton
end

function UIController.GetInventoryButton(): TextButton
	return inventoryButton
end

function UIController.GetShopButton(): TextButton
	return shopButton
end

function UIController.GetInventoryFrame(): Frame
	return inventoryFrame
end

function UIController.GetShopFrame(): Frame
	return shopFrame
end

function UIController.GetRollResultFrame(): Frame
	return rollResultFrame
end

function UIController.GetNotificationFrame(): Frame
	return notificationFrame
end

function UIController.SetCoins(coins: number): ()
	coinsLabel.Text = "Coins: " .. tostring(math.floor(coins))
end

function UIController.SetGems(gems: number): ()
	gemsLabel.Text = "Gems: " .. tostring(math.floor(gems))
end

function UIController.SetCurrentZone(zoneId: string): ()
	local zoneNames: { [string]: string } = {
		Zone1 = "Meme Meadow",
		Zone2 = "Snack Desert",
		Zone3 = "Neon Toilet City",
		Zone4 = "Void Brain Dimension",
	}
	local displayName: string = zoneNames[zoneId] or zoneId
	zoneLabel.Text = "Zone: " .. displayName
end

function UIController.ShowRollResult(characterData: any, _itemData: any): ()
	local charName: TextLabel? = rollResultFrame:FindFirstChild("ResultCharacterName") as TextLabel?
	local rarityLbl: TextLabel? = rollResultFrame:FindFirstChild("ResultRarity") as TextLabel?
	local cpsLbl: TextLabel? = rollResultFrame:FindFirstChild("ResultCps") as TextLabel?
	if charName then charName.Text = characterData.Name or "???" end
	if rarityLbl then
		local rarity: string = characterData.Rarity or "Common"
		rarityLbl.Text = rarity
		rarityLbl.TextColor3 = RARITY_COLORS[rarity] or Color3.fromRGB(255, 255, 255)
	end
	if cpsLbl then
		cpsLbl.Text = tostring(characterData.CoinsPerSecond or 0) .. " coins/sec"
	end
	rollResultFrame.Visible = true
end

function UIController.ShowInventoryFrame(visible: boolean): ()
	inventoryFrame.Visible = visible
end

function UIController.ShowShopFrame(visible: boolean): ()
	shopFrame.Visible = visible
end

function UIController.RenderInventory(inventory: { any }, equipped: { string }, storageLimit: number): ()
	local invFrame: Frame = inventoryFrame
	local scroller: ScrollingFrame? = invFrame:FindFirstChild("CardScroller") as ScrollingFrame?
	if scroller == nil then
		return
	end

	for _, child in scroller:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local equippedSet: { [string]: boolean } = {}
	for _, uid in equipped do
		equippedSet[uid] = true
	end

	local storageLabel: TextLabel? = invFrame:FindFirstChild("StorageLabel") as TextLabel?
	if storageLabel then
		storageLabel.Text = tostring(#inventory) .. " / " .. tostring(storageLimit)
	end

	local layoutOrder: number = 0
	for _, item in inventory do
		layoutOrder += 1
		local charId: string = item.CharacterId or ""
		local charDef: any = nil
		for _, c in CharacterConfig do
			if c.Id == charId then
				charDef = c
				break
			end
		end
		if charDef == nil then
			continue
		end

		local card: Frame = Instance.new("Frame")
		card.Name = "Card_" .. (item.Uid or "unknown")
		card.Size = UDim2.fromScale(1, 1)
		card.Parent = scroller
		card.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
		card.BorderSizePixel = 1
		card.BorderColor3 = Color3.fromRGB(60, 60, 60)
		card.LayoutOrder = layoutOrder

		local rarityColor: Color3 = RARITY_COLORS[charDef.Rarity] or Color3.fromRGB(128, 128, 128)

		local nameLbl: TextLabel = makeLabel("CardName", charDef.Name or "???", UDim2.new(1, -4, 0.3, 0), UDim2.fromScale(0.02, 0.02), card)
		nameLbl.TextScaled = true
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left

		local rarityLbl: TextLabel = makeLabel("CardRarity", charDef.Rarity or "", UDim2.new(1, -4, 0.2, 0), UDim2.fromScale(0.02, 0.32), card)
		rarityLbl.TextScaled = true
		rarityLbl.TextColor3 = rarityColor
		rarityLbl.TextXAlignment = Enum.TextXAlignment.Left

		local cpsLbl: TextLabel = makeLabel("CardCps", tostring(charDef.CoinsPerSecond or 0) .. "/s", UDim2.new(1, -4, 0.2, 0), UDim2.fromScale(0.02, 0.52), card)
		cpsLbl.TextScaled = true
		cpsLbl.TextColor3 = Color3.fromRGB(255, 215, 0)
		cpsLbl.TextXAlignment = Enum.TextXAlignment.Left

		local isEquipped: boolean = equippedSet[item.Uid] == true
		local actionBtn: TextButton = makeButton("ActionBtn", isEquipped and "UNEQUIP" or "EQUIP", UDim2.new(0.9, 0, 0.2, 0), UDim2.fromScale(0.05, 0.75), card)
		actionBtn.BackgroundColor3 = isEquipped and Color3.fromRGB(150, 80, 30) or Color3.fromRGB(40, 120, 40)
		actionBtn.TextScaled = true
		actionBtn.MouseButton1Click:Connect(function()
			if isEquipped then
				if UIController.OnUnequipRequest then
					UIController.OnUnequipRequest(item.Uid)
				end
			else
				if UIController.OnEquipRequest then
					UIController.OnEquipRequest(item.Uid)
				end
			end
		end)
	end

	task.wait(0.05)
	if scroller:FindFirstChildOfClass("UIGridLayout") then
		local grid: UIGridLayout = scroller:FindFirstChildOfClass("UIGridLayout")
		scroller.CanvasSize = UDim2.fromOffset(0, grid.AbsoluteContentSize.Y + 10)
	end
end

function UIController.RenderShop(playerData: any): ()
	local shopContent: ScrollingFrame? = shopFrame:FindFirstChild("ShopContent") as ScrollingFrame?
	if shopContent == nil then
		return
	end

	for _, child in shopContent:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local upgrades: { { id: string, name: string, level: number, maxLevel: number, config: any } } = {
		{
			id = "Luck",
			name = "Luck",
			level = playerData.LuckLevel or 0,
			maxLevel = UpgradeConfig.Luck.MaxLevel,
			config = UpgradeConfig.Luck,
		},
		{
			id = "RollSpeed",
			name = "Roll Speed",
			level = playerData.RollSpeedLevel or 0,
			maxLevel = UpgradeConfig.RollSpeed.MaxLevel,
			config = UpgradeConfig.RollSpeed,
		},
		{
			id = "Storage",
			name = "Storage",
			level = playerData.StorageLevel or 0,
			maxLevel = UpgradeConfig.Storage.MaxLevel,
			config = UpgradeConfig.Storage,
		},
	}

	local yPos: number = 0
	for _, upg in upgrades do
		local row: Frame = makeFrame("Row_" .. upg.id, UDim2.new(1, -10, 0, 100), UDim2.fromOffset(5, yPos), Color3.fromRGB(30, 30, 30), shopContent)
		row.BorderSizePixel = 1
		row.BorderColor3 = Color3.fromRGB(60, 60, 60)

		makeLabel("UpgName", upg.name, UDim2.fromOffset(200, 25), UDim2.fromOffset(8, 5), row)

		local levelText: string = "Level " .. tostring(upg.level) .. " / " .. tostring(upg.maxLevel)
		if upg.level >= upg.maxLevel then
			levelText = "MAX LEVEL"
		end
		local levelLbl: TextLabel = makeLabel("UpgLevel", levelText, UDim2.fromOffset(200, 20), UDim2.fromOffset(8, 30), row)
		levelLbl.TextXAlignment = Enum.TextXAlignment.Left

		local costText: string = ""
		local canBuy: boolean = upg.level < upg.maxLevel
		if canBuy then
			local costNum: number = 0
			if upg.id == "Luck" then
				if upg.config.Costs and upg.config.Costs[upg.level + 1] then
					costNum = upg.config.Costs[upg.level + 1]
				end
			else
				if upg.config.Costs and upg.config.Costs[upg.level + 2] then
					costNum = upg.config.Costs[upg.level + 2]
				end
			end
			costText = "Cost: " .. tostring(costNum) .. " coins"
		end

		local costLbl: TextLabel = makeLabel("UpgCost", costText, UDim2.fromOffset(200, 20), UDim2.fromOffset(8, 50), row)
		costLbl.TextXAlignment = Enum.TextXAlignment.Left
		costLbl.TextColor3 = canBuy and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(100, 100, 100)

		local buyBtn: TextButton = makeButton("BuyBtn", canBuy and "BUY" or "MAX", UDim2.fromOffset(100, 40), UDim2.new(1, -110, 0.5, -20), row)
		buyBtn.BackgroundColor3 = canBuy and Color3.fromRGB(40, 120, 40) or Color3.fromRGB(60, 60, 60)
		buyBtn.Visible = true
		if canBuy then
			local capturedId: string = upg.id
			buyBtn.MouseButton1Click:Connect(function()
				if UIController.OnBuyUpgrade then
					UIController.OnBuyUpgrade(capturedId)
				end
			end)
		end

		yPos += 105
	end

	shopContent.CanvasSize = UDim2.fromOffset(0, yPos + 10)
end

function UIController.Notify(message: string): ()
	notificationLabel.Text = message
	notificationFrame.Visible = true
	lastNotifyTime = os.clock()
	task.delay(3, function()
		if os.clock() - lastNotifyTime >= 2.9 then
			notificationFrame.Visible = false
		end
	end)
end

return UIController
