--!strict

local ZoneConfig: { [string]: {
	Id: string,
	Name: string,
	Cost: number,
	UnlockedByDefault: boolean,
	Multipliers: { [string]: number },
	PadPosition: Vector3,
} } = {
	Zone1 = {
		Id = "Zone1",
		Name = "Meme Meadow",
		Cost = 0,
		UnlockedByDefault = true,
		Multipliers = {
			Common = 1.0,
			Uncommon = 1.0,
			Rare = 1.0,
			Epic = 1.0,
			Legendary = 1.0,
			Mythic = 1.0,
		},
		PadPosition = Vector3.new(0, 1, -55),
	},
	Zone2 = {
		Id = "Zone2",
		Name = "Snack Desert",
		Cost = 10000,
		UnlockedByDefault = false,
		Multipliers = {
			Common = 0.85,
			Uncommon = 1.1,
			Rare = 1.25,
			Epic = 1.35,
			Legendary = 1.5,
			Mythic = 1.6,
		},
		PadPosition = Vector3.new(-35, 8, -80),
	},
	Zone3 = {
		Id = "Zone3",
		Name = "Neon Toilet City",
		Cost = 100000,
		UnlockedByDefault = false,
		Multipliers = {
			Common = 0.65,
			Uncommon = 1.15,
			Rare = 1.5,
			Epic = 1.8,
			Legendary = 2.1,
			Mythic = 2.4,
		},
		PadPosition = Vector3.new(0, 8, -90),
	},
	Zone4 = {
		Id = "Zone4",
		Name = "Void Brain Dimension",
		Cost = 1000000,
		UnlockedByDefault = false,
		Multipliers = {
			Common = 0.45,
			Uncommon = 1.2,
			Rare = 1.8,
			Epic = 2.4,
			Legendary = 3.2,
			Mythic = 4.0,
		},
		PadPosition = Vector3.new(35, 8, -80),
	},
}

return ZoneConfig
