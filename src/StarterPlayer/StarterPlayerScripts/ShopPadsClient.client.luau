-- Shop pads: walk onto a shop's glowing pad, the glow drops to its edge and an E prompt appears.
-- Press E to use the shop. Trade/Breed are opened by the server (ShopPads), Sell/Gear here.
local Players=game:GetService("Players") local CS=game:GetService("CollectionService") local RS=game.ReplicatedStorage local RunService=game:GetService("RunService")
local plr=Players.LocalPlayer
local R=RS:WaitForChild("Remotes")
local toast=RS:WaitForChild("LocalToast")
local inside=nil
local function use(kind)
	if kind=="sell" then
		local os_=RS:WaitForChild("OpenSellShop",3) if os_ then os_:Fire() end
	elseif kind=="gear" then
		local og=RS:WaitForChild("OpenGearShop",3) if og then og:Fire() end
	else
		R:WaitForChild("ShopPad"):FireServer(kind)
	end
end
local hooked={}
local function hook(pad)
	local pp=pad:WaitForChild("ShopPrompt",5) if not pp or hooked[pp] then return end hooked[pp]=true
	pp.Enabled=false
	pp.Triggered:Connect(function() if inside==pad then use(pad:GetAttribute("Kind")) end end)
end
for _,p in ipairs(CS:GetTagged("ShopPad")) do task.spawn(hook,p) end
CS:GetInstanceAddedSignal("ShopPad"):Connect(function(p) task.spawn(hook,p) end)
task.spawn(function()
	while true do
		local c=plr.Character local hrp=c and c:FindFirstChild("HumanoidRootPart")
		local now=nil
		if hrp then for _,p in ipairs(CS:GetTagged("ShopPad")) do
			local l=p.CFrame:PointToObjectSpace(hrp.Position) local s=p.Size/2
			if math.abs(l.X)<=s.X and math.abs(l.Z)<=s.Z and math.abs(l.Y)<=s.Y+2 then now=p break end
		end end
		if now~=inside then
			if inside then local pp=inside:FindFirstChild("ShopPrompt") if pp then pp.Enabled=false end end
			if now then local pp=now:FindFirstChild("ShopPrompt") if pp then pp.Enabled=true end end
			inside=now
		end
		task.wait(0.1)
	end
end)
-- pads: a soft coloured panel; while you stand on it the colour clears and only the white line stays
RunService.RenderStepped:Connect(function(dt)
	local k=math.min(1,dt*10)
	for _,f in ipairs(CS:GetTagged("GlowFloor")) do
		local pg=f.Parent and f.Parent:FindFirstChild("PadGlow") local fill=pg and pg:FindFirstChild("Gui") and pg.Gui:FindFirstChild("Fill")
		if fill then
			local target=(inside and f.Parent==inside.Parent) and 1 or 0
			fill.BackgroundTransparency+=(target-fill.BackgroundTransparency)*k
		end
	end
end)
