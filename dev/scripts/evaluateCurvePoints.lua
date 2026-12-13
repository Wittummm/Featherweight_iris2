
local result = {}

local function primaryRed(x)
	return 0.7 * 2^( ((x-620)^2) / -580)
end

local function primaryGreen(x)
	return 0.6 * 2^( ((x-530)^2) / -1400)
end

local function primaryBlue(x)
	return (0.9 * 2^( ((x-450)^2) / -170)) + (0.3 * 2^( ((x-485)^2) / -300))
end

for i = 390, 700, 10 do
	table.insert(result, math.floor( primaryBlue(i) *100000)/100000 )
end

print(table.concat(result, ", \n"))