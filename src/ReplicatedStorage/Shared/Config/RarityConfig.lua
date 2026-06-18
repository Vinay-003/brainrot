--!strict

local RarityConfig: { [string]: {
	Name: string,
	DisplayName: string,
	BaseWeight: number,
	Color: Color3,
	LuckMultiplier: (luckLevel: number) -> number,
} } = {
	Common = {
		Name = "Common",
		DisplayName = "Common",
		BaseWeight = 6000,
		Color = Color3.fromRGB(128, 128, 128),
		LuckMultiplier = function(_luckLevel: number): number
			return 1.0
		end,
	},
	Uncommon = {
		Name = "Uncommon",
		DisplayName = "Uncommon",
		BaseWeight = 2500,
		Color = Color3.fromRGB(0, 170, 0),
		LuckMultiplier = function(luckLevel: number): number
			return 1.0 + luckLevel * 0.03
		end,
	},
	Rare = {
		Name = "Rare",
		DisplayName = "Rare",
		BaseWeight = 1000,
		Color = Color3.fromRGB(0, 130, 255),
		LuckMultiplier = function(luckLevel: number): number
			return 1.0 + luckLevel * 0.06
		end,
	},
	Epic = {
		Name = "Epic",
		DisplayName = "Epic",
		BaseWeight = 400,
		Color = Color3.fromRGB(160, 32, 240),
		LuckMultiplier = function(luckLevel: number): number
			return 1.0 + luckLevel * 0.10
		end,
	},
	Legendary = {
		Name = "Legendary",
		DisplayName = "Legendary",
		BaseWeight = 90,
		Color = Color3.fromRGB(255, 170, 0),
		LuckMultiplier = function(luckLevel: number): number
			return 1.0 + luckLevel * 0.15
		end,
	},
	Mythic = {
		Name = "Mythic",
		DisplayName = "Mythic",
		BaseWeight = 10,
		Color = Color3.fromRGB(255, 50, 100),
		LuckMultiplier = function(luckLevel: number): number
			return 1.0 + luckLevel * 0.20
		end,
	},
}

return RarityConfig
