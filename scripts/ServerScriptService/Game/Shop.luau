--[[ Everything that is bought with Robux goes through here, and only through here: Roblox allows one ProcessReceipt per game.
       Shop.on(productId, fn)        fn(record) puts what was bought into the player's record (Save). It runs exactly once per
                                     purchase, and Roblox is told "granted" only after it is written down
       Shop.owns(player, passId)     do they own this pass, or are they trying it out
       Shop.lucky(player)            may Roblox sell them things that change odds? false until Roblox has said yes
     The rule behind Shop.lucky: https://create.roblox.com/docs/production/monetization/paid-random-items ]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local Save = require(script.Parent.Save)

local Shop = {}
local products = {}
local allowed = {} -- player -> true or false, nil = not known yet
local passes = {} -- player -> passId -> { yes, at }

function Shop.on(productId, fn)
	if productId > 0 then
		products[productId] = fn
	end
end

function Shop.lucky(player)
	return allowed[player] == true
end

-- Asked again every few seconds: a pass can be tried out for one visit, and be bought in the middle of it.
function Shop.owns(player, passId)
	if passId <= 0 then
		return false
	end
	local mine = passes[player]
	if not mine then
		return false
	end
	local known = mine[passId]
	if not known then
		known = { yes = false, at = -1e9 }
		mine[passId] = known
	end
	if os.clock() - known.at > 5 then
		known.at = os.clock()
		task.spawn(function()
			local ok, yes = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
			if ok then
				known.yes = yes == true
			end
		end)
	end
	return known.yes
end

local function join(player)
	passes[player] = {}
	local tries = 0
	while player.Parent do
		local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		if ok and type(info) == "table" then
			if player.Parent then
				allowed[player] = info.ArePaidRandomItemsRestricted == false
			end
			return
		end
		tries += 1
		task.wait(math.min(5 * tries, 60))
	end
end

local function receipt(info)
	local fn = products[info.ProductId]
	if fn and Save.receipt(info.PlayerId, tostring(info.PurchaseId), fn) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	if not fn then
		warn("Bought, but nobody knows what it is: product " .. tostring(info.ProductId))
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox keeps it and asks again
end

function Shop.start()
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		allowed[player], passes[player] = nil, nil
	end)
	MarketplaceService.ProcessReceipt = receipt
end

return Shop
