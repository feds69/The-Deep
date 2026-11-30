-- IslandKit: small builders for the expanded island districts (edit-time tool, used from the command bar / MCP).
-- Everything is plain parts in natural materials: weathered wood, canvas, stone, rope, brass. House rule: no seaweed,
-- fire torches, flower bushes or lanterns; never touch Lighting.
local K={}
local M=Enum.Material
local C3=Color3.fromRGB
K.WOOD={C3(122,86,54),C3(108,74,46),C3(136,98,62),C3(96,66,42)}
K.DARK=C3(70,48,30) K.CANVAS=C3(232,220,190) K.RED=C3(168,52,44) K.TEAL=C3(52,128,132) K.STONE=C3(150,146,136) K.BRASS=C3(196,150,72) K.ROPE=C3(196,170,120)
local rng=Random.new(5)
local function jit(c,a) local d=rng:NextNumber(-a,a) return Color3.new(math.clamp(c.R+d,0,1),math.clamp(c.G+d,0,1),math.clamp(c.B+d,0,1)) end
function K.part(parent,size,cf,col,mat,name,shape)
	local p=Instance.new("Part") p.Anchored=true p.Size=size p.CFrame=cf p.Color=col p.Material=mat or M.WoodPlanks
	p.TopSurface=0 p.BottomSurface=0 p.Name=name or "Part" if shape then p.Shape=shape end p.Parent=parent return p
end
local P=K.part
function K.model(parent,name) local m=Instance.new("Model") m.Name=name m.Parent=parent return m end
-- snap a CFrame onto the terrain below it
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
function K.ground(x,z) local r=workspace:Raycast(Vector3.new(x,200,z),Vector3.new(0,-400,0),rp) return r and r.Position.Y or 0 end
function K.at(x,z,yaw,lift) return CFrame.new(x,K.ground(x,z)+(lift or 0),z)*CFrame.Angles(0,math.rad(yaw or 0),0) end
-- level the ground under a footprint (raises/lowers terrain to the centre height)
function K.flatten(x,z,r,mat)
	local y=K.ground(x,z)
	workspace.Terrain:FillCylinder(CFrame.new(x,y-4,z),8,r,mat or M.Grass)
	workspace.Terrain:FillCylinder(CFrame.new(x,y+8.01,z),16,r,M.Air)
	return y
end
-- plank wall between two local points
local function planks(m,cf,w,h,col)
	local n=math.max(1,math.floor(h/1.2))
	for i=0,n-1 do P(m,Vector3.new(w,h/n-0.08,0.6),cf*CFrame.new(0,-h/2+(i+0.5)*h/n,0),jit(col or K.WOOD[rng:NextInteger(1,4)],0.04),M.WoodPlanks,"Plank") end
end
-- hut with plank walls, a door gap, corner posts and a pitched shingle roof
function K.hut(parent,cf,w,d,h,roofCol,name)
	local m=K.model(parent,name or "Hut")
	P(m,Vector3.new(w+1,1,d+1),cf*CFrame.new(0,0.5,0),K.DARK,M.WoodPlanks,"Floor")
	planks(m,cf*CFrame.new(0,1+h/2,-d/2),w,h) -- back
	planks(m,cf*CFrame.new(-w/2,1+h/2,0)*CFrame.Angles(0,math.rad(90),0),d,h)
	planks(m,cf*CFrame.new(w/2,1+h/2,0)*CFrame.Angles(0,math.rad(90),0),d,h)
	local side=(w-4)/2 -- front with a 4-wide door
	planks(m,cf*CFrame.new(-(2+side/2),1+h/2,d/2),side,h) planks(m,cf*CFrame.new(2+side/2,1+h/2,d/2),side,h)
	P(m,Vector3.new(4.4,1,0.8),cf*CFrame.new(0,1+h-0.5,d/2),K.DARK,M.Wood,"Lintel")
	for _,x in ipairs({-w/2,w/2}) do for _,z in ipairs({-d/2,d/2}) do P(m,Vector3.new(1,h+1.5,1),cf*CFrame.new(x,1+(h+1.5)/2,z),K.DARK,M.Wood,"Post") end end
	-- roof: two sloped slabs of shingles
	local rise=d*0.35 local slope=math.atan(rise/(d/2)) local len=math.sqrt((d/2)^2+rise^2)+1.2
	for s=-1,1,2 do
		local base=cf*CFrame.new(0,1+h+rise/2,s*d/4)*CFrame.Angles(s*slope,0,0)
		for i=0,5 do P(m,Vector3.new(w+2.4,0.5,len/6+0.1),base*CFrame.new(0,0.05*(i%2),-s*(-len/2+(i+0.5)*len/6)),jit(roofCol or C3(120,62,46),0.05),M.Slate,"Shingle") end
	end
	P(m,Vector3.new(w+2.6,0.8,0.8),cf*CFrame.new(0,1+h+rise,0),K.DARK,M.Wood,"Ridge")
	-- window boxes
	P(m,Vector3.new(2.6,2,0.3),cf*CFrame.new(w/2+0.35,1+h*0.6,0)*CFrame.Angles(0,math.rad(90),0),C3(40,60,70),M.Glass,"Window").Transparency=0.3
	return m
