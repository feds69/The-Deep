-- Sell shop pearl wall: soft pearl rainbow that drifts slowly, with the odd pearl catching the light.
local RunService=game:GetService("RunService")
local wall=workspace:WaitForChild("Island"):WaitForChild("Shops"):WaitForChild("Shop_Sell"):WaitForChild("PearlWall",30)
if not wall then return end
local pearls={} for _,p in ipairs(wall:GetChildren()) do if p.Name=="Pearl" then pearls[#pearls+1]={p,p:GetAttribute("U") or 0,p:GetAttribute("V") or 0,0} end end
if #pearls==0 then return end
local acc=0
local WHITE=Color3.fromRGB(255,250,240)
RunService.Heartbeat:Connect(function(dt)
	acc+=dt if acc<1/12 then return end acc=0
	local cam=workspace.CurrentCamera if cam and (cam.CFrame.Position-wall:GetPivot().Position).Magnitude>130 then return end
	local t=os.clock()
	if math.random()<0.35 then pearls[math.random(#pearls)][4]=1 end
	for _,e in ipairs(pearls) do
		local c=Color3.fromHSV((0.97+(e[2]+0.5)+(e[3]+0.5)*0.18-t*0.02)%1,0.6,1)
		if e[4]>0 then c=c:Lerp(WHITE,e[4]) e[4]=math.max(0,e[4]-0.1) end
		e[1].Color=c
	end
end)
