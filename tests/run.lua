-- Run from the repo root: lua tests/run.lua
package.path = "./src/?.lua;" .. package.path
Enum = { ProductPurchaseDecision = { PurchaseGranted = "granted", NotProcessedYet = "retry" } }
warn = function() end
local Loot, Format, Receipts = require("Loot"), require("Format"), require("Receipts")

local count = 0
local function eq(got, want, what)
	count = count + 1
	if got ~= want then
		error(what .. ": got " .. tostring(got) .. ", want " .. tostring(want), 2)
	end
end

for input, want in pairs({
	[0] = "0", [999] = "999", [1000] = "1K", [1150] = "1.15K", [1234] = "1.23K",
	[15000] = "15K", [100000] = "100K", [999999] = "999K", [1500000] = "1.5M", [-2500] = "-2.5K",
}) do eq(Format.short(input), want, "short " .. input) end
eq(Format.clock(65), "1:05", "clock")
eq(Format.clock(3725), "1:02:05", "clock hours")

local items = { { name = "C", weight = 90 }, { name = "R", weight = 10, rare = true } }
local function at(x) return Loot.new(items, { pity = 5, random = function() return x end }) end
eq(at(0):roll().name, "C", "low roll")
eq(at(0.95):roll().name, "R", "high roll")
eq(at(0.6):roll(1).name, "C", "no luck")
eq(at(0.6):roll(10).name, "R", "luck")
local misses, item = 0, nil
for i = 1, 5 do
	item, misses = at(0):roll(1, misses)
	eq(item.name, i == 5 and "R" or "C", "pity roll " .. i)
end
eq(misses, 0, "pity resets")
eq(at(0):chances().R, 0.1, "chances")
math.randomseed(7)
local hits, loot = 0, Loot.new(items)
for _ = 1, 100000 do if loot:roll().rare then hits = hits + 1 end end
eq(hits > 9500 and hits < 10500, true, "distribution, got " .. hits)

local data, saveOk = { coins = 0 }, true
local process = Receipts.new({
	products = {
		[1] = function(_, d) d.coins = d.coins + 100 end,
		[2] = function() error("broken") end,
	},
	getPlayer = function(id) return id == 7 and "ulrik" or nil end,
	getData = function() return data end,
	save = function() return saveOk end,
})
local function buy(product, id, player)
	return process({ PlayerId = player or 7, ProductId = product, PurchaseId = id })
end
eq(buy(1, "a"), "granted", "purchase")
eq(buy(1, "a"), "granted", "duplicate")
eq(data.coins, 100, "duplicate pays once")
saveOk = false
eq(buy(1, "b"), "retry", "failed save")
saveOk = true
eq(buy(1, "b"), "granted", "retry after failed save")
eq(data.coins, 200, "retry pays once")
eq(buy(2, "c"), "retry", "broken handler")
eq(buy(9, "d"), "retry", "unknown product")
eq(buy(1, "e", 8), "retry", "player left")
eq(data.coins, 200, "no stray coins")
print(count .. " checks passed")
