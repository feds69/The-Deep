-- TIDAL SWIM v4 — custom water controller.
-- In water the humanoid hands control to us (Physics state). A LinearVelocity gives
-- momentum-based gliding and neutral buoyancy, an AlignOrientation pitches the whole body
-- into the swim direction, and a procedural front crawl / tread-water animation runs on the
-- limbs with every joint temporally smoothed.
local RunService=game:GetService("RunService") local UIS=game:GetService("UserInputService") local TweenService=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local char=script.Parent local hum=char:WaitForChild("Humanoid") local hrp=char:WaitForChild("HumanoidRootPart")
if hum.RigType~=Enum.HumanoidRigType.R15 then return end
local cam=workspace.CurrentCamera
local V3=Vector3.new local A=CFrame.Angles
local sin,cos,clamp,exp,pi=math.sin,math.cos,math.clamp,math.exp,math.pi
local function lerp(a,b,t) return a+(b-a)*t end
local function damp(k,dt) return 1-exp(-k*dt) end
local function ease(t) t=clamp(t,0,1) return t*t*(3-2*t) end

local SPEED=15 local DASH_SPEED=34 local ACCEL,DECEL=3.0,1.8 local SURFACE_Y=-0.9 local EXIT_DEPTH=2.4

local J={}
local function j(part,name) local p=char:WaitForChild(part,5) J[name]=p and p:FindFirstChild(name) end
j("LowerTorso","Root") j("UpperTorso","Waist") j("Head","Neck")
j("RightUpperArm","RightShoulder") j("LeftUpperArm","LeftShoulder") j("RightLowerArm","RightElbow") j("LeftLowerArm","LeftElbow")
j("RightHand","RightWrist") j("LeftHand","LeftWrist")
j("RightUpperLeg","RightHip") j("LeftUpperLeg","LeftHip") j("RightLowerLeg","RightKnee") j("LeftLowerLeg","LeftKnee") j("RightFoot","RightAnkle") j("LeftFoot","LeftAnkle")
local smooth={} for n in pairs(J) do smooth[n]=CFrame.new() end

local att=Instance.new("Attachment") att.Name="SwimAtt" att.Parent=hrp
local lv=Instance.new("LinearVelocity") lv.Name="SwimVelocity" lv.Attachment0=att lv.RelativeTo=Enum.ActuatorRelativeTo.World lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector lv.MaxForce=0 lv.Enabled=false lv.Parent=hrp
local ao=Instance.new("AlignOrientation") ao.Name="SwimAlign" ao.Mode=Enum.OrientationAlignmentMode.OneAttachment ao.Attachment0=att ao.MaxTorque=math.huge ao.MaxAngularVelocity=9 ao.Responsiveness=9 ao.Enabled=false ao.Parent=hrp

local controls
task.spawn(function() local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",5) if pm then local ok,m=pcall(require,pm) if ok and m.GetControls then controls=m:GetControls() end end end)
-- new Input Action System (StarterPlayer.PlayerModule.InputContexts.CharacterContext)
local moveAction,jumpAction
local function findActions()
	for _,root in ipairs({player,game:GetService("StarterPlayer")}) do
		for _,d in ipairs(root:GetDescendants()) do
			if d.ClassName=="InputAction" then
				if d.Name=="MoveAction" and not moveAction then moveAction=d end
				if d.Name=="JumpAction" and not jumpAction then jumpAction=d end
			end
		end
	end
end
pcall(findActions)
local function readMove()
	-- 1) Input Action System
	if moveAction then local ok,v=pcall(function() return moveAction:GetState() end)
		if ok and typeof(v)=="Vector2" and v.Magnitude>0.05 then return Vector3.new(v.X,0,-v.Y) end end
	-- 2) legacy PlayerModule
	if controls then local ok,v=pcall(function() return controls:GetMoveVector() end) if ok and v and v.Magnitude>0.05 then return v end end
	-- 3) whatever the humanoid was told to do (works with any controller)
	local md=hum.MoveDirection
	if md.Magnitude>0.05 then
		local cf=cam.CFrame local r=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z) local f=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
		if r.Magnitude>0.01 and f.Magnitude>0.01 then r=r.Unit f=f.Unit return Vector3.new(md:Dot(r),0,-md:Dot(f)) end
	end
	return Vector3.zero
