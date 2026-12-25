-- CoralFX: what a pick hit looks, sounds and feels like. Sparks, shakes, damage numbers, and the piece of coral that flies into your bag.
local RS=game.ReplicatedStorage local R=RS:WaitForChild("Remotes") local SFX=RS:WaitForChild("SFX")
local C=require(RS:WaitForChild("CoralConfig"))
local TweenService=game:GetService("TweenService") local RunService=game:GetService("RunService")
local player=game.Players.LocalPlayer
local reef=workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local function play(name,pos,speed)
	local s=SFX:FindFirstChild(name) if not s then return end
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	local c=s:Clone() c.PlaybackSpeed=speed or 1 c.RollOffMaxDistance=80 c.Parent=p c:Play() game.Debris:AddItem(p,4)
end
local function colorOf(m)
	local best,bs=Color3.new(1,1,1),0 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name~="Root" and p.Size.Magnitude>bs then best,bs=p.Color,p.Size.Magnitude end end return best
end
local function burst(pos,col,n,speed)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	local e=Instance.new("ParticleEmitter",p) e.Texture="rbxassetid://109857987178165" e.Rate=0
	e.Speed=NumberRange.new(speed*0.5,speed) e.SpreadAngle=Vector2.new(180,180) e.Drag=4 e.Lifetime=NumberRange.new(0.5,1)
	e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(1,0)}) e.Color=ColorSequence.new(col) e.LightEmission=0.4
	e:Emit(n)
	local b=Instance.new("ParticleEmitter",p) b.Texture="rbxasset://textures/particles/smoke_main.dds" b.Rate=0 b.Speed=NumberRange.new(2,5) b.SpreadAngle=Vector2.new(180,180) b.Lifetime=NumberRange.new(0.6,1.2) b.Acceleration=Vector3.new(0,6,0)
	b.Size=NumberSequence.new(0.6,1.6) b.Transparency=NumberSequence.new(0.5,1) b.Color=ColorSequence.new(Color3.fromRGB(230,245,255)) b:Emit(math.floor(n/3))
	game.Debris:AddItem(p,2)
end
local function shake(m)
	local parts={} for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then parts[p]=p.CFrame end end
	local t0=os.clock()
	local c c=RunService.Heartbeat:Connect(function()
		local t=os.clock()-t0
		if t>0.22 then for p,cf in pairs(parts) do p.CFrame=cf end c:Disconnect() return end
		local k=(1-t/0.22)*0.12
		local off=CFrame.new(math.sin(t*90)*k,0,math.cos(t*70)*k)
		for p,cf in pairs(parts) do p.CFrame=off*cf end
	end)
end
-- Abyss Trident: heavy strike (shockwave ring, gold sparks, deep thud, small camera kick)
local TweenService=game:GetService("TweenService")
local function tridentImpact(pos,big,mine)
	local ring=Instance.new("Part") ring.Anchored=true ring.CanCollide=false ring.CanQuery=false ring.CanTouch=false ring.CastShadow=false
	ring.Shape=Enum.PartType.Cylinder ring.Material=Enum.Material.Neon ring.Color=Color3.fromRGB(255,226,150) ring.Transparency=0.15
	ring.Size=Vector3.new(0.12,1,1) ring.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.rad(90)) ring.Parent=workspace
	local inner=ring:Clone() inner.Color=Color3.fromRGB(150,225,255) inner.Size=Vector3.new(0.14,0.6,0.6) inner.Parent=workspace
	local R0=big and 14 or 8
	TweenService:Create(ring,TweenInfo.new(0.38,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=Vector3.new(0.05,R0,R0),Transparency=1}):Play()
	TweenService:Create(inner,TweenInfo.new(0.5,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=Vector3.new(0.05,R0*0.6,R0*0.6),Transparency=1}):Play()
	game.Debris:AddItem(ring,0.6) game.Debris:AddItem(inner,0.7)
	burst(pos,Color3.fromRGB(255,214,120),big and 26 or 14,big and 26 or 18)
	play("Break",pos,big and 0.55 or 0.7)
	if mine and player:GetAttribute("SetShake")~=false then
		local cam=workspace.CurrentCamera local t0=os.clock()
		local c c=RunService.RenderStepped:Connect(function()
			local t=os.clock()-t0 if t>0.18 then c:Disconnect() return end
			local k=(1-t/0.18)*(big and 0.35 or 0.2)
			cam.CFrame=cam.CFrame*CFrame.new(math.sin(t*120)*k*0.3,math.cos(t*95)*k*0.3,0)
		end)
	end
