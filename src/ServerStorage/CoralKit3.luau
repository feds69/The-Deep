local K={}
local V=Vector3.new local C3=Color3.fromRGB
local SP=Enum.Material.SmoothPlastic local NEON=Enum.Material.Neon local LIME=Enum.Material.Limestone
K.pal={
 rose ={a=C3(196,78,118),b=C3(250,150,176),tip=C3(255,222,230)},
 peach={a=C3(214,104,78), b=C3(250,166,124),tip=C3(255,226,196)},
 sun  ={a=C3(214,150,52), b=C3(250,204,104),tip=C3(255,240,190)},
 mint ={a=C3(28,140,138), b=C3(96,210,190),tip=C3(206,255,238)},
 plum ={a=C3(104,56,150), b=C3(170,110,214),tip=C3(232,204,255)},
 mag  ={a=C3(168,40,120), b=C3(232,98,176),tip=C3(255,200,232)},
 sky  ={a=C3(46,96,190), b=C3(104,164,244),tip=C3(210,232,255)},
 glowc={a=C3(22,56,110), b=C3(36,130,184),tip=C3(110,250,246),glow=true},
 glowv={a=C3(48,24,104), b=C3(124,62,206),tip=C3(222,132,255),glow=true},
 glowp={a=C3(92,24,78), b=C3(204,60,150),tip=C3(255,140,206),glow=true},
}
local function lerp(a,b,t) return a:Lerp(b,math.clamp(t,0,1)) end
local function part(par,size,cf,col,mat,shape)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CastShadow=false p.CanTouch=false
	p.TopSurface=0 p.BottomSurface=0 p.Size=size p.CFrame=cf p.Color=col p.Material=mat or SP
	if shape then p.Shape=shape end p.Parent=par return p
end
local function ball(par,pos,d,col,mat) return part(par,V(d,d,d),CFrame.new(pos),col,mat,Enum.PartType.Ball) end
local function seg(par,a,b,d,col,mat)
	local len=(b-a).Magnitude if len<0.05 then return end
	return part(par,V(len+d*0.15,d,d),CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.rad(90),0),col,mat,Enum.PartType.Cylinder)
end
-- ellipsoid blob oriented by cf
local function blob(par,cf,size,col,mat)
	local p=part(par,size,cf,col,mat) local sm=Instance.new("SpecialMesh",p) sm.MeshType=Enum.MeshType.Sphere return p
end
local function tipMat(pal) return pal.glow and NEON or SP end
local function cone(axis,deg,rng)
	local a=math.rad(rng:NextNumber(0,deg)) local spin=rng:NextNumber(0,math.pi*2)
	local ref=math.abs(axis.Y)<0.9 and V(0,1,0) or V(1,0,0)
	local u=axis:Cross(ref).Unit local w=axis:Cross(u).Unit
	return (axis*math.cos(a)+(u*math.cos(spin)+w*math.sin(spin))*math.sin(a)).Unit
end
local function finish(m,base,kind,pal)
	local root=part(m,V(1,1,1),base,C3(0,0,0)) root.Transparency=1 root.Name="Root" m.PrimaryPart=root
	m:SetAttribute("Kind",kind)
	if pal.glow then local l=Instance.new("PointLight",root) l.Color=pal.tip l.Range=12 l.Brightness=1.2 l.Shadows=false end
	return m
end
local function new(name) local m=Instance.new("Model") m.Name=name return m end
-- bending tapered limb: n sub-segments, direction drifting toward 'pull'
local function limb(m,p,dir,len,d0,d1,c0,c1,rng,pull,bend,mat,jit,nseg)
	local n=nseg or 3 local pts={p}
	for i=1,n do
		dir=(dir+pull*bend).Unit
		dir=cone(dir,jit or 10,rng)
		local q=p+dir*(len/n)
		local t=(i-1)/(n-1)
		seg(m,p,q,d0+(d1-d0)*t,lerp(c0,c1,t),mat)
		if i<n then ball(m,q,d0+(d1-d0)*t,lerp(c0,c1,t),mat) end
		p=q
	end
	return p,dir
end

-- STAGHORN: curving antler branches
function K.staghorn(base,rng,pal,s)
	local m=new("Staghorn") local up=base.UpVector
	local function grow(p,dir,len,d,lvl)
		local e,nd=limb(m,p,dir,len,d,d*0.82,lerp(pal.a,pal.b,lvl/2.6),lerp(pal.a,pal.b,(lvl+1)/2.6),rng,up,0.18,nil,7,(lvl==0) and 3 or 2)
		if lvl>=2 then ball(m,e,d*1.05,pal.tip,tipMat(pal)) return end
		local n=2
		for i=1,n do grow(e,cone((nd+up*0.25).Unit,46,rng),len*rng:NextNumber(0.65,0.82),d*0.74,lvl+1) end
	end
	blob(m,base*CFrame.new(0,0.1*s,0),V(2,0.8,2)*s,pal.a,LIME)
	for i=1,rng:NextInteger(2,3) do grow(base.Position+up*0.2*s,cone(up,40,rng),1.6*s*rng:NextNumber(0.85,1.15),0.5*s,0) end
	return finish(m,base,"Staghorn",pal)