end
local function jumpHeld()
	if jumpAction then local ok,v=pcall(function() return jumpAction:GetState() end) if ok and v==true then return true end end
	return hum.Jump
end

local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true
local function floorBelow(dist) rp.FilterDescendantsInstances={char} return workspace:Raycast(hrp.Position,V3(0,-dist,0),rp) end
local function waterAt(p)
	local lo=V3(math.floor(p.X/4)*4,math.floor(p.Y/4)*4,math.floor(p.Z/4)*4)
	local ok,m=pcall(function() return workspace.Terrain:ReadVoxels(Region3.new(lo,lo+V3(4,4,4)),4) end)
	return ok and m[1][1][1]==Enum.Material.Water
end

local swimming=false
local vel=Vector3.zero
local heading=V3(0,0,-1)
local bank,yawRate,lastYaw=0,0,nil
local moveW,swimW,surfW=0,0,0
local phase,kickPhase=0,0
local dashT,dashCD=-10,-10
local leaveT=0

local bubbles=Instance.new("ParticleEmitter") bubbles.Texture="rbxassetid://119624282730519" bubbles.Rate=0 bubbles.Lifetime=NumberRange.new(0.8,1.6)
bubbles.Speed=NumberRange.new(1,3) bubbles.SpreadAngle=Vector2.new(35,35) bubbles.Acceleration=V3(0,7,0) bubbles.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.22),NumberSequenceKeypoint.new(1,0.04)})
bubbles.Transparency=NumberSequence.new(0.15,1) bubbles.Color=ColorSequence.new(Color3.fromRGB(225,248,255)) bubbles.LightEmission=0.3 bubbles.Parent=char:WaitForChild("LowerTorso")

local leapReady=0
local function enterSwim()
	if swimming then return end
	swimming=true
	hum.AutoRotate=false
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	vel=hrp.AssemblyLinearVelocity*0.35
	local f=hrp.CFrame.LookVector local fl=V3(f.X,0,f.Z) heading=fl.Magnitude>0.1 and fl.Unit or V3(0,0,-1)
	lv.MaxForce=math.huge lv.VectorVelocity=vel lv.Enabled=true
	ao.CFrame=hrp.CFrame.Rotation ao.Enabled=true
	local an=hum:FindFirstChildOfClass("Animator") if an then for _,t in ipairs(an:GetPlayingAnimationTracks()) do t:Stop(0.3) end end
	script:SetAttribute("Swimming",true)
end
local function exitSwim(leap)
	if not swimming then return end
	swimming=false
	lv.Enabled=false ao.Enabled=false
	local flat=V3(heading.X,0,heading.Z) if flat.Magnitude<0.1 then flat=V3(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z) end
	if flat.Magnitude<0.05 then flat=V3(0,0,-1) end
	hrp.CFrame=CFrame.lookAt(hrp.Position,hrp.Position+flat.Unit)
	hum.AutoRotate=true
	if leap then leapReady=os.clock()+0.7 hum:ChangeState(Enum.HumanoidStateType.Jumping) hrp.AssemblyLinearVelocity=V3(flat.Unit.X*12,48,flat.Unit.Z*12)
	else hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
	bubbles.Rate=0
	script:SetAttribute("Swimming",false)
end
local function dash()
	if not swimming or os.clock()-dashCD<2.2 then return end
	dashCD=os.clock() dashT=os.clock()
	bubbles.Rate=70
	TweenService:Create(cam,TweenInfo.new(0.3,Enum.EasingStyle.Quad),{FieldOfView=80}):Play()
	local snd=Instance.new("Sound") snd.SoundId="rbxasset://sounds/swoosh.wav" snd.Volume=0.45 snd.PlaybackSpeed=0.75 snd.Parent=hrp snd:Play() game.Debris:AddItem(snd,2)
	task.delay(0.9,function() bubbles.Rate=0 TweenService:Create(cam,TweenInfo.new(0.8,Enum.EasingStyle.Quad),{FieldOfView=70}):Play() end)
