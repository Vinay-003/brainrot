--!strict

local FormatNumber = {}

function FormatNumber.Format(value: number): string
	if value < 1000 then
		return tostring(math.floor(value))
	end
	local suffixes: { string } = { "K", "M", "B", "T" }
	local index: number = 0
	local scaled: number = value
	while scaled >= 1000 and index < #suffixes do
		scaled /= 1000
		index += 1
	end
	local formatted: string = string.format("%.1f", scaled)
	if string.sub(formatted, #formatted - 1, #formatted) == ".0" then
		formatted = string.sub(formatted, 1, #formatted - 2)
	end
	return formatted .. suffixes[index]
end

return FormatNumber
