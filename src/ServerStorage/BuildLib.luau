local L={}
local M=Enum.Material
function L.new(base,parent,seed)
	local self={B=base,parent=parent,rng=Random.new(seed or 1)}
	function self.jit(c,a) local d=self.rng:NextNumber(-a,a) return Color3.new(math.clamp(c.R+d,0,1),math.clamp(c.G+d*0.9,0,1),math.clamp(c.B+d*0.7,0,1)) end
	function self.P(sz,off,col,mat,nm,shape)
		local p=Instance.new("Part") p.Anchored=true p.Size=sz p.CFrame=self.B*off p.Color=col p.Material=mat or M.Wood p.TopSurface=0 p.BottomSurface=0 p.Name=nm or "Part"
		if shape then p.Shape=shape end p.Parent=self.parent return p
	end
	local BAM=Color3.fromRGB(196,158,92) local BAMD=Color3.fromRGB(140,104,56)
	function self.bamboo(a,b,r,nm,col)
		local d=b-a local Lg=d.Magnitude local mid=(a+b)/2
		local cf=CFrame.lookAt(mid,b)*CFrame.Angles(0,math.rad(90),0)
		local p=self.P(Vector3.new(Lg,r*2,r*2),cf,self.jit(col or BAM,0.04),M.Wood,nm or "Bamboo",Enum.PartType.Cylinder)
		local s=1.0+self.rng:NextNumber(0,0.6)
		while s<Lg-0.3 do
			local n=self.P(Vector3.new(0.14,r*2+0.08,r*2+0.08),cf*CFrame.new(-Lg/2+s,0,0),BAMD,M.Wood,"Node",Enum.PartType.Cylinder) n.CanCollide=false
			s+=1.7+self.rng:NextNumber(-0.3,0.3)
		end
		return p
	end
	-- shaggy hip thatch roof over rectangle W x D, eave at y, apex rise, overhang
	function self.thatch(W,D,y,rise,over,cols)
		cols=cols or {Color3.fromRGB(196,160,94),Color3.fromRGB(172,134,74),Color3.fromRGB(214,182,118),Color3.fromRGB(148,112,60),Color3.fromRGB(186,152,90)}
		local hw,hd=W/2+over,D/2+over
		local sides={{n=Vector3.new(0,0,-1),len=hw*2,half=hd},{n=Vector3.new(0,0,1),len=hw*2,half=hd},{n=Vector3.new(-1,0,0),len=hd*2,half=hw},{n=Vector3.new(1,0,0),len=hd*2,half=hw}}
		local folder=Instance.new("Model",self.parent) folder.Name="Thatch"
		local function S(sz,cf,col,nm) local p=self.P(sz,cf,col,M.Wood,nm) p.Parent=folder p.CastShadow=true return p end
		for _,s in ipairs(sides) do
			local slope=math.atan(rise/s.half)
			local slen=math.sqrt(rise^2+s.half^2)
			local rows=math.ceil(slen/0.8)
			local yaw=math.atan2(-s.n.X,-s.n.Z)
			for r=0,rows do
				local t=r/rows
				local w=s.len*(1-t*0.97)
				local d=s.half*(1-t)
				local yy=y+rise*t
				local cfSide=CFrame.new(0,yy,0)*CFrame.Angles(0,yaw,0)*CFrame.new(0,0,-d)
				local x=-w/2
				while x<w/2 do
					local sw=self.rng:NextNumber(0.45,0.8)
					local L=self.rng:NextNumber(2.8,3.8)
					local cf=cfSide*CFrame.new(x+sw/2,0.15+self.rng:NextNumber(0,0.1),0)*CFrame.Angles(-(slope+math.rad(self.rng:NextNumber(6,12))),0,math.rad(self.rng:NextNumber(-5,5)))*CFrame.new(0,0,L/2-0.8)
					S(Vector3.new(sw,0.22,L),cf,self.jit(cols[self.rng:NextInteger(1,#cols)],0.02),"Straw")
					x+=sw*0.72
				end
			end
			-- dense ragged fringe
			local x=-s.len/2
			local cfE=CFrame.new(0,y,0)*CFrame.Angles(0,yaw,0)*CFrame.new(0,0,-s.half)
			while x<s.len/2 do
				local hgt=self.rng:NextNumber(1.0,2.6) local sw=self.rng:NextNumber(0.22,0.45)
				S(Vector3.new(sw,hgt,0.16),cfE*CFrame.new(x,0.15-hgt/2,-0.25)*CFrame.Angles(math.rad(self.rng:NextNumber(10,22)),0,math.rad(self.rng:NextNumber(-8,8))),self.jit(cols[self.rng:NextInteger(1,#cols)],0.03),"Fringe").CanCollide=false
				x+=sw*0.6
			end
		end
		S(Vector3.new(1.2,2.2,1.2),CFrame.new(0,y+rise+0.6,0)*CFrame.Angles(0,0,math.rad(4)),cols[4],"Topknot")
		return folder
	end
	-- neon sign letters on a transparent board
	function self.neon(text,off,size,col,font)
		local p=self.P(size,off,Color3.new(),M.SmoothPlastic,"NeonSign") p.Transparency=1 p.CanCollide=false
		for _,face in ipairs({Enum.NormalId.Front}) do
			local sg=Instance.new("SurfaceGui",p) sg.Face=face sg.LightInfluence=0 sg.Brightness=2.5 sg.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud=60
			local t=Instance.new("TextLabel",sg) t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.TextScaled=true t.FontFace=font t.TextColor3=col t.Text=text
			local st=Instance.new("UIStroke",t) st.Color=Color3.new(col.R*0.6,col.G*0.4,col.B*0.4) st.Thickness=3 st.Transparency=0.2
		end
				return p
	end
	return self
end
return L