end
-- market stall: counter, 4 posts, striped canvas awning
function K.stall(parent,cf,w,stripe,name)
	local m=K.model(parent,name or "Stall") local d=5
	P(m,Vector3.new(w,3,2),cf*CFrame.new(0,1.5,d/2-1),K.WOOD[1],M.WoodPlanks,"Counter")
	for _,x in ipairs({-w/2,w/2}) do for _,z in ipairs({-d/2,d/2}) do P(m,Vector3.new(0.6,7,0.6),cf*CFrame.new(x,3.5,z),K.DARK,M.Wood,"Post") end end
	local n=math.floor(w/1.5)
	for i=0,n-1 do P(m,Vector3.new(w/n,0.25,d+1.6),cf*CFrame.new(-w/2+(i+0.5)*w/n,7.2,0)*CFrame.Angles(math.rad(-10),0,0),i%2==0 and (stripe or K.RED) or K.CANVAS,M.Fabric,"Awning") end
	for i=1,3 do P(m,Vector3.new(1.4,1.2,1.4),cf*CFrame.new(-w/2+i*w/4,3.6,d/2-1),jit(K.WOOD[2],0.05),M.WoodPlanks,"Crate") end
	return m
end
function K.barrel(parent,cf) local b=P(parent,Vector3.new(3,2.4,2.4),cf*CFrame.new(0,1.5,0)*CFrame.Angles(0,0,math.rad(90)),jit(K.WOOD[3],0.05),M.Wood,"Barrel",Enum.PartType.Cylinder)
	for _,o in ipairs({-0.9,0.9}) do P(parent,Vector3.new(0.2,2.5,2.5),b.CFrame*CFrame.new(o,0,0),C3(60,60,64),M.Metal,"Hoop",Enum.PartType.Cylinder) end return b end
function K.crates(parent,cf,n)
	for i=1,n do local s=rng:NextNumber(2,3.2) P(parent,Vector3.new(s,s,s),cf*CFrame.new(rng:NextNumber(-3,3),s/2+(i>3 and 3 or 0),rng:NextNumber(-3,3))*CFrame.Angles(0,rng:NextNumber(0,1.5),0),jit(K.WOOD[rng:NextInteger(1,4)],0.04),M.WoodPlanks,"Crate") end
end
-- signpost with an arm per destination: dests={{"Harbour Town",yawDeg},...}
function K.signpost(parent,cf,dests,title)
	local m=K.model(parent,"Signpost_"..(title or ""))
	P(m,Vector3.new(0.8,10,0.8),cf*CFrame.new(0,5,0),K.DARK,M.Wood,"Pole")
	for i,dd in ipairs(dests) do
		local arm=P(m,Vector3.new(7,1.2,0.3),cf*CFrame.new(0,9.4-i*1.5,0)*CFrame.Angles(0,math.rad(dd[2]),0)*CFrame.new(3.4,0,0),jit(K.WOOD[3],0.05),M.WoodPlanks,"Arm")
		for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
			local g=Instance.new("SurfaceGui",arm) g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40 g.LightInfluence=1
			local t=Instance.new("TextLabel",g) t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text=dd[1] t.TextScaled=true t.TextColor3=C3(36,22,12) t.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json")
		end
	end
	return m
end
-- big board with a title (used for district gates and the leaderboard wall)
function K.board(parent,cf,w,h,title,sub)
	local m=K.model(parent,"Board_"..title)
	for _,x in ipairs({-w/2,w/2}) do P(m,Vector3.new(1,h+4,1),cf*CFrame.new(x,(h+4)/2,0),K.DARK,M.Wood,"Post") end
	local b=P(m,Vector3.new(w,h,0.6),cf*CFrame.new(0,h/2+3,0),jit(K.WOOD[1],0.03),M.WoodPlanks,"Face")
	local g=Instance.new("SurfaceGui",b) g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=30 g.LightInfluence=1
	local t=Instance.new("TextLabel",g) t.Size=UDim2.new(1,0,sub and 0.6 or 1,0) t.BackgroundTransparency=1 t.Text=title t.TextScaled=true t.TextColor3=C3(250,232,190) t.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json")
	local s=Instance.new("UIStroke",t) s.Color=C3(30,18,10) s.Thickness=3
	if sub then local u=t:Clone() u.Parent=g u.Position=UDim2.fromScale(0,0.6) u.Size=UDim2.fromScale(1,0.32) u.Text=sub u.FontFace=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold) end
	return m,b,g
