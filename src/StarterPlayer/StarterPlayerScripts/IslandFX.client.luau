-- Client-side animation for the fountain pearl, orbit rings and lighthouse lamp
local RunService=game:GetService("RunService")
local Island=workspace:WaitForChild("Island")
local F=Island:WaitForChild("Plaza"):WaitForChild("Fountain")
local pearl=F:WaitForChild("Pearl") local glow=F:WaitForChild("PearlGlow")
local orbits=F:WaitForChild("Orbits")
local core=pearl.Position
local rings={}
for _,m in ipairs(orbits:GetChildren()) do
	local parts={}
	for _,p in ipairs(m:GetChildren()) do parts[p]=CFrame.new(core):ToObjectSpace(p.CFrame) end
	table.insert(rings,parts)
end
local speeds={0.35,-0.25,0.18}
local axes={Vector3.new(0,1,0),Vector3.new(0.3,1,0.2).Unit,Vector3.new(-0.2,1,0.4).Unit}
local lamp=Island:FindFirstChild("Lighthouse") and Island.Lighthouse:FindFirstChild("Lamp")
local lampCF=lamp and lamp.CFrame
local pl=pearl:FindFirstChildOfClass("PointLight")
local t=0
local cam=workspace.CurrentCamera
local moving,where={},{}
RunService.RenderStepped:Connect(function(dt)
	t+=dt
	local eye=cam.CFrame.Position
	if eye.Y<-12 or (eye-core).Magnitude>260 then return end -- too far away to see it turn
	local bob=math.sin(t*1.2)*0.5
	local c=CFrame.new(core+Vector3.new(0,bob,0))
	pearl.CFrame=c glow.CFrame=c
	local singing=F:GetAttribute("Singing")
	local target=singing and 0.55 or 0.82
	glow.Transparency+= (target-glow.Transparency)*math.min(1,dt*2)
	if pl then pl.Brightness=1.6+(singing and 1.4 or 0)+math.sin(t*2)*0.2 end
	local n=0
	for i,parts in ipairs(rings) do
		local rot=CFrame.fromAxisAngle(axes[i],t*speeds[i]*(singing and 3 or 1))
		local at=c*rot
		for p,off in pairs(parts) do n+=1 moving[n]=p where[n]=at*off end
	end
	workspace:BulkMoveTo(moving,where,Enum.BulkMoveMode.FireCFrameChanged)
	if lamp then lamp.CFrame=CFrame.new(lampCF.Position)*CFrame.Angles(0,t*0.6,0) end
end)
