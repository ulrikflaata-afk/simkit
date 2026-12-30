-- Put this in ServerScriptService, with SimKit in ReplicatedStorage.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SimKit = require(ReplicatedStorage.SimKit)

-- Replace these two with your own save system.
local profiles = {} -- [player] = loaded save table
local function savePlayer(player)
	return false -- return true only after UpdateAsync succeeded
end

local relics = SimKit.Loot.new({
	{ name = "Stone Relic", weight = 90 },
	{ name = "Gold Relic", weight = 9 },
	{ name = "Sky Relic", weight = 1, rare = true },
}, { pity = 100 })

local function openChest(player)
	local data = profiles[player]
	if not data then return end
	local item, misses = relics:roll(data.luck or 1, data.misses)
	data.misses = misses
	print(player.Name .. " found " .. item.name)
end

MarketplaceService.ProcessReceipt = SimKit.Receipts.new({
	products = {
		-- Replace 123456 with your developer product id.
		[123456] = function(player, data)
			data.coins = (data.coins or 0) + 1000
		end,
	},
	getPlayer = function(userId) return Players:GetPlayerByUserId(userId) end,
	getData = function(player) return profiles[player] end,
	save = savePlayer,
})