end
-- rope fence along a polyline
function K.fence(parent,pts)
	local m=K.model(parent,"Fence")
	for i,p in ipairs(pts) do
		local y=K.ground(p.X,p.Z)
		P(m,Vector3.new(0.7,4,0.7),CFrame.new(p.X,y+2,p.Z),K.DARK,M.Wood,"Post")
		local q=pts[i+1] if q then local a=Vector3.new(p.X,y+3.2,p.Z) local yb=K.ground(q.X,q.Z) local b=Vector3.new(q.X,yb+3.2,q.Z)
			P(m,Vector3.new(0.25,0.25,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),K.ROPE,M.Fabric,"Rope") end
	end
	return m
end
-- dirt path between points (terrain Ground painted into the grass/sand)
function K.path(pts,width)
	local T=workspace.Terrain
	for i=1,#pts-1 do
		local a,b=pts[i],pts[i+1] local n=math.ceil((b-a).Magnitude/4)
		for k=0,n do local p=a:Lerp(b,k/n) local y=K.ground(p.X,p.Z)
			T:FillCylinder(CFrame.new(p.X,y-1.2,p.Z),2.6,width or 5,M.Ground) end
	end
end
-- a beached shipwreck: tilted hull of plank ribs, broken mast, torn sail
function K.wreck(parent,cf,len)
	local m=K.model(parent,"Shipwreck") len=len or 46
	local tilt=cf*CFrame.Angles(0,0,math.rad(14))
	for i=0,math.floor(len/2) do
		local z=-len/2+i*2 local t=i/(len/2) local w=10*math.sin(math.pi*math.clamp(t*0.9+0.08,0,1))+3
		if not (i>8 and i<12) then -- a smashed gap in the hull
			for s=-1,1,2 do P(m,Vector3.new(0.8,8,2.1),tilt*CFrame.new(s*w/2,4,z)*CFrame.Angles(0,0,math.rad(-s*12)),jit(K.WOOD[2],0.05),M.WoodPlanks,"Hull") end
		end
		P(m,Vector3.new(w,0.8,2.1),tilt*CFrame.new(0,0.6,z),jit(K.DARK,0.03),M.WoodPlanks,"Keel")
	end
	P(m,Vector3.new(14,0.6,len*0.55),tilt*CFrame.new(0,6.5,len*0.1),jit(K.WOOD[1],0.04),M.WoodPlanks,"Deck")
	local mast=P(m,Vector3.new(1.4,18,1.4),tilt*CFrame.new(0,15,0)*CFrame.Angles(math.rad(8),0,0),K.DARK,M.Wood,"Mast")
	P(m,Vector3.new(1.2,9,1.2),tilt*CFrame.new(5,3,len*0.3)*CFrame.Angles(0,0,math.rad(70)),K.DARK,M.Wood,"BrokenMast")
	local sail=P(m,Vector3.new(10,8,0.2),mast.CFrame*CFrame.new(0,3,0.9)*CFrame.Angles(0,0,math.rad(-6)),C3(214,200,170),M.Fabric,"Sail") sail.Transparency=0.05
	P(m,Vector3.new(6,4,0.2),mast.CFrame*CFrame.new(1,-4.5,0.9),C3(200,186,156),M.Fabric,"SailTorn")
	return m
end
-- glass breeding tank with a soft bioluminescent glow
function K.tank(parent,cf,r,h,glow)
	local m=K.model(parent,"BreedingTank")
	P(m,Vector3.new(1,r*2+1,r*2+1),cf*CFrame.new(0,0.5,0)*CFrame.Angles(0,0,math.rad(90)),K.BRASS,M.Metal,"Base",Enum.PartType.Cylinder)
	local g=P(m,Vector3.new(h,r*2,r*2),cf*CFrame.new(0,1+h/2,0)*CFrame.Angles(0,0,math.rad(90)),C3(120,200,210),M.Glass,"Glass",Enum.PartType.Cylinder) g.Transparency=0.6
	local w=P(m,Vector3.new(h*0.8,r*1.8,r*1.8),cf*CFrame.new(0,1+h*0.42,0)*CFrame.Angles(0,0,math.rad(90)),glow or C3(77,234,255),M.Neon,"Water",Enum.PartType.Cylinder) w.Transparency=0.82 w.CanCollide=false
	P(m,Vector3.new(1,r*2+1,r*2+1),cf*CFrame.new(0,1.5+h,0)*CFrame.Angles(0,0,math.rad(90)),K.BRASS,M.Metal,"Cap",Enum.PartType.Cylinder)
	local l=Instance.new("PointLight",w) l.Color=glow or C3(77,234,255) l.Range=14 l.Brightness=1.2
	return m
end
return K
