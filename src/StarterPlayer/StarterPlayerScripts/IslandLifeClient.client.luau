-- IslandLifeClient: waving flags and pennants, fish jumping off the shore, bobbing boats, chimney smoke,
-- and a small district compass that tells you what's nearby while you walk around the island.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TS=game:GetService("TweenService")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera
local isl=workspace:WaitForChild("Island")
local life=isl:WaitForChild("Life",20)

-- ===== flags & pennants: gentle sway around their original pose
local wavers={}
local function addWaver(p) if p:IsA("BasePart") and p:GetAttribute("Wave") then table.insert(wavers,{p=p,cf=p.CFrame,ph=math.random()*6}) end end
if life then for _,d in ipairs(life:GetDescendants()) do addWaver(d) end end

-- ===== boats that bob on the water
local bobbers={}
local dist=isl:FindFirstChild("Districts")
local ferry=dist and dist:FindFirstChild("BoatDock") and dist.BoatDock:FindFirstChild("Ferry")
if ferry then table.insert(bobbers,{m=ferry,cf=ferry:GetPivot(),ph=0}) end

-- ===== chimney smoke on a few Harbour Town roofs (soft grey puffs, no fire)
if dist and dist:FindFirstChild("HarbourTown") then
	local n=0
	for _,h in ipairs(dist.HarbourTown:GetChildren()) do
		local ridge=h:IsA("Model") and h:FindFirstChild("Ridge")
		if ridge and n<4 then n+=1
			local a=Instance.new("Attachment",ridge) a.Position=Vector3.new(ridge.Size.X*0.3,1,0)
			local pe=Instance.new("ParticleEmitter",a) pe.Texture="rbxasset://textures/particles/smoke_main.dds"
			pe.Rate=2 pe.Lifetime=NumberRange.new(4,6) pe.Speed=NumberRange.new(2,3) pe.SpreadAngle=Vector2.new(10,10)
			pe.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,5)})
			pe.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.6),NumberSequenceKeypoint.new(1,1)})
			pe.Color=ColorSequence.new(Color3.fromRGB(210,206,200)) pe.Acceleration=Vector3.new(1.5,0.5,0)
		end
	end
end

