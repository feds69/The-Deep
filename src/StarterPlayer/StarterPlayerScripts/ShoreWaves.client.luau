-- Gentle waves washing up the beach: foam lines roll in, thin out and fade
local RunService=game:GetService("RunService")
local SF=workspace:WaitForChild("Island"):WaitForChild("Shoreline")
task.wait(1)
local folder=Instance.new("Folder") folder.Name="ShoreFoam" folder.Parent=workspace
local pts={}
for _,v in ipairs(SF:GetChildren()) do table.insert(pts,{i=tonumber(v.Name),p=v.Value,inn=v:FindFirstChild("In").Value}) end
table.sort(pts,function(a,b) return a.i<b.i end)
local segs={}
local WAVES=2
for w=1,WAVES do
	for idx=1,#pts do
		local a=pts[idx] local b=pts[idx%#pts+1]
		if (b.p-a.p).Magnitude<9 then
			local f=Instance.new("Part") f.Anchored=true f.CanCollide=false f.CanQuery=false f.CastShadow=false f.Material=Enum.Material.SmoothPlastic
			f.Color=Color3.fromRGB(250,253,255) f.Transparency=1 f.Size=Vector3.new((b.p-a.p).Magnitude+0.6,0.12,1.4) f.Parent=folder
			local foam=f:Clone() foam.Size=Vector3.new(f.Size.X,0.1,3.2) foam.Color=Color3.fromRGB(220,245,255) foam.Parent=folder
			table.insert(segs,{f=f,foam=foam,a=a,b=b,w=w})
		end
	end
end
local PERIOD=6.5
local t=0
RunService.Heartbeat:Connect(function(dt)
	t+=dt
	for _,s in ipairs(segs) do
		local ph=((t/PERIOD)+(s.w-1)/WAVES+math.sin(s.a.i*0.21)*0.06)%1
		-- 0..0.55 roll in, 0.55..1 slide back & fade
		local inP,alpha
		if ph<0.55 then local u=ph/0.55 inP=(1-(1-u)^2)*5.5 alpha=0.15+0.35*u
		else local u=(ph-0.55)/0.45 inP=5.5-u*3 alpha=0.5+0.5*u end
		local mid=(s.a.p+s.b.p)/2
		local inn=((s.a.inn+s.b.inn)/2).Unit
		local pos=mid-inn*3+inn*inP
		local y=0.12+math.max(0,inP-3)*0.18
		local cf=CFrame.lookAt(Vector3.new(pos.X,y,pos.Z),Vector3.new(pos.X,y,pos.Z)+inn)*CFrame.Angles(0,math.rad(90),0)
		s.f.CFrame=cf s.f.Transparency=alpha
		s.foam.CFrame=cf*CFrame.new(0,-0.02,-1.6) s.foam.Transparency=math.min(1,alpha+0.35)
	end
end)
