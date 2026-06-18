--!strict

export type InventoryItem = {
	Uid: string,
	CharacterId: string,
	CreatedAt: number,
}

export type PlayerData = {
	Version: number,
	Coins: number,
	Gems: number,
	Rolls: number,
	BestRarity: string,
	LuckLevel: number,
	RollSpeedLevel: number,
	StorageLevel: number,
	UnlockedZones: { [string]: boolean },
	Inventory: { InventoryItem },
	Equipped: { string },
	Discovered: { [string]: boolean },
	LastRollAt: number,
	LastDailyRewardAt: number,
}

export type CharacterConfigItem = {
	Id: string,
	Name: string,
	Rarity: string,
	CoinsPerSecond: number,
	ModelStyle: string,
	Color: Color3,
}

export type RarityConfigItem = {
	Name: string,
	DisplayName: string,
	BaseWeight: number,
	Color: Color3,
	LuckMultiplier: (luckLevel: number) -> number,
}

export type ZoneConfigItem = {
	Id: string,
	Name: string,
	Cost: number,
	UnlockedByDefault: boolean,
	Multipliers: { [string]: number },
	PadPosition: Vector3,
}

return {}
