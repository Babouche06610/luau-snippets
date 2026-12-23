--!strict
--[[
FormatTime: seconds into text.

	FormatTime.clock(75)      --> 1:15
	FormatTime.clock(3675)    --> 1:01:15
	FormatTime.words(90061)   --> 1d 1h
]]

local FormatTime = {}

function FormatTime.clock(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local hours, minutes = total // 3600, total % 3600 // 60
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, total % 60)
	end
	return string.format("%d:%02d", minutes, total % 60)
end

-- The two biggest units: enough for "next reward in 3h 20m".
function FormatTime.words(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local units = {
		{ "d", total // 86400 },
		{ "h", total % 86400 // 3600 },
		{ "m", total % 3600 // 60 },
		{ "s", total % 60 },
	}
	for i, unit in units do
		if unit[2] :: number > 0 then
			local text = unit[2] .. unit[1]
			local after = units[i + 1]
			if after and after[2] :: number > 0 then
				text ..= " " .. after[2] .. after[1]
			end
			return text
		end
	end
	return "0s"
end

return FormatTime
