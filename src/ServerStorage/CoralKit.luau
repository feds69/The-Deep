local K={}
local M=Enum.Material
local V=Vector3.new
K.palette={
	pink={Color3.fromRGB(255,128,150),Color3.fromRGB(255,170,186)},
	peach={Color3.fromRGB(255,160,110),Color3.fromRGB(255,200,150)},
	lav={Color3.fromRGB(168,128,232),Color3.fromRGB(206,176,250)},
	teal={Color3.fromRGB(48,196,186),Color3.fromRGB(130,236,220)},
	sun={Color3.fromRGB(255,206,84),Color3.fromRGB(255,232,150)},
	mag={Color3.fromRGB(226,84,170),Color3.fromRGB(250,150,210)},
	cream={Color3.fromRGB(240,228,210),Color3.fromRGB(255,246,232)},
}
local function P(par,size,cf,col,shape,mat)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CastShadow=false p.TopSurface=0 p.BottomSurface=0
	p.Size=size p.CFrame=cf p.Color=col p.Material=mat or M.SmoothPlastic if shape then p.Shape=shape end p.Parent=par return p
end
local function cyl(par,a,b,r,col)
	local d=b-a return P(par,V(d.Magnitude,r*2,r*2),CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.rad(90),0),col,Enum.PartType.Cylinder)
end
function K.branch(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="Staghorn"
	local function grow(p,dir,len,r,depth)
		local e=p+dir*len
		cyl(m,p,e,r,pal[1])
		if depth>=3 then P(m,V(r*2.4,r*2.4,r*2.4),CFrame.new(e),pal[2],Enum.PartType.Ball) return end
		for i=1,2 do
			local nd=(dir+V(rng:NextNumber(-0.8,0.8),rng:NextNumber(0.2,0.7),rng:NextNumber(-0.8,0.8))).Unit
			grow(e,nd,len*rng:NextNumber(0.6,0.8),r*0.72,depth+1)
		end
	end
	for i=1,rng:NextInteger(2,3) do
		local d=(V(rng:NextNumber(-0.6,0.6),1,rng:NextNumber(-0.6,0.6))).Unit
		grow(base,d,1.6*scale,0.32*scale,1)
	end
	return m
end
function K.tubes(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="TubeSponge"
	for i=1,rng:NextInteger(3,6) do
		local off=V(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1))*scale
		local h=rng:NextNumber(1.6,4.2)*scale local r=rng:NextNumber(0.35,0.6)*scale
		local tilt=CFrame.Angles(rng:NextNumber(-0.25,0.25),0,rng:NextNumber(-0.25,0.25))
		local cf=CFrame.new(base+off)*tilt
		P(m,V(h,r*2,r*2),cf*CFrame.new(0,h/2,0)*CFrame.Angles(0,0,math.rad(90)),pal[1],Enum.PartType.Cylinder)
		P(m,V(0.15,r*2+0.12,r*2+0.12),cf*CFrame.new(0,h,0)*CFrame.Angles(0,0,math.rad(90)),pal[2],Enum.PartType.Cylinder)
		P(m,V(0.18,r*1.4,r*1.4),cf*CFrame.new(0,h+0.02,0)*CFrame.Angles(0,0,math.rad(90)),Color3.new(pal[1].R*0.35,pal[1].G*0.35,pal[1].B*0.4),Enum.PartType.Cylinder)
	end
	return m
end
function K.brain(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="Brain"
	local r=rng:NextNumber(1.6,2.8)*scale
	P(m,V(r*2,r*1.25,r*2),CFrame.new(base+V(0,r*0.35,0)),pal[1],Enum.PartType.Ball,M.Pebble)
	for i=1,4 do local a=i/4*math.pi*2
		P(m,V(r*0.5,r*0.32,r*0.5),CFrame.new(base+V(math.cos(a)*r*0.82,r*0.08,math.sin(a)*r*0.82)),pal[2],Enum.PartType.Ball,M.Pebble) end
	return m
end
function K.fan(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="SeaFan"
	local yaw=CFrame.Angles(0,rng:NextNumber(0,6.28),0)
	local h=rng:NextNumber(3.5,6)*scale
	local stem=base+V(0,0.8*scale,0)
	cyl(m,base,stem,0.2*scale,pal[1])
	for i=0,6 do local a=math.rad(-66+i*22)
		local d=(yaw*CFrame.Angles(0,0,a)).UpVector
		local mid=stem+d*h*0.55
		cyl(m,stem,mid,0.11*scale,pal[1])
		for j=-1,1,2 do local d2=(yaw*CFrame.Angles(0,0,a+j*0.18)).UpVector cyl(m,mid,mid+d2*h*0.45,0.08*scale,pal[2]) end
	end
	-- webbing (thin translucent sheet)
	local w=P(m,V(h*1.7,h,0.05),CFrame.new(stem)*yaw*CFrame.new(0,h*0.5,0),pal[2],nil,M.SmoothPlastic) w.Transparency=0.55
	return m
end
function K.anemone(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="Anemone"
	local r=rng:NextNumber(0.9,1.4)*scale
	P(m,V(0.8*scale,r*2,r*2),CFrame.new(base+V(0,0.4*scale,0))*CFrame.Angles(0,0,math.rad(90)),pal[1],Enum.PartType.Cylinder)
	for i=1,12 do local a=rng:NextNumber(0,6.28) local rr=rng:NextNumber(0,r)
		local root=base+V(math.cos(a)*rr,0.8*scale,math.sin(a)*rr)
		local tip=root+V(math.cos(a)*rr*0.6,rng:NextNumber(1.2,2)*scale,math.sin(a)*rr*0.6)
		local t=cyl(m,root,tip,0.09*scale,pal[2]) t.Name="Tentacle"
		P(m,V(0.24,0.24,0.24)*scale,CFrame.new(tip),pal[1],Enum.PartType.Ball,M.Neon).Transparency=0.2
	end
	m:SetAttribute("Sway",true)
	return m
end
function K.table(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="TableCoral"
	local h=rng:NextNumber(1,2)*scale local r=rng:NextNumber(2,3.5)*scale
	cyl(m,base,base+V(0,h,0),0.4*scale,pal[1])
	local top=base+V(0,h,0)
	P(m,V(0.35,r*2,r*2),CFrame.new(top)*CFrame.Angles(rng:NextNumber(-0.1,0.1),0,math.rad(90)+rng:NextNumber(-0.1,0.1)),pal[1],Enum.PartType.Cylinder)
	P(m,V(0.38,r*1.6,r*1.6),CFrame.new(top+V(0,0.03,0))*CFrame.Angles(0,0,math.rad(90)),pal[2],Enum.PartType.Cylinder)
	return m
end
function K.star(par,base,rng,pal,scale)
	local m=Instance.new("Model",par) m.Name="Starfish"
	local yaw=rng:NextNumber(0,6.28)
	for i=0,4 do local a=yaw+i/5*math.pi*2
		P(m,V(0.5*scale,0.2*scale,1.5*scale),CFrame.new(base+V(math.cos(a)*0.65*scale,0.1,math.sin(a)*0.65*scale))*CFrame.Angles(0,-a+math.pi/2,0),pal[1]) end
	P(m,V(0.6,0.25,0.6)*scale,CFrame.new(base+V(0,0.12,0)),pal[2],Enum.PartType.Ball)
	return m
end
return K