end
-- ===== per-rarity mining FX (same colours as the Coral Book glows) =====
local Cat=require(RS:WaitForChild("CoralCatalog"))
local function rarityOf(m) local sp=Cat.ById[m:GetAttribute("Species") or ""] return sp and Cat.Rarities[sp.rarity], sp end
local function glints(pos,col,n,speed,size)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	local e=Instance.new("ParticleEmitter",p) e.Texture="rbxassetid://109857987178165" e.Rate=0 e.LightEmission=1
	e.Speed=NumberRange.new(speed*0.4,speed) e.SpreadAngle=Vector2.new(180,180) e.Drag=3 e.Lifetime=NumberRange.new(0.6,1.3)
	e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size),NumberSequenceKeypoint.new(1,0)}) e.Color=ColorSequence.new(col)
	e:Emit(n) game.Debris:AddItem(p,2)
end
local function ring(pos,col,radius,t,thick)
	local r=Instance.new("Part") r.Anchored=true r.CanCollide=false r.CanQuery=false r.CanTouch=false r.CastShadow=false
	r.Shape=Enum.PartType.Cylinder r.Material=Enum.Material.Neon r.Color=col r.Transparency=0.2
	r.Size=Vector3.new(thick or 0.12,0.8,0.8) r.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.rad(90)) r.Parent=workspace
	TweenService:Create(r,TweenInfo.new(t,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=Vector3.new(0.04,radius*2,radius*2),Transparency=1}):Play()
	game.Debris:AddItem(r,t+0.1)
end
local function flash(pos,col,range,bright,t)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	local l=Instance.new("PointLight",p) l.Color=col l.Range=range l.Brightness=bright l.Shadows=false
	TweenService:Create(l,TweenInfo.new(t),{Brightness=0}):Play() game.Debris:AddItem(p,t+0.1)
end
local function beam(pos,col,h,t)
	local b=Instance.new("Part") b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
	b.Shape=Enum.PartType.Cylinder b.Material=Enum.Material.Neon b.Color=col b.Transparency=0.35
	b.Size=Vector3.new(h,1.6,1.6) b.CFrame=CFrame.new(pos+Vector3.new(0,h/2,0))*CFrame.Angles(0,0,math.rad(90)) b.Parent=workspace
	TweenService:Create(b,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(h*1.3,0.1,0.1),Transparency=1}):Play()
	game.Debris:AddItem(b,t+0.1)
end
local function camKick(k)
	if player:GetAttribute("SetShake")==false then return end
	local cam=workspace.CurrentCamera local t0=os.clock()
	local c c=RunService.RenderStepped:Connect(function()
		local t=os.clock()-t0 if t>0.25 then c:Disconnect() return end
		local a=(1-t/0.25)*k cam.CFrame=cam.CFrame*CFrame.new(math.sin(t*110)*a,math.cos(t*90)*a,0)
	end)
