-- IslandLifeClient: waving flags and pennants, fish jumping off the shore, bobbing boats and chimney smoke.
-- Nothing here runs while the camera is under water.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TS=game:GetService("TweenService")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera
local isl=workspace:WaitForChild("Island")
local life=isl:WaitForChild("Life",20)

-- ===== flags & pennants: they swing on the edge that is tied (attribute Hinge), and only near the camera
local wavers={}
if life then for _,p in ipairs(life:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Wave") then local h=p:GetAttribute("Hinge") or Vector3.zero table.insert(wavers,{p=p,at=p.CFrame*CFrame.new(h),back=CFrame.new(-h),flag=p.Name~="Pennant",ph=(p.Position.X+p.Position.Z)*0.21}) end end end
local moving,moveTo,nextLook,nextWave={},{},0,0
local function wave(t,dt)
	nextLook-=dt if nextLook<=0 then nextLook=0.5 table.clear(moving) for _,w in ipairs(wavers) do if (w.at.Position-cam.CFrame.Position).Magnitude<(w.flag and 420 or 230) then table.insert(moving,w) end end end
	nextWave-=dt if nextWave>0 or #moving==0 then return end nextWave=1/30
	local parts={} table.clear(moveTo)
	for i,w in ipairs(moving) do parts[i]=w.p moveTo[i]=w.at*(w.flag and CFrame.Angles(0,math.sin(t*1.5+w.at.Position.X)*0.16+math.sin(t*3.7)*0.03,0) or CFrame.Angles(0,0,math.sin(t*2.3+w.ph)*0.2+math.sin(t*5.1+w.ph*2)*0.05))*w.back end
	workspace:BulkMoveTo(parts,moveTo,Enum.BulkMoveMode.FireCFrameChanged)
end

-- ===== boats that bob on the water
local bobbers={}
local dist=isl:FindFirstChild("Districts")
local ferry=dist and dist:FindFirstChild("BoatDock") and dist.BoatDock:FindFirstChild("Ferry")
if ferry then table.insert(bobbers,{m=ferry,cf=ferry:GetPivot(),ph=0}) end
local reef2=workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Reef2") local boat2=reef2 and reef2:FindFirstChild("Ferry") if boat2 then table.insert(bobbers,{m=boat2,cf=boat2:GetPivot(),ph=2}) end

-- ===== the daily wheel: drifts round slowly, and whirls when somebody spins it
local wheel=dist and dist:FindFirstChild("SpinWheel") local disc=wheel and wheel:FindFirstChild("Disc")
local discAt,turn,speed=disc and disc:GetPivot(),0,0
if disc then wheel:GetAttributeChangedSignal("SpinAt"):Connect(function() speed=9 end) end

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
local fishKit=game:GetService("ReplicatedStorage"):WaitForChild("ReefFish")
local function jump()
	local hrp=player.Character and player.Character:FindFirstChild("HumanoidRootPart") if not hrp or hrp.Position.Y<-3 then return end
	-- pick a water point 30-70 studs from the player
	local a=math.random()*math.pi*2 local d=30+math.random()*40
	local p=hrp.Position+Vector3.new(math.cos(a)*d,0,math.sin(a)*d)
	local r=workspace:Raycast(Vector3.new(p.X,60,p.Z),Vector3.new(0,-80,0))
	if not r or r.Material~=Enum.Material.Water then return end
	local start=Vector3.new(p.X,0,p.Z) local dir=Vector3.new(math.cos(a+1.6),0,math.sin(a+1.6))
	local fish=fishKit["Fish"..math.random(1,5)]:Clone() fish.Parent=workspace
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

local t,nextFish=0,3
RunService.RenderStepped:Connect(function(dt)
	t+=dt
	if cam.CFrame.Position.Y<-4 then return end
	wave(t,dt)
	for _,b in ipairs(bobbers) do if b.m.Parent then b.m:PivotTo(b.cf*CFrame.new(0,math.sin(t*1.1+b.ph)*0.35,0)*CFrame.Angles(math.sin(t*0.9)*0.03,0,math.sin(t*0.7+1)*0.05)) end end
	if disc and (cam.CFrame.Position-discAt.Position).Magnitude<240 then speed=math.max(0,speed-dt*(speed>2 and 2.2 or 0.8)) turn=(turn+dt*(0.14+speed))%(math.pi*2) disc:PivotTo(discAt*CFrame.Angles(0,0,turn)) end
	nextFish-=dt if nextFish<=0 then nextFish=2+math.random()*4 jump() end
end)
