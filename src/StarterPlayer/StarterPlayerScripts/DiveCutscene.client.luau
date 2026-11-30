-- Interactive dive: back 1.5 somersault off the dock into the reef
local PPS=game:GetService("ProximityPromptService") local TweenService=game:GetService("TweenService") local RunService=game:GetService("RunService") local SoundService=game:GetService("SoundService")
local player=game.Players.LocalPlayer local cam=workspace.CurrentCamera
local T=require(game.ReplicatedStorage:WaitForChild("UITheme"))
local busy=false
local gui=Instance.new("ScreenGui") gui.Name="DiveCinematic" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=40 gui.Parent=player:WaitForChild("PlayerGui")
local top=Instance.new("Frame",gui) top.BackgroundColor3=Color3.fromRGB(6,14,28) top.BorderSizePixel=0 top.Size=UDim2.fromScale(1,0.1) top.Position=UDim2.fromScale(0,-0.1)
local bot=top:Clone() bot.Parent=gui bot.Position=UDim2.fromScale(0,1)
local flash=Instance.new("Frame",gui) flash.BackgroundColor3=Color3.fromRGB(220,245,255) flash.BorderSizePixel=0 flash.Size=UDim2.fromScale(1,1) flash.BackgroundTransparency=1
local title=T.title(gui,"The Sunlit Reef",64) title.AnchorPoint=Vector2.new(0.5,0.5) title.Position=UDim2.fromScale(0.5,0.4) title.Size=UDim2.new(1,0,0,80) title.TextTransparency=1
local tstroke=title:FindFirstChildOfClass("UIStroke") tstroke.Transparency=1 tstroke.Thickness=4
local sub=T.text(gui,"WATCH YOUR AIR · FINN BUYS EVERY SHARD",20,Color3.fromRGB(255,224,200),T.Body) sub.AnchorPoint=Vector2.new(0.5,0.5) sub.Position=UDim2.fromScale(0.5,0.49) sub.Size=UDim2.new(1,0,0,30) sub.TextTransparency=1
local line=Instance.new("Frame",gui) line.AnchorPoint=Vector2.new(0.5,0.5) line.Position=UDim2.fromScale(0.5,0.455) line.Size=UDim2.fromOffset(0,3) line.BorderSizePixel=0 line.BackgroundColor3=T.Coral

local function tw(o,t,props,style,dir) local x=TweenService:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out),props) x:Play() return x end
local function sound(id,vol,speed) local s=Instance.new("Sound") s.SoundId=id s.Volume=vol or 1 s.PlaybackSpeed=speed or 1 s.Parent=SoundService s:Play() game.Debris:AddItem(s,6) end
local function emitter(parent,props) local e=Instance.new("ParticleEmitter") for k,v in pairs(props) do e[k]=v end e.Parent=parent return e end
local function splash(pos)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one p.Position=pos p.Parent=workspace
	emitter(p,{Texture="rbxasset://textures/particles/smoke_main.dds",Rate=0,Speed=NumberRange.new(16,30),SpreadAngle=Vector2.new(22,22),Acceleration=Vector3.new(0,-70,0),Lifetime=NumberRange.new(0.6,1.1),
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.7),NumberSequenceKeypoint.new(1,2.4)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.05),NumberSequenceKeypoint.new(1,1)}),Color=ColorSequence.new(Color3.fromRGB(245,252,255)),EmissionDirection=Enum.NormalId.Top}):Emit(90)
	emitter(p,{Texture="rbxassetid://109857987178165",Rate=0,Speed=NumberRange.new(8,20),SpreadAngle=Vector2.new(60,60),Acceleration=Vector3.new(0,-50,0),Lifetime=NumberRange.new(0.5,0.9),
		Size=NumberSequence.new(0.35,0.05),Color=ColorSequence.new(Color3.fromRGB(255,255,255)),EmissionDirection=Enum.NormalId.Top}):Emit(60)
	for i,sz in ipairs({16,26}) do
		local ring=Instance.new("Part") ring.Anchored=true ring.CanCollide=false ring.CanQuery=false ring.Shape=Enum.PartType.Cylinder ring.Material=Enum.Material.SmoothPlastic ring.Color=Color3.fromRGB(245,252,255) ring.Transparency=0.25 ring.Size=Vector3.new(0.12,2,2)
		ring.CFrame=CFrame.new(pos+Vector3.new(0,0.08,0))*CFrame.Angles(0,0,math.rad(90)) ring.Parent=workspace
		task.delay((i-1)*0.15,function() tw(ring,1.5,{Size=Vector3.new(0.12,sz,sz),Transparency=1}) end) game.Debris:AddItem(ring,2)
	end
	local b=Instance.new("Part") b.Anchored=true b.CanCollide=false b.CanQuery=false b.Transparency=1 b.Size=Vector3.new(2,2,2) b.Position=pos-Vector3.new(0,3,0) b.Parent=workspace
	emitter(b,{Texture="rbxassetid://109857987178165",Rate=0,Speed=NumberRange.new(3,10),SpreadAngle=Vector2.new(180,180),Acceleration=Vector3.new(0,12,0),Lifetime=NumberRange.new(1,2.2),Size=NumberSequence.new(0.3,0.08),Transparency=NumberSequence.new(0.1,0.95),Color=ColorSequence.new(Color3.fromRGB(230,250,255))}):Emit(160)
	game.Debris:AddItem(p,3) game.Debris:AddItem(b,3)
