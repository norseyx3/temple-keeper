--!strict
local Format = {}

local units = { "", "K", "M", "B", "T", "Qa", "Qi" }

function Format.number(value: number): string
	if value < 1000 then
		return tostring(math.floor(value))
	end
	local index = 1
	while value >= 999.95 and index < #units do
		value /= 1000
		index += 1
	end
	if value >= 100 then
		return string.format("%.0f%s", math.floor(value), units[index])
	end
	local text = string.format("%.1f", math.floor(value * 10) / 10)
	return (text:gsub("%.0$", "")) .. units[index]
end

function Format.time(seconds: number): string
	seconds = math.max(0, math.ceil(seconds))
	if seconds < 60 then
		return `{seconds}s`
	elseif seconds < 3600 then
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	return string.format("%dh %02dm", seconds // 3600, seconds % 3600 // 60)
end

function Format.percent(value: number): string
	local text = string.format("%.1f", value * 100)
	return (text:gsub("%.0$", "")) .. "%"
end

function Format.weight(size: number): string
	return string.format("%.2f kg", size)
end

return Format
