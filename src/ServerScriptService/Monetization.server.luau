local Players=game:GetService("Players") local MPS=game:GetService("MarketplaceService")
local S=require(game.ReplicatedStorage:WaitForChild("ShopConfig"))
local function applyPass(plr,key)
	plr:SetAttribute("Pass_"..key,true)
	if key=="VIP" then plr:SetAttribute("SwimSpeedMult",1.25) end
	if key=="SharkRepel" then plr:SetAttribute("SharkRepel",true) end
	if key=="MegaTank" then plr:SetAttribute("BonusAir",60) end
	if key=="DoublePearls" then plr:SetAttribute("PearlMult",2) end
end
local function checkPasses(plr)
	for _,p in ipairs(S.Passes) do if p.id and p.id>0 then
		local ok,owns=pcall(function() return MPS:UserOwnsGamePassAsync(plr.UserId,p.id) end)
		if ok and owns then applyPass(plr,p.key) end end end
end
Players.PlayerAdded:Connect(checkPasses) for _,p in ipairs(Players:GetPlayers()) do task.spawn(checkPasses,p) end
MPS.PromptGamePassPurchaseFinished:Connect(function(plr,passId,bought)
	if not bought then return end
	for _,p in ipairs(S.Passes) do if p.id==passId then applyPass(plr,p.key) end end
end)
MPS.ProcessReceipt=function(info)
	local plr=Players:GetPlayerByUserId(info.PlayerId) if not plr then return Enum.ProductPurchaseDecision.NotProcessedYet end
	for _,pr in ipairs(S.Products) do if pr.id==info.ProductId then
		local g=pr.grant
		if g.pearls then plr.leaderstats.Pearls.Value+=g.pearls end
		if g.gear then local it=S.ById[g.gear] local owned=plr:FindFirstChild("Owned")
			if owned and not owned:FindFirstChild(g.gear) then local b=Instance.new("BoolValue",owned) b.Name=g.gear b.Value=true end
			plr:SetAttribute(it.category=="Picks" and "Pick" or "Goggles",g.gear) end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end