end
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if i.KeyCode==Enum.KeyCode.LeftShift or i.KeyCode==Enum.KeyCode.ButtonL3 then dash() end
	if (i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.ButtonA) and swimming and hrp.Position.Y>SURFACE_Y-1.3 then exitSwim(true) end
end)
hum.Died:Connect(function() exitSwim(false) end)
local dashEv=Instance.new("BindableEvent") dashEv.Name="Dash" dashEv.Parent=script dashEv.Event:Connect(dash)
local function upHeld() return UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonA) or jumpHeld() end
local function downHeld() return UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.C) or UIS:IsKeyDown(Enum.KeyCode.ButtonB) end

-- ================= PHYSICS / CONTROL =================
local faceDir=V3(0,0,-1)   -- horizontal facing (never vertical)
local function turnToward(cur,goal,maxStep)
	local a1=math.atan2(-cur.X,-cur.Z) local a2=math.atan2(-goal.X,-goal.Z)
	local d=(a2-a1+pi)%(2*pi)-pi
	local a=a1+clamp(d,-maxStep,maxStep) return V3(-math.sin(a),0,-math.cos(a))
end
local pitch=0              -- body pitch from travel (-60..60 deg)
RunService.Stepped:Connect(function(_,dt)
	dt=math.min(dt,1/20)
	if hrp.Anchored or char:GetAttribute("DivePose") or char:GetAttribute("AirLift") or hum.Health<=0 then if swimming then exitSwim(false) end return end
	local p=hrp.Position
	local inWater=waterAt(p+V3(0,0.4,0)) or waterAt(p-V3(0,1.2,0))
	if not swimming then
		if inWater and os.clock()>leapReady then
			local fl=floorBelow(EXIT_DEPTH+3.2)
			if not fl or p.Y<-2.5 then
				enterSwim()
				local l=cam.CFrame.LookVector local fl2=V3(l.X,0,l.Z) if fl2.Magnitude>0.1 then faceDir=fl2.Unit end
			end
		end
		return
	end
	if not inWater and p.Y>1.2 then leaveT+=dt if leaveT>0.25 then exitSwim(false) return end else leaveT=0 end
	local fl=floorBelow(3.1)
	if fl and fl.Position.Y>-2.6 and p.Y>-2.2 then exitSwim(false) return end

	local mv=script:GetAttribute("TestMove") or readMove()
	script:SetAttribute("DbgMove",mv)
	local cf=cam.CFrame
	local wish=cf.RightVector*mv.X+cf.LookVector*(-mv.Z)
	local vert=(upHeld() and 1 or 0)-(downHeld() and 1 or 0)
	if script:GetAttribute("TestVert") then vert=script:GetAttribute("TestVert") end
	wish+=V3(0,vert*0.9,0)
	if wish.Magnitude>1 then wish=wish.Unit end
	local nearTop=p.Y>SURFACE_Y-1.6
	local atSurface=nearTop and wish.Y>-0.35
	surfW=lerp(surfW,atSurface and 1 or 0,damp(5,dt))
	local now=os.clock()
	local dashK=clamp(1-(now-dashT)/0.9,0,1)
	local speed=lerp(SPEED,DASH_SPEED,ease(dashK))*(player:GetAttribute("SwimSpeedMult") or 1)
	local target=wish*speed
	if wish.Magnitude<0.05 then target=V3(0,sin(now*1.2)*0.25,0) end
	if dashK>0 and wish.Magnitude<0.05 then target=(faceDir*math.cos(pitch)+V3(0,math.sin(pitch),0))*speed end
	if atSurface then target=V3(target.X,0,target.Z)*0.85 end
	-- horizontal and vertical are smoothed separately so the surface can catch you firmly
	local hT=V3(target.X,0,target.Z) local hV=V3(vel.X,0,vel.Z)
	hV=hV:Lerp(hT,damp(hT.Magnitude>hV.Magnitude and ACCEL or DECEL,dt))
	local vy=vel.Y
	if atSurface then
		local want=clamp((SURFACE_Y+sin(now*1.6)*0.12-p.Y)*3.5,-8,6)
		vy=lerp(vy,want,damp(6,dt))
	else
		vy=lerp(vy,target.Y,damp(math.abs(target.Y)>math.abs(vy) and ACCEL or DECEL,dt))
		if p.Y>SURFACE_Y-0.4 and vy>0 then vy=vy*0.5 end
	end
	vel=hV+V3(0,vy,0)
	lv.VectorVelocity=vel

	-- facing: only from horizontal travel (stable), else camera when idle with a tool
	local hs=hV.Magnitude local sp=vel.Magnitude
	if hs>1.5 then local hd=hV.Unit local ang=math.acos(clamp(faceDir:Dot(hd),-1,1)) faceDir=turnToward(faceDir,hd,math.max(ang*damp(5,dt),dt*1.2)*(hs>4 and 1 or 0.6))
	elseif char:FindFirstChildOfClass("Tool") then local l=V3(cf.LookVector.X,0,cf.LookVector.Z) if l.Magnitude>0.1 then local ang=math.acos(clamp(faceDir:Dot(l.Unit),-1,1)) faceDir=turnToward(faceDir,l.Unit,ang*damp(4,dt)) end end
	heading=faceDir
	local moving=sp>2.5 or (moveW>0.5 and sp>1.2)
	moveW=lerp(moveW,moving and 1 or 0,damp(3,dt))
	-- pitch from the travel angle, capped
	local travelPitch=(sp>1.5) and math.asin(clamp(vel.Y/sp,-1,1)) or 0
	if atSurface then travelPitch=math.rad(10) end
	pitch=lerp(pitch,clamp(travelPitch,-math.rad(60),math.rad(60)),damp(3.5,dt))
	-- banking from horizontal turn rate
	local yaw=math.atan2(-faceDir.X,-faceDir.Z)
	if lastYaw then local d=(yaw-lastYaw+pi)%(2*pi)-pi yawRate=lerp(yawRate,d/dt,damp(4,dt)) end lastYaw=yaw
	bank=lerp(bank,clamp(-yawRate*0.2,-0.5,0.5)*moveW,damp(3.5,dt))
	-- swim frame: long axis U along (faceDir pitched), chest facing down
	local U=(faceDir*math.cos(pitch)+V3(0,math.sin(pitch),0)).Unit
	local F=(V3(0,-1,0)+U*U.Y).Unit
	local swimCF=CFrame.lookAt(Vector3.zero,F,U)*A(0,bank,0)
	local barrel=(now-dashT)<0.6 and 2*pi*ease((now-dashT)/0.6) or 0
	if barrel>0 then swimCF=swimCF*A(0,barrel,0) end
	local idleCF=CFrame.lookAt(Vector3.zero,faceDir)*A(-0.1,0,0)
	ao.Responsiveness=barrel>0 and 30 or 10
	ao.CFrame=idleCF:Lerp(swimCF,ease(moveW))
	if dashK<=0 then bubbles.Rate=(moveW>0.6 and sp>8 and not atSurface) and 5 or 0 end
end)
hum.StateChanged:Connect(function(_,new)
	if swimming and new~=Enum.HumanoidStateType.Physics and new~=Enum.HumanoidStateType.Dead then hum:ChangeState(Enum.HumanoidStateType.Physics) end
end)