-- ===== fish that leap out of the water near the shore
local FISHCOL={Color3.fromRGB(255,170,60),Color3.fromRGB(90,190,220),Color3.fromRGB(240,240,240),Color3.fromRGB(255,110,120)}
local function jump()
	local hrp=player.Character and player.Character:FindFirstChild("HumanoidRootPart") if not hrp or hrp.Position.Y<-3 then return end
	-- pick a water point 30-70 studs from the player
	local a=math.random()*math.pi*2 local d=30+math.random()*40
	local p=hrp.Position+Vector3.new(math.cos(a)*d,0,math.sin(a)*d)
	local r=workspace:Raycast(Vector3.new(p.X,60,p.Z),Vector3.new(0,-80,0))
	if not r or r.Material~=Enum.Material.Water then return end
	local start=Vector3.new(p.X,0,p.Z) local dir=Vector3.new(math.cos(a+1.6),0,math.sin(a+1.6))
	local fish=Instance.new("Part") fish.Anchored=true fish.CanCollide=false fish.CanQuery=false fish.Size=Vector3.new(0.6,0.9,2)
	fish.Color=FISHCOL[math.random(1,#FISHCOL)] fish.Material=Enum.Material.SmoothPlastic fish.Shape=Enum.PartType.Ball fish.Parent=workspace
	local t0=os.clock() local dur=0.9
	local c c=RunService.RenderStepped:Connect(function()
		local t=(os.clock()-t0)/dur
		if t>=1 then c:Disconnect() fish:Destroy() return end
		local pos=start+dir*(t*7)+Vector3.new(0,math.sin(math.pi*t)*4,0)
		local vel=dir*7+Vector3.new(0,math.cos(math.pi*t)*4*math.pi,0)
		fish.CFrame=CFrame.lookAt(pos,pos+vel)
	end)
	local sp=Instance.new("Part") sp.Anchored=true sp.CanCollide=false sp.Transparency=1 sp.Position=start sp.Parent=workspace
	local pe=Instance.new("ParticleEmitter",sp) pe.Texture="rbxasset://textures/particles/sparkles_main.dds" pe.Rate=0 pe.Speed=NumberRange.new(4,7) pe.SpreadAngle=Vector2.new(40,40)
	pe.Lifetime=NumberRange.new(0.4,0.7) pe.Size=NumberSequence.new(0.3,0) pe.Acceleration=Vector3.new(0,-30,0) pe:Emit(10)
	task.delay(0.9,function() sp.Position=start+dir*7 pe:Emit(10) end) game.Debris:AddItem(sp,2)
end

-- ===== district compass (small parchment tag under the depth readout, only on land)
local A=require(game.ReplicatedStorage:WaitForChild("UIAssets"))
local gui=Instance.new("ScreenGui") gui.Name="DistrictCompass" gui.ResetOnSpawn=false gui.DisplayOrder=4 gui.IgnoreGuiInset=true gui.Parent=player:WaitForChild("PlayerGui")
local tag=Instance.new("ImageLabel",gui) tag.BackgroundTransparency=1 tag.Image=A.BookPaper tag.ImageRectOffset=A.PaperRect.page[1] tag.ImageRectSize=A.PaperRect.page[2]
tag.AnchorPoint=Vector2.new(0.5,0) tag.Position=UDim2.new(0.5,0,0,96) tag.Size=UDim2.fromOffset(300,46) tag.ImageTransparency=0.05
local dot=Instance.new("Frame",tag) dot.AnchorPoint=Vector2.new(0,0.5) dot.Position=UDim2.new(0,22,0.5,0) dot.Size=UDim2.fromOffset(12,12) dot.BorderSizePixel=0
Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
local nameL=Instance.new("TextLabel",tag) nameL.BackgroundTransparency=1 nameL.Position=UDim2.fromOffset(42,4) nameL.Size=UDim2.new(1,-60,0,22) nameL.TextXAlignment=Enum.TextXAlignment.Left
nameL.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json") nameL.TextSize=19 nameL.TextColor3=Color3.fromRGB(52,32,16)
local subL=nameL:Clone() subL.Parent=tag subL.Position=UDim2.fromOffset(42,24) subL.Size=UDim2.new(1,-60,0,16) subL.TextSize=12 subL.FontFace=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold) subL.TextColor3=Color3.fromRGB(110,84,56)
local sc=Instance.new("UIScale",tag)
local function rescale() local v=cam.ViewportSize sc.Scale=math.clamp(math.min(v.X/1280,v.Y/720),0.7,1.15) end rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
local districts={}
if life then for _,m in ipairs(life:GetChildren()) do if m:GetAttribute("District") then table.insert(districts,{n=m:GetAttribute("District"),s=m:GetAttribute("Sub"),p=Vector3.new(m:GetAttribute("X"),0,m:GetAttribute("Z")),c=m:GetAttribute("Color")}) end end end

local t,nextFish=0,3
RunService.RenderStepped:Connect(function(dt)
	t+=dt
	for _,w in ipairs(wavers) do if w.p.Parent then w.p.CFrame=w.cf*CFrame.Angles(0,math.sin(t*2.2+w.ph)*0.12,math.sin(t*3.1+w.ph)*0.04) end end
	for _,b in ipairs(bobbers) do if b.m.Parent then b.m:PivotTo(b.cf*CFrame.new(0,math.sin(t*1.1+b.ph)*0.35,0)*CFrame.Angles(math.sin(t*0.9)*0.03,0,math.sin(t*0.7+1)*0.05)) end end
	nextFish-=dt if nextFish<=0 then nextFish=2+math.random()*4 jump() end
	-- compass
	local hrp=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local show=false
	if hrp and hrp.Position.Y>-2 and #districts>0 and not player.PlayerGui:FindFirstChild("IntroGui") then
		local best,bd
		for _,d in ipairs(districts) do local dd=(Vector3.new(hrp.Position.X,0,hrp.Position.Z)-d.p).Magnitude if not bd or dd<bd then best,bd=d,dd end end
		if best then show=true
			nameL.Text=bd<35 and best.n or (best.n.."  ·  "..math.floor(bd).." m")
			subL.Text=best.s dot.BackgroundColor3=best.c
		end
	end
	tag.Visible=false
end)
