--!strict

local function computeLuckCosts(): { number }
	local costs: { number } = {}
	for level = 0, 19 do
		costs[level + 1] = math.floor(250 * (1.55 ^ level))
	end
	return costs
end

local UpgradeConfig = {
	Luck = {
		MaxLevel = 20,
		Costs = computeLuckCosts(),
		CostFn = function(currentLevel: number): number
			return math.floor(250 * (1.55 ^ currentLevel))
		end,
	},
	RollSpeed = {
		MaxLevel = 5,
		Costs = { 0, 250, 1000, 5000, 25000, 100000 },
		Values = { 3.0, 2.7, 2.4, 2.1, 1.8, 1.5 },
	},
	Storage = {
		MaxLevel = 5,
		Costs = { 0, 500, 2500, 10000, 50000, 250000 },
		Values = { 30, 40, 60, 90, 130, 200 },
	},
}

return UpgradeConfig
