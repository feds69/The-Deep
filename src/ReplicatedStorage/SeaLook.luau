-- SeaLook: the sea from above. Colour, glowing shallows, foam rolling in round the whole island, sun glints and a clean horizon.
-- The coastline is baked into the Coast value (re-trace it if the island's shape changes). Client only.
local RunService=game:GetService("RunService") local C3=Color3.fromRGB local DOT="rbxassetid://109857987178165"
local M={}
function M.start()
	local cam=workspace.CurrentCamera 
	-- the water and haze colours themselves are set on Terrain and Lighting.Atmosphere. Phones and Low graphics get less foam.
	local plr=game.Players.LocalPlayer local function light() return plr:GetAttribute("SetLowGfx")==true or game:GetService("UserInputService").TouchEnabled end
	local F=Instance.new("Folder") F.Name="SeaLook" F.Parent=workspace
	local function part(n,sz,cf) local p=Instance.new("Part") p.Name=n p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Size=sz p.CFrame=cf or CFrame.new() p.Parent=F return p end
	local P={} for a,b,c,d in script.Coast.Value:gmatch("([%-%.%d]+),([%-%.%d]+),([%-%.%d]+),([%-%.%d]+)") do P[#P+1]={p=Vector3.new(tonumber(a),0,tonumber(b)),n=Vector3.new(tonumber(c),0,tonumber(d))} end do local Q={} for i=1,#P do local a,b,c,d=P[(i-2)%#P+1],P[i],P[i%#P+1],P[(i+1)%#P+1] Q[#Q+1]=b Q[#Q+1]={p=(b.p+c.p)*0.5625-(a.p+d.p)*0.0625,n=(b.n+c.n).Unit} end P=Q end local n=#P
	for i=1,n do P[i].t=(P[i%n+1].p-P[(i-2)%n+1].p).Unit end
	local function flat(pos,t) return CFrame.fromMatrix(pos,t,Vector3.yAxis:Cross(t),Vector3.yAxis) end -- a beam's width runs along the attachment's Y, so Y must lie flat
	local car=part("Shore",Vector3.one)
	local function beam(a,b,c) local m=Instance.new("Beam") m.Attachment0=a m.Attachment1=b m.FaceCamera=false m.Segments=4 m.LightInfluence=0.35 m.LightEmission=0.1 m.Color=ColorSequence.new(c) m.Parent=car return m end
	-- glowing shallows: soft spots painted on one flat sheet
	local UA=require(game.ReplicatedStorage:WaitForChild("UIAssets")) local gr=UA.Rect.glow local sheet=part("Shallows",Vector3.new(1000,0.05,1000),CFrame.new(0,0.5,-216)) -- above the tallest waves (WaterWaveSize 0.2), or their dark tops show through in rows
	 local sg=Instance.new("SurfaceGui") sg.Face=Enum.NormalId.Top sg.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud=1 sg.LightInfluence=0 sg.MaxDistance=5000 sg.Parent=sheet
	for _,q in {{10,170,34,C3(44,204,226),0.62},{7,100,14,C3(84,234,226),0.55},{4,46,3,C3(170,255,236),0.55}} do for i=1,n,q[1] do local c=P[i].p-P[i].n*q[3] local lp=sheet.CFrame:PointToObjectSpace(c) local g=Instance.new("ImageLabel") g.BackgroundTransparency=1 g.Image=UA.UI g.ImageRectOffset=gr[1] g.ImageRectSize=gr[2] g.ImageColor3=q[4] g.ImageTransparency=q[5] g.AnchorPoint=Vector2.new(0.5,0.5) g.Size=UDim2.fromOffset(q[2],q[2]) g.Position=UDim2.fromScale(lp.X/1000+0.5,lp.Z/1000+0.5) g.Parent=sg end end
	-- foam: each wave is a bright uneven edge, a softer halo round it and a thin wash trailing behind
	local W={} for wi,w0 in {1.5,1.1,0.8} do local w={at={},back={},b={},al={},wd={},w=w0} for i=1,n do w.at[i]=Instance.new("Attachment",car) w.back[i]=Instance.new("Attachment",car) end
		for i=1,n do local j=i%n+1 local core=beam(w.at[i],w.at[j],C3(252,255,255)) local l1=beam(w.at[i],w.at[j],C3(255,255,255)) local lace=beam(w.back[i],w.back[j],C3(236,252,255)) w.b[i]={core,l1,lace} w.al[i]=1 w.wd[i]=1 end W[wi]=w end
	local R=260 local on,see,close={},{},{} local turn=0 local function foam(t) turn=turn%3+1 local c=cam.CFrame.Position local lite=light() R=lite and 130 or 260+math.clamp(c.Y-30,0,100)*3
		local look=cam.CFrame.LookVector
		for i=1,n do local d=P[i].p-c on[i]=(d*Vector3.new(1,0,1)).Magnitude<R see[i]=on[i] and d:Dot(look)>-25 close[i]=d.Magnitude<150 end -- foam behind your back rests until you turn round
		local wi,w=turn,W[turn] do for i=1,n do if see[i] or see[i%n+1] or see[(i-2)%n+1] then local q=P[i] local nz=math.noise(i*0.21,t*0.12+wi*7) local fine=math.noise(i*0.47,t*0.25+wi*3,4.2) local ph=(t/9+(wi-1)/3+math.sin(i*0.045)*0.1)%1 local s,al
			if wi==1 then s=0.5+math.sin(t*0.7+i*0.035)*0.9+nz*2.2 al=0 else s=-17+ph*17.5+nz*3.4 al=ph<0.3 and 1-ph/0.3 or ph>0.82 and (ph-0.82)/0.18 or 0 end
			local y=0.62+math.max(0,s)*0.12 local p,b=q.p+q.n*s,q.p+q.n*(s-2.1-nz*2+fine*1.5) w.at[i].CFrame=flat(Vector3.new(p.X,y,p.Z),q.t) w.back[i].CFrame=flat(Vector3.new(b.X,y-0.05,b.Z),q.t) w.al[i]=al w.wd[i]=math.max(0.04,w.w*(0.95+nz*1.2+fine*2.1)) end end
			for i,bs in w.b do local j=i%n+1 local v=on[i] and on[j] and (w.al[i]<0.98 or w.al[j]<0.98) for k,b in ipairs(bs) do local v=v and (k==1 or not lite and close[i]) if b.Enabled~=v then b.Enabled=v end if v and (see[i] or see[j]) then local d=(w.at[j].Position-w.at[i].Position).Magnitude/3 b.CurveSize0=d b.CurveSize1=d local m=k==1 and 0.85 or k==2 and 1.7 or 3.4 b.Width0=w.wd[i]*m b.Width1=w.wd[j]*m local tr=k==1 and 0.06 or k==2 and 0.62 or 0.86 b.Transparency=NumberSequence.new(1-(1-tr)*(1-w.al[i]),1-(1-tr)*(1-w.al[j])) end end end end end
	-- sun glints round the camera (hidden under the sand wherever there is land)
	local gl=part("Glints",Vector3.new(260,0.1,260)) local e=Instance.new("ParticleEmitter") e.Texture=DOT e.Rate=110 e.Lifetime=NumberRange.new(0.4,1) e.Speed=NumberRange.new(0) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.5,0.26,0.12),NumberSequenceKeypoint.new(1,0)}) e.LightEmission=1 e.LightInfluence=0 e.Color=ColorSequence.new(C3(255,252,232)) e.Transparency=NumberSequence.new(0.1) e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume e.Parent=gl
	-- horizon: carries the sea on to eye level, where the terrain water stops being drawn
	local N=36 local B={} for i=1,N do local p=part("Band",Vector3.new(10,10,0.05)) local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.CanvasSize=Vector2.new(64,256) g.LightInfluence=0 g.MaxDistance=5000 g.Parent=p local f=Instance.new("Frame") f.Size=UDim2.fromScale(1,1) f.BorderSizePixel=0 f.BackgroundColor3=Color3.new(1,1,1) f.Parent=g local u=Instance.new("UIGradient") u.Rotation=90 u.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C3(104,172,226)),ColorSequenceKeypoint.new(0.12,C3(84,162,224)),ColorSequenceKeypoint.new(1,C3(72,168,226))}) u.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),NumberSequenceKeypoint.new(0.05,0),NumberSequenceKeypoint.new(0.3,0),NumberSequenceKeypoint.new(1,1)}) u.Parent=f B[i]={p=p,g=g} end
	local acc,shown,wasFilm=0,nil,nil
	M.conn=RunService.RenderStepped:Connect(function(dt) local c=cam.CFrame.Position local h=c.Y local arena=math.abs(c.X)>1500 local film=c.X<-1500 if film~=wasFilm then wasFilm=film workspace.Terrain.WaterTransparency=film and 0.7 or 0.95 end -- cloudier in the opening film, so the rising island's rough underside stays hidden
		local v=h>1.2 and h<46 and not arena and plr:GetAttribute("IntroDone")==true if v~=shown then shown=v for _,q in B do q.g.Enabled=v end end
		if v then for i,q in B do local a=i/N*math.pi*2 local d=Vector3.new(math.sin(a),0,math.cos(a)) local r=400 local dx,dz=d.X/400,d.Z/390 local ox,oz=c.X/400,(c.Z+216)/390 local aa=dx*dx+dz*dz local bb=ox*dx+oz*dz local disc=bb*bb-aa*(ox*ox+oz*oz-1) if disc>0 then local ex=(-bb+math.sqrt(disc))/aa if ex>r then r=ex+25 end end
			local lo=math.max(r>430 and 0.4 or h*(1-r/440),0.4) q.p.Size=Vector3.new(2*r*math.tan(math.pi/N)+0.05,math.max(h-lo,0.2),0.05) local pos=Vector3.new(c.X,(h+lo)/2,c.Z)+d*r q.p.CFrame=CFrame.lookAt(pos,pos-d) end end
		e.Enabled=h>0.5 and not arena and plr:GetAttribute("SetLowGfx")~=true gl.CFrame=CFrame.new(c.X+cam.CFrame.LookVector.X*90,0.72,c.Z+cam.CFrame.LookVector.Z*90)
		acc+=dt if acc>1/50 and h>-1 and not arena then acc=0 local a=os.clock() foam(a) M.cost=os.clock()-a end end)
	return F
end
return M