-- ================= ANIMATION =================
local function armCrawl(f)
	local th,el,sp
	if f<0.58 then local t=f/0.58 th=pi-pi*ease(t) el=0.12+sin(t*pi)*0.55 sp=0.08
	else local t=(f-0.58)/0.42 th=-pi*ease(t) el=0.2+sin(t*pi)*1.35 sp=0.12+sin(t*pi)*0.35 end
	return th,el,sp
end
RunService.Stepped:Connect(function(_,dt)
	if not J.Root or dt<=0 then return end
	dt=math.min(dt,1/20)
	local now=os.clock()
	local pose=char:GetAttribute("DivePose")
	swimW=lerp(swimW,(swimming or pose) and 1 or 0,damp(7,dt))
	local tool=char:FindFirstChildOfClass("Tool")
	local swingT=char:GetAttribute("SwingT") local swing=swingT and (now-swingT)<0.4 and (now-swingT)/0.4
	if swimW<0.01 then
		if swing and J.RightShoulder then
			local a=swing<0.35 and lerp(0.4,2.9,ease(swing/0.35)) or lerp(2.9,0.5,ease((swing-0.35)/0.65))
			J.RightShoulder.Transform=A(a,0,0) if J.RightElbow then J.RightElbow.Transform=A(0.4,0,0) end
		end
		return
	end
	local sp=vel.Magnitude
	local dashing=(now-dashT)<0.9
	local strokeRate=lerp(0.55,0.95,clamp(sp/SPEED,0,1))*(dashing and 1.5 or 1)
	phase=(phase+dt*strokeRate*moveW+dt*0.05)%1
	kickPhase=(kickPhase+dt*lerp(1.2,3.0,moveW)*(dashing and 1.6 or 1))%1
	local rT,rE,rS=armCrawl(phase) local lT,lE,lS=armCrawl((phase+0.5)%1)
	local roll=0.34*sin(phase*2*pi+pi/2)
	local k=sin(kickPhase*2*pi)
	local bp=(phase*2+0.25)%2
	local breathing=(bp>1) and sin((bp-1)*pi) or 0
	local headUp=lerp(0.95,1.2,surfW)
	local crawl={
		Root=A(0,roll*0.55,0), Waist=A(0.04*k,roll*0.45,0), Neck=A(headUp,breathing*0.8*(1-surfW*0.5),0),
		RightShoulder=A(rT,0,-rS),LeftShoulder=A(lT,0,lS), RightElbow=A(rE,0,0),LeftElbow=A(lE,0,0),
		RightWrist=A(-0.2,0,0),LeftWrist=A(-0.2,0,0),
		RightHip=A(k*0.3,0,0.04),LeftHip=A(-k*0.3,0,-0.04),
		RightKnee=A(-0.12-math.max(0,-k)*0.32,0,0),LeftKnee=A(-0.12-math.max(0,k)*0.32,0,0),
		RightAnkle=A(-0.75,0,0),LeftAnkle=A(-0.75,0,0),
	}
	if dashing then
		local dk=sin(now*15)
		crawl.RightShoulder=A(pi,0,-0.08) crawl.LeftShoulder=A(pi,0,0.08) crawl.RightElbow=A(0.05,0,0) crawl.LeftElbow=A(0.05,0,0)
		crawl.Neck=A(0.5,0,0) crawl.Waist=A(dk*0.14,0,0) crawl.Root=A(dk*0.06,0,0)
		crawl.RightHip=A(dk*0.42,0,0) crawl.LeftHip=A(dk*0.42,0,0)
		crawl.RightKnee=A(-0.15-math.max(0,dk)*0.45,0,0) crawl.LeftKnee=crawl.RightKnee
	end
	local t=now
	local tread={
		Root=A(sin(t*1.1)*0.03,0,sin(t*0.8)*0.035), Waist=A(0.05,sin(t*0.6)*0.08,0), Neck=A(0.08+sin(t*0.7)*0.05,sin(t*0.45)*0.25,0),
		RightShoulder=A(0.5+sin(t*2.4)*0.1,0,-0.65-sin(t*2.4)*0.25),LeftShoulder=A(0.5+sin(t*2.4+pi)*0.1,0,0.65+sin(t*2.4)*0.25),
		RightElbow=A(0.55,0,0),LeftElbow=A(0.55,0,0),RightWrist=A(0,0,sin(t*2.4)*0.35),LeftWrist=A(0,0,-sin(t*2.4)*0.35),
		RightHip=A(0.55+sin(t*2.5)*0.2,0,0.1+cos(t*2.5)*0.14),LeftHip=A(0.55-sin(t*2.5)*0.2,0,-0.1+cos(t*2.5)*0.14),
		RightKnee=A(-1.0+cos(t*2.5)*0.2,0,0),LeftKnee=A(-1.0-cos(t*2.5)*0.2,0,0), RightAnkle=A(-0.3,0,0),LeftAnkle=A(-0.3,0,0),
	}
	local target
	if pose=="Ready" then target={Root=A(math.rad(8),0,0),Waist=A(-0.1,0,0),Neck=A(-0.15,0,0),RightShoulder=A(2.7,0,0.25),LeftShoulder=A(2.7,0,-0.25),RightElbow=A(0.2,0,0),LeftElbow=A(0.2,0,0),RightHip=A(0.35,0,0),LeftHip=A(0.35,0,0),RightKnee=A(-0.7,0,0),LeftKnee=A(-0.7,0,0),RightAnkle=A(0.35,0,0),LeftAnkle=A(0.35,0,0)}
	elseif pose=="Crouch" then target={Root=CFrame.new(0,-0.6,0)*A(math.rad(18),0,0),Waist=A(0.25,0,0),Neck=A(-0.2,0,0),RightShoulder=A(-0.6,0,0.15),LeftShoulder=A(-0.6,0,-0.15),RightElbow=A(0.3,0,0),LeftElbow=A(0.3,0,0),RightHip=A(1.1,0,0),LeftHip=A(1.1,0,0),RightKnee=A(-1.5,0,0),LeftKnee=A(-1.5,0,0),RightAnkle=A(0.5,0,0),LeftAnkle=A(0.5,0,0)}
	elseif pose=="Tuck" then target={Root=CFrame.new(),Waist=A(0.55,0,0),Neck=A(0.45,0,0),RightShoulder=A(1.3,0,0.2),LeftShoulder=A(1.3,0,-0.2),RightElbow=A(1.7,0,0),LeftElbow=A(1.7,0,0),RightHip=A(2.2,0,0),LeftHip=A(2.2,0,0),RightKnee=A(-2.3,0,0),LeftKnee=A(-2.3,0,0),RightAnkle=A(-0.4,0,0),LeftAnkle=A(-0.4,0,0)}
	elseif pose=="Streamline" then target={Root=CFrame.new(),Waist=CFrame.new(),Neck=A(0.15,0,0),RightShoulder=A(pi,0,0.1),LeftShoulder=A(pi,0,-0.1),RightElbow=CFrame.new(),LeftElbow=CFrame.new(),RightHip=CFrame.new(),LeftHip=CFrame.new(),RightKnee=A(-0.05,0,0),LeftKnee=A(-0.05,0,0),RightAnkle=A(-0.8,0,0),LeftAnkle=A(-0.8,0,0)} end
	local mw=ease(moveW)
	local kk=damp(pose and 14 or 11,dt)
	for name,joint in pairs(J) do
		local cfT
		if target then cfT=target[name] or CFrame.new() else cfT=tread[name]:Lerp(crawl[name] or CFrame.new(),mw) end
		if not target and tool and (name=="RightShoulder" or name=="RightElbow") then
			if swing then
				local a=swing<0.35 and lerp(1.4,3.2,ease(swing/0.35)) or lerp(3.2,1.1,ease((swing-0.35)/0.65))
				cfT=(name=="RightShoulder") and A(a,0,-0.1) or A(0.3,0,0)
			else cfT=(name=="RightShoulder") and A(lerp(1.3,2.9,mw),0,-0.12) or A(lerp(0.55,0.12,mw),0,0) end
		end
		smooth[name]=smooth[name]:Lerp(cfT,(swing and (name=="RightShoulder" or name=="RightElbow")) and damp(30,dt) or kk)
		joint.Transform=joint.Transform:Lerp(smooth[name],swimW)
	end
end)
