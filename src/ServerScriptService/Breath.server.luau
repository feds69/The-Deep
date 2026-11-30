local Players=game:GetService("Players")
local C=require(game.ReplicatedStorage:WaitForChild("CoralConfig"))
local T=workspace.Terrain
local function underwater(head)
	local p=head.Position
	local lo=Vector3.new(math.floor(p.X/4)*4,math.floor(p.Y/4)*4,math.floor(p.Z/4)*4)
	local m=T:ReadVoxels(Region3.new(lo,lo+Vector3.new(4,4,4)),4)
	return m[1][1][1]==Enum.Material.Water and p.Y<-0.4
end
local dmgT={}
while true do
	local dt=task.wait(0.1)
	for _,plr in ipairs(Players:GetPlayers()) do
		local char=plr.Character local head=char and char:FindFirstChild("Head") local hum=char and char:FindFirstChildOfClass("Humanoid")
		local max=plr:GetAttribute("MaxBreath") or C.MaxBreath
		
		local b=plr:GetAttribute("Breath") or max
		if head and hum and hum.Health>0 then
			local uw=underwater(head)
			plr:SetAttribute("Underwater",uw)
			if uw then b=math.max(0,b-dt) else b=math.min(max,b+dt*max/2.5) end
			if b<=0 then
				dmgT[plr]=(dmgT[plr] or 0)+dt
				if dmgT[plr]>=0.5 then dmgT[plr]=0 hum:TakeDamage(6) end
			end
		else b=max end
		plr:SetAttribute("Breath",b)
	end
end
