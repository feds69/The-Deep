-- Underwater look: rich colour grade by depth, distance haze, bloom, marine snow, caustic shimmer
local RunService=game:GetService("RunService") local Lighting=game:GetService("Lighting") local SoundService=game:GetService("SoundService")
local player=game.Players.LocalPlayer local cam=workspace.CurrentCamera local Terrain=workspace.Terrain
local cc=Instance.new("ColorCorrectionEffect") cc.Name="UnderwaterCC" cc.Enabled=false cc.Parent=Lighting
local dof=Instance.new("DepthOfFieldEffect") dof.Name="UnderwaterDOF" dof.Enabled=false dof.FarIntensity=0.45 dof.NearIntensity=0 dof.FocusDistance=18 dof.InFocusRadius=34 dof.Parent=Lighting
local bloom=Instance.new("BloomEffect") bloom.Name="UnderwaterBloom" bloom.Enabled=false bloom.Intensity=0.6 bloom.Size=28 bloom.Threshold=1.4 bloom.Parent=Lighting
local amb=Instance.new("Sound") amb.Name="UnderwaterAmbience" amb.SoundId="rbxassetid://9112889917" amb.Looped=true amb.Volume=0 amb.Parent=SoundService amb:Play()
local baseExp=Lighting.ExposureCompensation
-- marine snow volume that follows the camera
local snowPart=Instance.new("Part") snowPart.Name="MarineSnow" snowPart.Anchored=true snowPart.CanCollide=false snowPart.CanQuery=false snowPart.CanTouch=false snowPart.Transparency=1 snowPart.Size=Vector3.new(60,30,60) snowPart.Parent=cam
local snow=Instance.new("ParticleEmitter") snow.Shape=Enum.ParticleEmitterShape.Box snow.ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward snow.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume
snow.Texture="rbxassetid://109857987178165" snow.Rate=0 snow.Lifetime=NumberRange.new(6,10) snow.Speed=NumberRange.new(0.2,0.6) snow.SpreadAngle=Vector2.new(180,180)
snow.Acceleration=Vector3.new(0,-0.15,0) snow.Drag=0.5 snow.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.2,0.12),NumberSequenceKeypoint.new(0.8,0.12),NumberSequenceKeypoint.new(1,0)})
snow.Transparency=NumberSequence.new(0.35) snow.Color=ColorSequence.new(Color3.fromRGB(220,245,255)) snow.LightEmission=0.4 snow.LightInfluence=0.2 snow.Parent=snowPart
local function inWater(pos)
	local r=Region3.new(pos-Vector3.new(2,2,2),pos+Vector3.new(2,2,2)):ExpandToGrid(4)
	local ok,m=pcall(function() return Terrain:ReadVoxels(r,4) end)
	return ok and m[1][1][1]==Enum.Material.Water
end
local stops={ -- depth, tint, saturation, contrast, brightness, exposure
	{0,  Color3.fromRGB(150,236,255), 0.25, 0.10, 0.02, 0},
	{25, Color3.fromRGB(96,206,255),  0.18, 0.12, -0.02,-0.3},
	{80, Color3.fromRGB(70,150,245),  0.05, 0.14, -0.08,-0.8},
	{160,Color3.fromRGB(56,96,215),  -0.05, 0.16, -0.14,-1.3},
	{240,Color3.fromRGB(46,62,170),  -0.12, 0.18, -0.2, -1.7},
}
local function sample(d)
	for i=1,#stops-1 do local a,b=stops[i],stops[i+1]
		if d<=b[1] then local t=(d-a[1])/(b[1]-a[1]) return a[2]:Lerp(b[2],t),a[3]+(b[3]-a[3])*t,a[4]+(b[4]-a[4])*t,a[5]+(b[5]-a[5])*t,a[6]+(b[6]-a[6])*t end end
	local z=stops[#stops] return z[2],z[3],z[4],z[5],z[6]
end
local was=false local sd=0 local bubbleE
RunService.RenderStepped:Connect(function(dt)
	local p=cam.CFrame.Position
	local under=p.Y<0.3 and inWater(p)
	if under then
		sd+=(math.max(0,-p.Y)-sd)*math.min(1,dt*3)
		local tint,sat,con,bri,exp=sample(sd)
		local shimmer=(sd<35) and math.sin(os.clock()*2.3)*0.012*(1-sd/35) or 0
		cc.Enabled=true cc.TintColor=tint cc.Saturation=sat cc.Contrast=con cc.Brightness=bri+shimmer
		local low=player:GetAttribute("SetLowGfx")==true
		dof.Enabled=not low dof.FarIntensity=0.35+math.min(0.3,sd/400)
		bloom.Enabled=not low
		Lighting.ExposureCompensation=baseExp+exp
		snowPart.CFrame=CFrame.new(p) snow.Rate=low and 0 or (sd>4 and 22 or 8)
		amb.Volume=0.6
		if not was then for _,s in ipairs(SoundService:GetChildren()) do if s:IsA("Sound") and s~=amb and s.Name~="IslandMusic" then s:SetAttribute("BaseVol",s:GetAttribute("BaseVol") or s.Volume) s.Volume*=0.2 end end end
		was=true
	elseif was then
		cc.Enabled=false dof.Enabled=false bloom.Enabled=false snow.Rate=0 amb.Volume=0
		Lighting.ExposureCompensation=baseExp sd=0
		for _,s in ipairs(SoundService:GetChildren()) do if s:IsA("Sound") and s:GetAttribute("BaseVol") and s.Name~="IslandMusic" then s.Volume=s:GetAttribute("BaseVol") end end
		was=false
	end
	local char=player.Character local head=char and char:FindFirstChild("Head")
	if head then
		if not bubbleE or bubbleE.Parent~=head then
			bubbleE=Instance.new("ParticleEmitter") bubbleE.Name="DiveBubbles" bubbleE.Texture="rbxassetid://109857987178165" bubbleE.Rate=0
			bubbleE.Lifetime=NumberRange.new(1.5,2.5) bubbleE.Speed=NumberRange.new(2,4) bubbleE.Acceleration=Vector3.new(0,4,0)
			bubbleE.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.12),NumberSequenceKeypoint.new(1,0.32)}) bubbleE.Transparency=NumberSequence.new(0.2,0.85)
			bubbleE.SpreadAngle=Vector2.new(12,12) bubbleE.EmissionDirection=Enum.NormalId.Top bubbleE.Color=ColorSequence.new(Color3.fromRGB(230,250,255)) bubbleE.Parent=head
		end
		bubbleE.Rate=(head.Position.Y<-0.5 and inWater(head.Position)) and 4 or 0
	end
end)
