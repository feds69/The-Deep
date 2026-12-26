-- Robux passes and products. A purchase is only confirmed to Roblox once it is really in the player's save,
-- so a crash can't eat it, and every purchase id is remembered, so it can't be granted twice.
local Players = game:GetService("Players")
local MPS = game:GetService("MarketplaceService")
local S = require(game.ReplicatedStorage:WaitForChild("ShopConfig"))
local SaveApi = game.ServerStorage:WaitForChild("SaveApi")

local function applyPass(plr, key)
	plr:SetAttribute("Pass_" .. key, true)
	if key == "VIP" then plr:SetAttribute("SwimSpeedMult", 1.25) end
	if key == "SharkRepel" then plr:SetAttribute("SharkRepel", true) end
	if key == "MegaTank" then plr:SetAttribute("BonusAir", 60) end
	if key == "DoublePearls" then plr:SetAttribute("PearlMult", 2) end
end
local function checkPasses(plr)
	for _, p in S.Passes do
		if p.id and p.id > 0 then
			local ok, owns = pcall(function() return MPS:UserOwnsGamePassAsync(plr.UserId, p.id) end)
			if ok and owns then applyPass(plr, p.key) end
		end
	end
end
Players.PlayerAdded:Connect(checkPasses)
for _, p in Players:GetPlayers() do task.spawn(checkPasses, p) end
MPS.PromptGamePassPurchaseFinished:Connect(function(plr, passId, bought)
	if not bought then return end
	for _, p in S.Passes do if p.id == passId then applyPass(plr, p.key) end end
end)

local LATER, DONE = Enum.ProductPurchaseDecision.NotProcessedYet, Enum.ProductPurchaseDecision.PurchaseGranted
MPS.ProcessReceipt = function(info)
	local plr = Players:GetPlayerByUserId(info.PlayerId)
	if not plr then return LATER end
	local t0 = os.clock()
	while plr.Parent and not plr:GetAttribute("Loaded") and os.clock() - t0 < 60 do task.wait(0.25) end
	if not plr.Parent or not plr:GetAttribute("Loaded") then return LATER end
	if not SaveApi:Invoke(plr, "has", info.PurchaseId) then
		local product
		for _, pr in S.Products do if pr.id == info.ProductId then product = pr end end
		if not product then return LATER end
		local g = product.grant
		if g.pearls then plr.leaderstats.Pearls.Value += g.pearls end
		if g.gear then
			local owned = plr:FindFirstChild("Owned")
			if owned and not owned:FindFirstChild(g.gear) then
				local b = Instance.new("BoolValue")
				b.Name, b.Value, b.Parent = g.gear, true, owned
			end
			plr:SetAttribute(S.ById[g.gear].category == "Picks" and "Pick" or "Goggles", g.gear)
		end
		SaveApi:Invoke(plr, "add", info.PurchaseId)
	end
	return SaveApi:Invoke(plr, "save") and DONE or LATER
end
