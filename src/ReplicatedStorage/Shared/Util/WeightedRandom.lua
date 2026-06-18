--!strict

local WeightedRandom = {}

function WeightedRandom.Choose(weightMap: { [string]: number }, rng: Random?): string?
	local totalWeight: number = 0
	local keys: { string } = {}
	local weights: { number } = {}
	for key, weight in weightMap do
		if weight > 0 then
			totalWeight += weight
			table.insert(keys, key)
			table.insert(weights, weight)
		end
	end
	if totalWeight <= 0 then
		return nil
	end
	local random: Random = rng or Random.new()
	local roll: number = random:NextNumber(0, totalWeight)
	local cumulative: number = 0
	for i, key in keys do
		cumulative += weights[i]
		if roll <= cumulative then
			return key
		end
	end
	return keys[#keys]
end

return WeightedRandom