end
-- words that jump out of a coral and fade: how hard you hit, or what you got
local K=require(RS:WaitForChild("ReefKit")) local popRnd=Random.new()
local function pop(pos,text,color,size)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	local from=Vector3.new(popRnd:NextNumber(-1.1,1.1),popRnd:NextNumber(0.4,1.2),0)
	local bb=K.new("BillboardGui",p,{AlwaysOnTop=true,LightInfluence=0,Size=UDim2.fromOffset(320,60),StudsOffset=from})
	local t=K.text(bb,text,size,color,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID},K.H) local sc=K.new("UIScale",t,{Scale=1.55})
	K.D.tw(sc,0.16,{Scale=1}) K.D.tw(bb,0.75,{StudsOffset=from+Vector3.new(0,2.6,0)})
	task.delay(0.4,function() K.D.tw(t,0.35,{TextTransparency=1}) K.D.tw(t:FindFirstChildOfClass("UIStroke"),0.35,{Transparency=1}) end)
	game.Debris:AddItem(p,0.9)
end
local lockedT=0
local rareT=0
R.MineFX.OnClientEvent:Connect(function(m,kind,who)
	if not m or not m.Parent then return end
	local pos=m:GetPivot().Position+Vector3.new(0,1,0)
	local r,sp=rarityOf(m)
	local ord=r and r.order or 1
	local mine=who==player
	if kind=="rare" then
		-- a rare coral just grew near this player: soft chime + hint, no exact location
		if r and os.clock()-(rareT or 0)>6 then rareT=os.clock()
			local s=SFX:FindFirstChild("Pickup") if s then local c=s:Clone() c.PlaybackSpeed=ord>=5 and 0.6 or 0.8 c.Volume=0.5 c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,3) end
			local t=RS:FindFirstChild("LocalToast")
			if t then t:Fire(ord>=5 and "Something legendary" or "Something rare",(sp.rarity=="Epic" and "An " or "A ")..string.lower(sp.rarity).." coral is glowing nearby...",r.color) end
		end
		glints(pos,r and r.glow or Color3.new(1,1,1),14,4,0.4)
		return
	end
	if kind=="bagfull" then
		shake(m) play("Hit",pos,0.5)
		if os.clock()-lockedT>3 then lockedT=os.clock()
			local t=RS:FindFirstChild("LocalToast") if t then t:Fire("Bag full","Sell it on the island, or add some to your Book.",Color3.fromRGB(255,118,88)) end
			local be=RS:FindFirstChild("BagFullPulse") if be then be:Fire() end
		end
		return
	end
	if kind=="locked" then
		-- pick bounces off: grey sparks, dull clank, tell the player what they need
		shake(m) glints(pos,Color3.fromRGB(170,180,195),8,8,0.3) play("Hit",pos,0.55)
		if os.clock()-lockedT>2.5 and sp then lockedT=os.clock()
			local SC=require(RS:WaitForChild("ShopConfig")) local need
			for _,p in ipairs(SC.Picks) do if p.power>=sp.minPower and not p.robux and (not need or p.power<need.power) then need=p end end
			local t=RS:FindFirstChild("LocalToast") if t then t:Fire("Too tough",sp.name.." needs "..(need and "the "..need.name or "a stronger pick")..".",Color3.fromRGB(255,118,88)) end
		end
		return
	end
	if who and who:GetAttribute("Pick")=="trident" and (kind=="hit" or kind=="break") then tridentImpact(pos,kind=="break",mine) end
	if kind=="hit" then
		-- every hit sounds a little higher as the coral gets closer to breaking
		local left=math.clamp((m:GetAttribute("HP") or 1)/(m:GetAttribute("MaxHP") or 1),0,1)
		shake(m) burst(pos,colorOf(m),10,10) play("Hit",pos,1.15+(1-left)*0.6+math.random()*0.08)
		if mine then pop(pos,tostring(player:GetAttribute("PickPower") or 1),K.WHITE,20+ord*2) camKick(0.035) end
		if ord>=2 then glints(pos,r.glow,2+ord*2,8,0.25+ord*0.05) end
		if ord>=4 then flash(pos,r.glow,10,1.5,0.25) end
	elseif kind=="break" then
		if mine and sp then pop(pos,"+1 "..sp.name,r.color:Lerp(K.WHITE,0.25),22+ord*2) if ord<4 then camKick(0.08) end end
		burst(pos,colorOf(m),30,16) play(m:GetAttribute("Kind")=="Crystal" and "CrystalBreak" or "Break",pos,1.1)
		if ord>=2 then glints(pos,r.glow,8+ord*6,10+ord*2,0.3+ord*0.07) end
		if ord>=3 then ring(pos,r.glow,4+ord*2,0.45) flash(pos,r.glow,14,2,0.5) end
		if ord>=4 then ring(pos,r.color,6+ord*2,0.7,0.2) play("CrystalBreak",pos,0.8) if mine then camKick(0.12) end end
		if ord>=5 then
			beam(pos,r.glow,40,1.2) ring(pos,Color3.fromRGB(255,127,107),18,1,0.25) flash(pos,r.glow,30,4,1.4)
			play("Pickup",pos,0.7) if mine then camKick(0.3) end
		end
	elseif kind=="regrow" then burst(pos,r and r.glow or Color3.fromRGB(220,255,250),12,4)
		if ord>=4 then glints(pos,r.glow,10,3,0.35) end
	end
