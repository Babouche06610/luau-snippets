--!strict
--[[
FormatNumber: 1500 -> "1.5K", or 1234567 -> "1,234,567".

	FormatNumber.short(1500)       --> 1.5K
	FormatNumber.commas(1234567)   --> 1,234,567
]]

local FormatNumber = {}

local SUFFIXES = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- Always rounds down: never show 1M to somebody who has 999,999 and cannot pay.
function FormatNumber.short(number: number, decimals: number?): string
	local sign = if number < 0 then "-" else ""
	local size = math.abs(number)
	local step = 0
	while step < #SUFFIXES and size >= 1000 ^ (step + 1) do
		step += 1
	end
	local value = size / 1000 ^ step
	if step == 0 then
		return sign .. tostring(math.floor(value))
	end
	local power = 10 ^ (decimals or 1)
	-- The tiny number makes up for 1.1 being stored as 1.0999999
	value = math.floor(value * power + 1e-9) / power
	return sign .. string.format("%.14g", value) .. SUFFIXES[step]
end

function FormatNumber.commas(number: number): string
	local text = string.format("%.0f", math.floor(math.abs(number)))
	text = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (if number < 0 then "-" else "") .. text
end

return FormatNumber
