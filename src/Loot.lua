-- Weighted random drops with luck and a pity guarantee.
local Loot = {}
Loot.__index = Loot

-- items: { { name = "Common", weight = 90 }, { name = "Legendary", weight = 1, rare = true } }
-- options.pity: a rare item is guaranteed on this roll number at the latest
-- options.random: function returning a number in [0, 1), defaults to math.random
function Loot.new(items, options)
	assert(#items > 0, "Loot needs at least one item")
	options = options or {}
	local hasRare = false
	for _, item in ipairs(items) do
		assert(item.weight > 0, "weight must be above 0")
		hasRare = hasRare or item.rare == true
	end
	assert(not options.pity or hasRare, "pity needs at least one item with rare = true")
	return setmetatable({
		items = items,
		pity = options.pity,
		random = options.random or math.random,
	}, Loot)
end

local function weightOf(item, luck, rareOnly)
	if item.rare then
		return item.weight * luck
	end
	return rareOnly and 0 or item.weight
end

-- misses: rolls since the last rare item (save this per player)
-- Returns the item and the new miss count.
function Loot:roll(luck, misses)
	luck = luck or 1
	misses = misses or 0
	assert(luck > 0, "luck must be above 0")
	local rareOnly = self.pity ~= nil and misses + 1 >= self.pity

	local total = 0
	for _, item in ipairs(self.items) do
		total = total + weightOf(item, luck, rareOnly)
	end

	local target = self.random() * total
	local picked
	for _, item in ipairs(self.items) do
		local weight = weightOf(item, luck, rareOnly)
		if weight > 0 then
			picked = item
			target = target - weight
			if target < 0 then
				break
			end
		end
	end
	return picked, picked.rare and 0 or misses + 1
end

-- Real drop chances (0 to 1) by item name, for showing odds in your UI.
-- Pity is not included.
function Loot:chances(luck)
	luck = luck or 1
	local total, result = 0, {}
	for _, item in ipairs(self.items) do
		total = total + weightOf(item, luck, false)
	end
	for _, item in ipairs(self.items) do
		result[item.name] = weightOf(item, luck, false) / total
	end
	return result
end

return Loot
