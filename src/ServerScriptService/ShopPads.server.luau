-- Shop pads (Dec 4): standing in a shop's glowing box opens that shop. Trade/Breed open via DistrictEvt.
local RS=game.ReplicatedStorage local CS=game:GetService("CollectionService")
local R=RS:WaitForChild("Remotes")
local ev=R:FindFirstChild("ShopPad") or Instance.new("RemoteEvent") ev.Name="ShopPad" ev.Parent=R
local DE=R:WaitForChild("DistrictEvt",20)
local last={}
ev.OnServerEvent:Connect(function(plr,kind)
	if kind~="trade" and kind~="breed" then return end
	local c=plr.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp then return end
	local ok=false
	for _,p in ipairs(CS:GetTagged("ShopPad")) do if p:GetAttribute("Kind")==kind and (p.Position-hrp.Position).Magnitude<16 then ok=true end end
	if not ok then return end
	if last[plr] and os.clock()-last[plr]<1 then return end last[plr]=os.clock()
	if DE then DE:FireClient(plr,"open",kind) end
end)
game.Players.PlayerRemoving:Connect(function(p) last[p]=nil end)