end

-- VASE / TUBE SPONGE: flared, tapered, organic
function K.tubes(base,rng,pal,s)
	local m=new("Tubes") local up=base.UpVector
	blob(m,base*CFrame.new(0,0.1*s,0),V(2.6,0.9,2.6)*s,pal.a,LIME)
	for i=1,rng:NextInteger(3,5) do
		local off=base:VectorToWorldSpace(V(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1))*s)
		local dir=cone(up,22,rng) local h=rng:NextNumber(1.8,3.8)*s local d=rng:NextNumber(0.7,1.0)*s
		local a=base.Position+off
		local mid=a+dir*h*0.5 dir=cone(dir,8,rng) local b=mid+dir*h*0.5
		seg(m,a,mid,d*0.8,pal.a,LIME) ball(m,mid,d*0.86,lerp(pal.a,pal.b,0.5),LIME) seg(m,mid,b,d,lerp(pal.a,pal.b,0.6),LIME)
		local cf=CFrame.lookAt(b,b+dir)*CFrame.Angles(0,math.rad(90),0)
		local lip=part(m,V(0.34*s,d*1.32,d*1.32),cf,pal.b,SP,Enum.PartType.Cylinder)
		part(m,V(0.4*s,d*0.92,d*0.92),cf*CFrame.new(0.03,0,0),lerp(pal.a,C3(8,10,24),0.75),SP,Enum.PartType.Cylinder)
		part(m,V(0.38*s,d*1.12,d*1.12),cf*CFrame.new(0.02,0,0),pal.tip,tipMat(pal),Enum.PartType.Cylinder).Transparency=0.15
		part(m,V(0.42*s,d*0.92,d*0.92),cf*CFrame.new(0.04,0,0),lerp(pal.a,C3(8,10,24),0.75),SP,Enum.PartType.Cylinder)
	end
	return finish(m,base,"Tubes",pal)
end

-- SEA FAN: bent ribs + translucent lace membrane
function K.fan(base,rng,pal,s)
	local m=new("Fan")
	local f=base*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0)*CFrame.Angles(math.rad(rng:NextNumber(-12,12)),0,0)
	local o=f.Position local R=rng:NextNumber(3.6,5)*s
	seg(m,o,o+f.UpVector*0.9*s,0.42*s,pal.a)
	local p0=o+f.UpVector*0.8*s
	local n=8 local tips={}
	for i=1,n do
		local ang=math.rad(-50+(i-1)*(100/(n-1))+rng:NextNumber(-5,5))
		local dir=(f.UpVector*math.cos(ang)+f.RightVector*math.sin(ang)).Unit
		local e=limb(m,p0,dir,R*rng:NextNumber(0.8,1.05),0.22*s,0.14*s,pal.a,pal.b,rng,f.LookVector,0.0,nil,2,2)
		tips[i]=e if pal.glow then ball(m,e,0.24*s,pal.tip,tipMat(pal)) end
	end
	-- membrane
	local mc=p0+f.UpVector*R*0.58
	local mem=blob(m,CFrame.fromMatrix(mc,f.RightVector,f.UpVector),V(R*1.32,R*0.98,0.1*s),pal.b,SP) mem.Transparency=0.55
	for i=1,n-1 do seg(m,tips[i],tips[i+1],0.12*s,lerp(pal.b,pal.tip,0.5)) end
	return finish(m,base,"Fan",pal)
end

-- TABLE CORAL: wavy tabletop on a short trunk
function K.plate(base,rng,pal,s)
	local m=new("Table") local up=base.UpVector
	local top=base.Position+up*1.6*s
	seg(m,base.Position,top,0.9*s,pal.a,LIME) blob(m,base,V(1.8,0.7,1.8)*s,pal.a,LIME)
	local tilt=base*CFrame.new(0,1.6*s,0)*CFrame.Angles(math.rad(rng:NextNumber(-10,10)),rng:NextNumber(0,6.3),math.rad(rng:NextNumber(-10,10)))
	blob(m,tilt,V(3.4,0.45,3.4)*s,lerp(pal.a,pal.b,0.5),LIME)
	for i=1,7 do local a=i/7*math.pi*2+rng:NextNumber(-0.2,0.2) local r=rng:NextNumber(1.6,2.2)*s
		blob(m,tilt*CFrame.new(math.cos(a)*r,rng:NextNumber(-0.1,0.18)*s,math.sin(a)*r)*CFrame.Angles(rng:NextNumber(-0.25,0.25),0,rng:NextNumber(-0.25,0.25)),V(rng:NextNumber(2.2,3),0.36,rng:NextNumber(2.2,3))*s,lerp(pal.b,pal.tip,rng:NextNumber(0.1,0.45)),SP)
	end
	for i=1,10 do local a=rng:NextNumber(0,6.28) local r=rng:NextNumber(0.4,2.4)*s
		ball(m,(tilt*CFrame.new(math.cos(a)*r,0.22*s,math.sin(a)*r)).Position,0.32*s,pal.tip,tipMat(pal)) end
	return finish(m,base,"Table",pal)
