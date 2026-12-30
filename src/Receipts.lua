-- Safe ProcessReceipt handling: Roblox may send the same receipt more than once,
-- and a purchase must only be confirmed after the player's data is saved.
local Receipts = {}

local HISTORY = 100

-- config.products:  { [productId] = function(player, data) ... end }
--                   Handlers must only change `data`, and must not yield.
-- config.getPlayer: function(userId) -> player or nil
-- config.getData:   function(player) -> the player's loaded save table, or nil
-- config.save:      function(player) -> true only when the save succeeded
-- Returns a function for MarketplaceService.ProcessReceipt.
function Receipts.new(config)
	local Decision = Enum.ProductPurchaseDecision

	return function(info)
		local player = config.getPlayer(info.PlayerId)
		local data = player and config.getData(player)
		local handler = config.products[info.ProductId]
		if not data then
			return Decision.NotProcessedYet -- Roblox retries later
		end
		if not handler then
			warn("[Receipts] no handler for product " .. tostring(info.ProductId))
			return Decision.NotProcessedYet
		end

		data.receipts = data.receipts or {}
		local seen = false
		for _, id in ipairs(data.receipts) do
			seen = seen or id == info.PurchaseId
		end

		if not seen then
			local ok, err = pcall(handler, player, data)
			if not ok then
				warn("[Receipts] handler failed: " .. tostring(err))
				return Decision.NotProcessedYet
			end
			table.insert(data.receipts, info.PurchaseId)
			while #data.receipts > HISTORY do
				table.remove(data.receipts, 1)
			end
		end

		-- Also save when already seen: the earlier save may have failed.
		local ok, saved = pcall(config.save, player)
		if ok and saved == true then
			return Decision.PurchaseGranted
		end
		return Decision.NotProcessedYet
	end
end

return Receipts