end
local ctrl
task.spawn(function() local pm=player.PlayerScripts:WaitForChild("PlayerModule",15) if pm then local ok,m=pcall(require,pm) if ok then ctrl=m:GetControls() end end end)
local function controls(on) if ctrl then if on then ctrl:Enable() else ctrl:Disable() end end end
local function camTo(cf,t,style) return tw(cam,t,{CFrame=cf},style or Enum.EasingStyle.Sine,Enum.EasingDirection.InOut) end
local function run(dur,fn) local t0=os.clock() while true do local t=math.min(1,(os.clock()-t0)/dur) fn(t) if t>=1 then break end RunService.Heartbeat:Wait() end end
local function ease(t) return t*t*t*(t*(t*6-15)+10) end

local function dive(prompt)
	if busy then return end
	local char=player.Character if not char then return end
	local hum=char:FindFirstChildOfClass("Humanoid") local hrp=char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health<=0 then return end
	busy=true prompt.Enabled=false controls(false)
	local spot=prompt.Parent.Position-Vector3.new(0,2.5,0)
	local standY=spot.Y+hum.HipHeight+hrp.Size.Y/2+0.05
	local base=CFrame.lookAt(Vector3.new(spot.X,standY,spot.Z),Vector3.new(spot.X,standY,spot.Z-10)) -- back to the sea
	tw(top,0.5,{Position=UDim2.fromScale(0,0)}) tw(bot,0.5,{Position=UDim2.fromScale(0,0.9)})
	hrp.Anchored=true
	local an=hum:FindFirstChildOfClass("Animator") if an then for _,tr in ipairs(an:GetPlayingAnimationTracks()) do tr:Stop(0.2) end end
	cam.CameraType=Enum.CameraType.Scriptable
	camTo(CFrame.lookAt(spot+Vector3.new(14,4,-4),spot+Vector3.new(0,3.5,1)),0.9)
	tw(hrp,0.7,{CFrame=base},Enum.EasingStyle.Sine).Completed:Wait()
	char:SetAttribute("DivePose","Ready") task.wait(0.5)
	char:SetAttribute("DivePose","Crouch") tw(hrp,0.28,{CFrame=base*CFrame.new(0,-0.55,0)},Enum.EasingStyle.Quad) task.wait(0.3)
	sound("rbxasset://sounds/swoosh.wav",0.6,0.85)
	char:SetAttribute("DivePose","Tuck")
	local splashed=false local last
	-- measure the water under the landing so the flip and glide never end inside the seabed
	local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={char} rp.IgnoreWater=true
	local function floorAt(p) local r=workspace:Raycast(Vector3.new(p.X,-0.5,p.Z),Vector3.new(0,-300,0),rp) return r and r.Position.Y or -300 end
	local landing=(base*CFrame.new(0,0,9)).Position
	local allowed=floorAt(landing)+4.5
	local target=math.max(-11,allowed-standY)
	local k=15-target
	camTo(CFrame.lookAt(spot+Vector3.new(15,7,3),spot+Vector3.new(0,2,6)),1.6)
	run(1.7,function(t)
		local s=t+0.55*math.sin(2*math.pi*t)/(2*math.pi) -- slow-motion near the apex
		local back=9*s
		local y=15*s-k*s*s-0.55*(1-s)
		local rot=3*math.pi*ease(math.clamp(s*1.08,0,1))
		if s>0.62 then char:SetAttribute("DivePose","Streamline") end
		local cf=base*CFrame.new(0,y,back)*CFrame.Angles(rot,0,0)
		hrp.CFrame=cf last=cf
		if not splashed and cf.Position.Y<0.4 then splashed=true
			splash(Vector3.new(cf.Position.X,0.15,cf.Position.Z))
			sound("rbxasset://sounds/impact_water.mp3",1,1)
			flash.BackgroundTransparency=0.5 tw(flash,0.45,{BackgroundTransparency=1})
		end
	end)
	-- underwater: glide down and level out toward the reef
	local entry=last.Position
	local finPos=entry+Vector3.new(0,-9,9)
	local finFloor=floorAt(finPos)+4
	finPos=Vector3.new(finPos.X,math.min(-2.5,math.max(finPos.Y,finFloor)),finPos.Z)
	local fin=CFrame.lookAt(finPos,finPos+Vector3.new(0,-0.15,1))
	cam.CFrame=CFrame.lookAt(entry+Vector3.new(7,-6,-4),entry+Vector3.new(0,-5,4))
	camTo(CFrame.lookAt(fin.Position+Vector3.new(3,3,-13),fin.Position+Vector3.new(0,-1,8)),1.6)
	local trail=Instance.new("ParticleEmitter") trail.Texture="rbxassetid://109857987178165" trail.Rate=80 trail.Lifetime=NumberRange.new(1,1.8) trail.Speed=NumberRange.new(1,3) trail.Acceleration=Vector3.new(0,8,0) trail.Size=NumberSequence.new(0.28,0.05) trail.Transparency=NumberSequence.new(0.1,1) trail.Parent=hrp
	local startCF=last
	run(1.4,function(t) local e=ease(t)
		local pos=startCF.Position:Lerp(fin.Position,e)
		local rotCF=startCF.Rotation:Lerp(fin.Rotation,math.clamp(e*1.3,0,1))
		hrp.CFrame=CFrame.new(pos)*rotCF
		if t>0.55 and char:GetAttribute("DivePose") then char:SetAttribute("DivePose",nil) end
	end)
	trail.Rate=0 game.Debris:AddItem(trail,2)
	char:SetAttribute("DivePose",nil)
	hrp.Anchored=false
	tw(line,1,{Size=UDim2.fromOffset(180,3)},Enum.EasingStyle.Quint)
	tw(title,1.1,{TextTransparency=0}) tw(tstroke,1.1,{Transparency=0})
	task.delay(0.35,function() tw(sub,1.1,{TextTransparency=0}) end)
	cam.CameraType=Enum.CameraType.Custom controls(true)
	tw(top,0.8,{Position=UDim2.fromScale(0,-0.1)}) tw(bot,0.8,{Position=UDim2.fromScale(0,1)})
	task.wait(2.8)
	tw(title,1.1,{TextTransparency=1}) tw(tstroke,1.1,{Transparency=1}) tw(sub,1.1,{TextTransparency=1}) tw(line,1,{Size=UDim2.fromOffset(0,3)})
	task.wait(1.3) busy=false prompt.Enabled=true
end
local hook=Instance.new("BindableEvent") hook.Name="DiveTest" hook.Parent=script
local divePrompt=workspace:WaitForChild("Island"):WaitForChild("DivePier"):WaitForChild("DiveEntrance"):WaitForChild("DivePrompt"):WaitForChild("ProximityPrompt")
divePrompt.ActionText="Dive In" divePrompt.HoldDuration=0
hook.Event:Connect(function() task.spawn(dive,divePrompt) end)
PPS.PromptTriggered:Connect(function(prompt) if prompt:GetAttribute("Dive") then task.spawn(dive,prompt) end end)
local spotPart=workspace.Island.DivePier.DiveEntrance:WaitForChild("DiveSpot")
local lastAuto=0
RunService.Heartbeat:Connect(function()
	if busy then return end
	local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart") local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health<=0 then return end
	local rel=hrp.Position-spotPart.Position
	if Vector2.new(rel.X,rel.Z).Magnitude<2.3 and rel.Y>0 and rel.Y<6 and os.clock()-lastAuto>4 then lastAuto=os.clock() task.spawn(dive,divePrompt) end
end)
