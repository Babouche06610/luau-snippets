--!strict
--[[
WeightedRandom: common things often, rare things rarely.

	local rarities = { Common = 70, Rare = 25, Legendary = 5 }
	WeightedRandom.pick(rarities)               --> usually Common
	WeightedRandom.chance(rarities, "Rare")     --> 0.25, to show the odds to players

The weights don't have to add up to 100. On Roblox, always pick on the server.
]]

local WeightedRandom = {}

local function sum<K>(weights: { [K]: number }): number
	local total = 0
	for _, weight in weights do
		assert(weight >= 0, "a weight can't be negative")
		total += weight
	end
	assert(total > 0, "at least one weight must be above 0")
	return total
end

-- `random` is a number from 0 to 1. Leave it empty, except in tests.
function WeightedRandom.pick<K>(weights: { [K]: number }, random: number?): K
	local left = (random or math.random()) * sum(weights)
	local last: any
	for key, weight in weights do
		if weight > 0 then
			last = key
			left -= weight
			if left < 0 then
				return key
			end
		end
	end
	return last
end

function WeightedRandom.chance<K>(weights: { [K]: number }, key: K): number
	return (weights[key] or 0) / sum(weights)
end

return WeightedRandom
