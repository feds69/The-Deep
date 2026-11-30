local tool=script.Parent
local Players=game:GetService("Players") local RunService=game:GetService("RunService") local UIS=game:GetService("UserInputService")
local RS=game.ReplicatedStorage local C=require(RS:WaitForChild("CoralConfig")) local R=RS:WaitForChild("Remotes")
local player=Players.LocalPlayer local cam=workspace.CurrentCamera
local reef=workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local equipped=false local lastSwing=0 local hovered=nil
local P=RaycastParams.new() P.FilterType=Enum.RaycastFilterType.Include P.FilterDescendantsInstances={reef,workspace.Terrain}
local hl=Instance.new("Highlight") hl.FillTransparency=1 hl.OutlineColor=Color3.fromRGB(255,244,214) hl.OutlineTransparency=0.15 hl.DepthMode=Enum.HighlightDepthMode.Occluded hl.Enabled=false
local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(150,40) bb.StudsOffsetWorldSpace=Vector3.new(0,4,0) bb.AlwaysOnTop=true bb.LightInfluence=0 bb.Enabled=false
local FRED="rbxasset://fonts/families/FredokaOne.json"
local nm=Instance.new("TextLabel",bb) nm.BackgroundTransparency=1 nm.Size=UDim2.new(1,0,0,20) nm.FontFace=Font.new(FRED) nm.TextSize=16 nm.TextColor3=Color3.new(1,1,1)
local ns=Instance.new("UIStroke",nm) ns.Color=Color3.fromRGB(23,50,77) ns.Thickness=2
-- rarity line + which pick a coral needs
local Cat=require(RS:WaitForChild("CoralCatalog"))
local SC=require(RS:WaitForChild("ShopConfig"))
bb.Size=UDim2.fromOffset(260,56) bb.StudsOffsetWorldSpace=Vector3.new(0,4.5,0)
local rar=Instance.new("TextLabel",bb) rar.BackgroundTransparency=1 rar.Position=UDim2.new(0,0,0,38) rar.Size=UDim2.new(1,0,0,16) rar.FontFace=Font.new(FRED) rar.TextSize=13 rar.Text=""
local rs=Instance.new("UIStroke",rar) rs.Color=Color3.fromRGB(23,50,77) rs.Thickness=2
local function pickFor(power)
	local best
	for _,p in ipairs(SC.Picks or {}) do if (p.power or 0)>=power and (not best or p.power<best.power) and not p.robux then best=p end end
	return best and best.name or ("power "..power)
end
local barBg=Instance.new("Frame",bb) barBg.Position=UDim2.new(0.15,0,0,24) barBg.Size=UDim2.new(0.7,0,0,10) barBg.BackgroundColor3=Color3.fromRGB(23,50,77) barBg.BorderSizePixel=0
Instance.new("UICorner",barBg).CornerRadius=UDim.new(1,0)
local bar=Instance.new("Frame",barBg) bar.Size=UDim2.fromScale(1,1) bar.BorderSizePixel=0 bar.BackgroundColor3=Color3.fromRGB(255,214,120)
Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
local bs=Instance.new("UIStroke",barBg) bs.Color=Color3.fromRGB(23,50,77) bs.Thickness=2

local function modelOf(inst) while inst and inst.Parent~=reef do inst=inst.Parent end return inst end
local function aimTarget()
	local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart") if not hrp then return end
	local pos=UIS:GetMouseLocation()
	if UIS.TouchEnabled and not UIS.MouseEnabled then pos=cam.ViewportSize/2 end
	local ray=cam:ViewportPointToRay(pos.X,pos.Y)
	local r=workspace:Raycast(ray.Origin,ray.Direction*120,P)
	local m=r and r.Instance:IsDescendantOf(reef) and modelOf(r.Instance)
	if m and m:GetAttribute("Mineable") and not m:GetAttribute("Broken") and (m:GetPivot().Position-hrp.Position).Magnitude<=C.PickRange then return m end
	-- fallback: nearest coral in front of the player
	local best,bd=nil,C.PickRange*0.8
	for _,c in ipairs(reef:GetChildren()) do
		if c:GetAttribute("Mineable") and not c:GetAttribute("Broken") then
			local d=(c:GetPivot().Position-hrp.Position)
			if d.Magnitude<bd and d.Unit:Dot(cam.CFrame.LookVector)>0.35 then best,bd=c,d.Magnitude end
		end
	end
	return best
end
RunService.Heartbeat:Connect(function()
	if not equipped or player:GetAttribute("InArena") then hl.Enabled=false bb.Enabled=false return end
	local m=aimTarget()
	hovered=m
	if m then
		hl.Adornee=m hl.Parent=m hl.Enabled=true
		bb.Adornee=m.PrimaryPart bb.Parent=player.PlayerGui bb.Enabled=true
		local sp=Cat.ById[m:GetAttribute("Species") or ""]
		if sp then
			local r=Cat.Rarities[sp.rarity]
			local locked=(player:GetAttribute("PickPower") or 1)<sp.minPower
			nm.Text=locked and ("✕  "..sp.name.."  ·  needs "..pickFor(sp.minPower)) or sp.name
			nm.TextColor3=locked and Color3.fromRGB(255,140,130) or r.color
			rar.Text=sp.book and string.upper(sp.rarity) or "" rar.TextColor3=r.color
			bar.BackgroundColor3=locked and Color3.fromRGB(120,130,150) or r.color
			hl.OutlineColor=locked and Color3.fromRGB(255,120,110) or r.glow
		else
			local t=C.Tiers[m:GetAttribute("Tier") or 1]
			nm.Text=t.zone.." Coral" bar.BackgroundColor3=t.color rar.Text=""
		end
		bar.Size=UDim2.fromScale(math.clamp((m:GetAttribute("HP") or 1)/(m:GetAttribute("MaxHP") or 1),0,1),1)
	else hl.Enabled=false bb.Enabled=false end
end)
tool.Equipped:Connect(function() equipped=true end)
tool.Unequipped:Connect(function() equipped=false end)
tool.Activated:Connect(function()
	if player:GetAttribute("InArena") then return end -- arena combat is handled by EventUI
	local now=os.clock() if now-lastSwing<C.SwingCooldown then return end lastSwing=now
	local char=player.Character if char then char:SetAttribute("SwingT",now) end
	local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/swoosh.wav" s.Volume=0.35 s.PlaybackSpeed=1.3 s.Parent=tool.Handle s:Play() game.Debris:AddItem(s,1)
	local m=hovered or aimTarget()
	if m then task.delay(0.12,function() R.Mine:FireServer(m) end) end
end)

local S=require(RS:WaitForChild("ShopConfig"))
local function tint() local it=S.ById[player:GetAttribute("Pick") or "coral"] local tip=tool:FindFirstChild("Tip") if it and tip then tip.Color=it.color end end
tint() player:GetAttributeChangedSignal("Pick"):Connect(tint)