end)
-- the coral piece flies into your bag
R.ShardGain.OnClientEvent:Connect(function(name,n,from)
	local sp=Cat.ById[name] local rr=sp and Cat.Rarities[sp.rarity]
	local col=(sp and not sp.book and Color3.fromRGB(210,200,180)) or (rr and rr.color) or Color3.new(1,1,1)
	for i=1,math.min(n,6) do
		task.delay(i*0.07,function()
			local s=Instance.new("Part") s.Anchored=true s.CanCollide=false s.CanQuery=false s.Material=Enum.Material.Neon s.Color=col s.Size=Vector3.new(0.5,0.9,0.5)
			s.CFrame=CFrame.new(from)*CFrame.Angles(math.random(),math.random(),math.random()) s.Parent=workspace
			local mid=from+Vector3.new(math.random(-3,3),3+math.random()*2,math.random(-3,3))
			local t0=os.clock() local dur=0.55
			local c c=RunService.Heartbeat:Connect(function()
				local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart")
				local t=math.min(1,(os.clock()-t0)/dur)
				local target=hrp and hrp.Position or from
				local a=from:Lerp(mid,t) local b=mid:Lerp(target,t)
				s.CFrame=CFrame.new(a:Lerp(b,t))*CFrame.Angles(t*8,t*6,0)
				if t>=1 then c:Disconnect() s:Destroy() if i==1 then local snd=SFX:FindFirstChild("Pickup") if snd then local x=snd:Clone() x.Parent=workspace.CurrentCamera x:Play() game.Debris:AddItem(x,2) end end end
			end)
		end)
	end
	-- only a coral your Book is missing gets a message
	if sp and sp.book and not (player:FindFirstChild("Book") and player.Book:FindFirstChild(sp.id)) then
		local toast=RS:FindFirstChild("LocalToast")
		if toast then toast:Fire("New: "..sp.rarity.." "..sp.name,"Add it to your Coral Book.",col) end
	end
end)
-- gentle anemone sway (client only)
local anemones={}
for _,m in ipairs(reef:WaitForChild("Decor"):GetChildren()) do if m:GetAttribute("Sway") then
	local root=m.PrimaryPart local parts={} for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p~=root then parts[p]=root.CFrame:ToObjectSpace(p.CFrame) end end
	table.insert(anemones,{root=root,parts=parts,ph=math.random()*6}) end end
local acc=0
RunService.Heartbeat:Connect(function(dt)
	acc+=dt if acc<1/20 then return end acc=0
	local cam=workspace.CurrentCamera.CFrame.Position local t=os.clock()
	for _,a in ipairs(anemones) do
		if (a.root.Position-cam).Magnitude<70 then
			local sway=CFrame.Angles(math.sin(t*1.3+a.ph)*0.08,0,math.cos(t*1.1+a.ph)*0.08)
			for p,rel in pairs(a.parts) do p.CFrame=a.root.CFrame*sway*rel end
		end
	end
end)