end

-- BRAIN CORAL: textured dome with lobes and groove rims
function K.bubble(base,rng,pal,s)
	local m=new("Brain") local up=base.UpVector
	local R=rng:NextNumber(2.6,3.6)*s
	blob(m,base*CFrame.new(0,R*0.2,0),V(R,R*0.7,R),pal.a,LIME)
	for i=1,rng:NextInteger(4,6) do
		local dir=cone(up,62,rng) local d=rng:NextNumber(0.9,1.5)*s
		local p=base.Position+up*R*0.2+dir*R*0.33
		blob(m,CFrame.lookAt(p,p+dir)*CFrame.Angles(math.rad(90),0,0),V(d,d*0.7,d),lerp(pal.a,pal.b,rng:NextNumber(0.3,0.8)),LIME)
	end
	for i=1,3 do local cf=base*CFrame.new(0,R*(0.08+i*0.09),0)*CFrame.Angles(0,0,math.rad(90))
		part(m,V(0.14*s,R*(1.02-i*0.18),R*(1.02-i*0.18)),cf,lerp(pal.b,pal.tip,0.4),tipMat(pal),Enum.PartType.Cylinder) end
	return finish(m,base,"Brain",pal)
end

-- LETTUCE CORAL: ruffled frills
function K.pillar(base,rng,pal,s)
	local m=new("Lettuce") local up=base.UpVector
	blob(m,base,V(2.4,0.8,2.4)*s,pal.a,LIME)
	for i=1,rng:NextInteger(7,10) do
		local a=rng:NextNumber(0,6.28) local r=rng:NextNumber(0,1.1)*s local h=rng:NextNumber(0.5,1.5)*s
		local cf=base*CFrame.new(math.cos(a)*r,h,math.sin(a)*r)*CFrame.Angles(0,a,0)*CFrame.Angles(rng:NextNumber(-0.6,0.6),0,math.rad(rng:NextNumber(60,90)))
		blob(m,cf,V(rng:NextNumber(1.6,2.6)*s,0.16*s,rng:NextNumber(1.2,1.8)*s),lerp(pal.a,pal.b,h/(1.5*s)),SP)
		blob(m,cf*CFrame.new(rng:NextNumber(0.6,1)*s,0,0),V(0.6*s,0.18*s,1.3*s),pal.tip,tipMat(pal))
	end
	return finish(m,base,"Lettuce",pal)
end

-- CRYSTAL CORAL: tapering glowing spires
function K.crystal(base,rng,pal,s)
	local m=new("Crystal") local up=base.UpVector
	blob(m,base,V(2.6,1,2.6)*s,lerp(pal.a,C3(8,8,20),0.45),LIME)
	for i=1,rng:NextInteger(5,7) do
		local dir=cone(up,40,rng) local h=rng:NextNumber(1.8,4.6)*s local w=rng:NextNumber(0.5,0.85)*s
		local p=base.Position+base:VectorToWorldSpace(V(rng:NextNumber(-0.8,0.8),0.1,rng:NextNumber(-0.8,0.8))*s)
		local steps=4
		for k=1,steps do local t0=(k-1)/steps local t1=k/steps
			seg(m,p+dir*h*t0,p+dir*h*t1,w*(1-t0*0.85),lerp(pal.b,pal.tip,t1),NEON) end
	end
	pal=table.clone(pal) pal.glow=true
	return finish(m,base,"Crystal",pal)
end

-- ANEMONE (decor, sways on client)
function K.anemone(base,rng,pal,s)
	local m=new("Anemone") local up=base.UpVector
	seg(m,base.Position,base.Position+up*0.9*s,1.3*s,pal.a,LIME)
	local top=base.Position+up*0.9*s
	for i=1,14 do local a=i/14*6.28+rng:NextNumber(-0.15,0.15)
		local dir=(up*0.8+base:VectorToWorldSpace(V(math.cos(a),0,math.sin(a)))*rng:NextNumber(0.45,0.8)).Unit
		local e=top+dir*rng:NextNumber(1.2,1.8)*s
		seg(m,top,e,0.2*s,pal.b) local t=ball(m,e,0.32*s,pal.tip,tipMat(pal)) t.Name="Tip"
	end
	m:SetAttribute("Sway",true)
	return finish(m,base,"Anemone",pal)
end

function K.star(par,base,rng,col,s)
	local m=new("Starfish") local r=0.9*s
	for i=0,4 do local a=i*math.pi*2/5+rng:NextNumber(-0.1,0.1)
		local dir=base:VectorToWorldSpace(V(math.cos(a),0,math.sin(a)))
		seg(m,base.Position+base.UpVector*0.12,base.Position+base.UpVector*0.1+dir*r,0.32*s,col,LIME)
		ball(m,base.Position+base.UpVector*0.1+dir*r,0.28*s,col,LIME) end
	ball(m,base.Position+base.UpVector*0.1,0.5*s,col,LIME)
	m.Parent=par return m
end
return K
