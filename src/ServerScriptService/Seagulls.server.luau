local RunService=game:GetService("RunService")
local gulls=workspace.Island.Seagulls:GetChildren()
table.sort(gulls,function(a,b) return a.Name<b.Name end)
local centers={Vector3.new(10,0,40),Vector3.new(90,0,90),Vector3.new(-60,0,60),Vector3.new(40,0,170),Vector3.new(-20,0,-40)}
local params={}
for i,g in ipairs(gulls) do
	local c=centers[(i-1)%#centers+1]
	local dir=(i%2==0) and 1 or -1
	params[g]={cx=c.X+(i*7)%15, cz=c.Z+(i*11)%15, r=22+(i*13)%40, h=34+(i*9)%26, sp=(0.11+(i%4)*0.03)*dir, ph=i*1.3, flap=1.5+(i%3)*0.4}
end
local t=0
RunService.Heartbeat:Connect(function(dt)
	t+=dt
	for g,p in pairs(params) do
		local a=t*p.sp+p.ph
		local pos=Vector3.new(p.cx+math.cos(a)*p.r, p.h+math.sin(t*p.flap+p.ph)*2.2, p.cz+math.sin(a)*p.r)
		local dir=Vector3.new(-math.sin(a),0,math.cos(a))*math.sign(p.sp)
		local bank=CFrame.Angles(math.sin(t*p.flap*2+p.ph)*0.06,0,math.rad(18)*math.sign(p.sp))
		g:PivotTo(CFrame.lookAt(pos,pos+dir)*bank)
	end
end)
