-- Walk into a shop's glow box to use it (no talking to NPCs).
local Players=game:GetService("Players") local CS=game:GetService("CollectionService") local RS=game.ReplicatedStorage local RunService=game:GetService("RunService")
local plr=Players.LocalPlayer
local R=RS:WaitForChild("Remotes")
local toast=RS:WaitForChild("LocalToast")
local inside=nil
local function enter(pad)
	local kind=pad:GetAttribute("Kind")
	if kind=="sell" then
		local ok,total=pcall(function() return R.Sell:InvokeServer() end)
		if ok and total and total>0 then toast:Fire("Sold!","+"..total.." pearls",Color3.fromRGB(255,140,90))
		else toast:Fire("Nothing to sell","Go mine some coral first.",Color3.fromRGB(255,140,90)) end
	elseif kind=="gear" then
		local ow=RS:FindFirstChild("OpenWindow") if ow then ow:Fire("Gear") end
	else
		R:WaitForChild("ShopPad"):FireServer(kind)
	end
end
task.spawn(function()
	while true do
		local c=plr.Character local hrp=c and c:FindFirstChild("HumanoidRootPart")
		local now=nil
		if hrp then for _,p in ipairs(CS:GetTagged("ShopPad")) do
			local l=p.CFrame:PointToObjectSpace(hrp.Position) local s=p.Size/2
			if math.abs(l.X)<=s.X and math.abs(l.Z)<=s.Z and math.abs(l.Y)<=s.Y+2 then now=p break end
		end end
		if now and now~=inside then enter(now) end
		inside=now
		task.wait(0.15)
	end
end)
-- glow boxes: fully lit floor that breathes; while you stand in one, only its edge stays lit
local t0=os.clock()
RunService.RenderStepped:Connect(function()
	local a=(math.sin((os.clock()-t0)*2.4)+1)/2
	for _,f in ipairs(CS:GetTagged("GlowFloor")) do
		local mine=inside and f.Parent==inside.Parent
		local target=mine and 1 or ((f:GetAttribute("BaseT") or 0.25)+0.15*a)
		f.Transparency=f.Transparency+(target-f.Transparency)*0.2
	end
end)
