-- Turns big numbers and seconds into short UI text.
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- 1234 -> "1.23K". Rounds down, so a player never sees more than they own.
function Format.short(n)
	local sign = n < 0 and "-" or ""
	n = math.abs(n)
	if n < 1000 then
		return sign .. string.format("%d", math.floor(n))
	end
	local index = 1
	while n >= 1000 and index < #SUFFIXES do
		n = n / 1000
		index = index + 1
	end
	local decimals = n < 10 and 2 or n < 100 and 1 or 0
	local factor = 10 ^ decimals
	-- the tiny nudge hides float error such as 1.15 * 100 = 114.999...
	local text = string.format("%." .. decimals .. "f", math.floor(n * factor + 1e-6) / factor)
	if decimals > 0 then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return sign .. text .. SUFFIXES[index]
end

-- 3725 -> "1:02:05", 65 -> "1:05"
function Format.clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor(seconds % 3600 / 60)
	local s = seconds % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%d:%02d", m, s)
end

return Format
