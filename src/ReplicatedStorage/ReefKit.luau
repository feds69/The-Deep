-- ReefKit: the look of every menu (v3, live since 24 Dec). Near-black panels, real reef scenes, colour only where it matters.
-- Items are the real models from GearModels and CoralTemplates, so a redesigned model shows up here by itself.
-- Make a window with K.win(id, guiName, title, head, w, h, build). Open it with K.open(id).
local RS=game:GetService("ReplicatedStorage")
local D=require(RS:WaitForChild("DeepUI")) local A=require(RS:WaitForChild("UIAssets"))
local K={} local new,C3=D.new,Color3.fromRGB
K.new=new K.D=D
local MO="rbxasset://fonts/families/Montserrat.json"
K.H=Font.new(MO,Enum.FontWeight.Heavy) K.F=Font.new(MO,Enum.FontWeight.Bold) K.L=Font.new(MO,Enum.FontWeight.SemiBold)
K.INK=C3(8,10,20) K.PANEL=C3(15,18,33) K.WELL=C3(6,8,17) K.WHITE=Color3.new(1,1,1) K.SOFT=C3(168,178,204) K.LINE=C3(58,66,102) K.GOLD=C3(255,200,72) K.GREEN=C3(82,204,112)
-- text colour, card top, card bottom
K.RAR={Common={C3(202,212,228),C3(92,104,128),C3(26,31,46)},Uncommon={C3(112,232,138),C3(30,122,72),C3(8,36,28)},Rare={C3(96,182,255),C3(28,92,178),C3(9,24,62)},
	Epic={C3(192,136,255),C3(98,50,184),C3(29,14,66)},Legendary={C3(255,196,72),C3(184,102,18),C3(54,24,8)},Mythic={C3(255,112,164),C3(182,34,92),C3(56,8,34)}}
K.HEAD={violet={C3(112,78,228),C3(54,36,132)},sea={C3(104,70,176),C3(66,40,128)},coral={C3(222,84,92),C3(116,30,70)},gold={C3(222,150,36),C3(128,72,18)},teal={C3(24,158,158),C3(8,86,96)},blue={C3(48,112,206),C3(20,52,124)},pink={C3(214,58,122),C3(110,18,70)},slate={C3(74,88,128),C3(34,42,72)}}
K.HEAD.copper={C3(206,118,66),C3(104,50,32)} K.HEAD.green={C3(58,156,98),C3(18,78,56)}
-- ---------- screen sizes
-- the size of the player's screen. For testing (Studio only) set these ReplicatedStorage attributes: TestView (Vector2, screen size), TestTouch (true),
-- TestBar (Vector2: where Roblox's own top buttons end, and how tall their bar is). Everything then lays itself out for that screen.
local STUDIO=game:GetService("RunService"):IsStudio()
local function test(n) return STUDIO and RS:GetAttribute(n) or nil end
function K.view() return test("TestView") or workspace.CurrentCamera.ViewportSize end
function K.isPhone() return K.view().Y<500 end
function K.isTouch() local U=game:GetService("UserInputService") return test("TestTouch")==true or U.TouchEnabled and not U.MouseEnabled end
-- where the HUD may start: x after Roblox's own buttons, height of their bar (pixels)
function K.topbar() local t=test("TestBar") if t then return t.X,t.Y end local G=game:GetService("GuiService") local ok,r=pcall(function() return G.TopbarInset end) if ok and r and r.Height>0 then return r.Min.X,r.Height end return 180,G:GetGuiInset().Y end
-- tablets: the first free height below the level, in the units of a layer
function K.below() local _,bar=K.topbar() local v=K.view() return math.max(62,(bar+4)/math.clamp(math.min(v.X/1500,v.Y/790),0.6,1.25))+72 end
function K.onView(f) workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(f) RS:GetAttributeChangedSignal("TestView"):Connect(f) f() end
-- a full-screen layer. Everything on the HUD sits in one of these, so all of it is the same size on every screen
function K.layer(gui)
	local root=new("Frame",gui,{Name="Root",BackgroundTransparency=1}) local sc=new("UIScale",root)
	K.onView(function() local v=K.view() local k=math.clamp(math.min(v.X/1500,v.Y/790),0.6,1.25) sc.Scale=k root.Size=UDim2.fromOffset(v.X/k,v.Y/k) end)
	return root,sc
end
function K.corner(o,r) return new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
function K.grad(o,a,b,rot) o.BackgroundColor3=K.WHITE return new("UIGradient",o,{Rotation=rot or 90,Color=ColorSequence.new(a,b)}) end
function K.fade(o,a,b,rot) return new("UIGradient",o,{Rotation=rot or 90,Transparency=NumberSequence.new(a,b)}) end
-- outline that catches light at the top
function K.edge(o,c,t,low) local s=new("UIStroke",o,{Color=K.WHITE,Thickness=t or 1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) new("UIGradient",s,{Rotation=90,Color=ColorSequence.new(c:Lerp(K.WHITE,0.35),c),Transparency=NumberSequence.new(0,low or 0.5)}) return s end
function K.box(p,c,r,props) local f=new("Frame",nil,{BackgroundColor3=c,BorderSizePixel=0}) for k,v in props or {} do f[k]=v end if r>0 then K.corner(f,r) end f.Parent=p return f end
function K.text(p,s,size,c,props,font)
	local t=new("TextLabel",nil,{BackgroundTransparency=1,Text=s,TextSize=size,TextColor3=c or K.WHITE,FontFace=font or K.F,TextXAlignment=Enum.TextXAlignment.Left}) for k,v in props or {} do t[k]=v end
	new("UIStroke",t,{Color=K.INK,Thickness=size>=26 and 2.6 or size>=16 and 1.8 or 1.3,Transparency=0.08,LineJoinMode=Enum.LineJoinMode.Round}) t.Parent=p
	if size<24 and K.isPhone() then -- phones: small text grows as far as its box allows
		local function fit() while t.TextSize>size and not t.TextFits do t.TextSize-=1 end end
		t.TextSize=math.ceil(size*1.4) task.defer(fit) t:GetPropertyChangedSignal("Text"):Connect(function() t.TextSize=math.ceil(size*1.4) fit() end)
	end
	return t
end
function K.sprite(p,w,c,tr,props) local r=A.Rect[w] local i=new("ImageLabel",nil,{BackgroundTransparency=1,Image=A.UI,ImageRectOffset=r[1],ImageRectSize=r[2],ImageColor3=c,ImageTransparency=tr,AnchorPoint=Vector2.new(0.5,0.5)}) for k,v in props or {} do i[k]=v end i.Parent=p return i end
-- one item, tightly framed, lit from the upper left
function K.item(p,src,yaw,props,tilt,zoom,soft)
	local v=new("ViewportFrame",nil,{BackgroundTransparency=1,Ambient=C3(150,154,170),LightColor=C3(255,250,238),LightDirection=Vector3.new(0.6,-0.9,-0.7)}) for k,x in props or {} do v[k]=x end
	if src then local m=src:Clone() for _,d in m:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Highlight") or d:IsA("Light") then d:Destroy() end end m.Parent=v
		local base for _,d in m:GetDescendants() do if d:IsA("BasePart") and d.Material~=Enum.Material.Neon and (not base or d.Size.Magnitude>base.Size.Magnitude) then base=d end end
		for _,d in m:GetDescendants() do if d:IsA("BasePart") then local h,sa,va=d.Color:ToHSV() if va>0.9 and sa<0.25 and base and soft then d.Material=Enum.Material.SmoothPlastic d.Color=base.Color:Lerp(Color3.fromRGB(255,240,226),0.62) end end end
		local cf=m:GetBoundingBox() m:PivotTo(CFrame.Angles(0,0,math.rad(tilt or 0))*CFrame.Angles(0,math.rad(yaw or 0),0)*CFrame.new(-cf.Position)*m:GetPivot())
		local x0,x1,y0,y1,z1=math.huge,-math.huge,math.huge,-math.huge,-math.huge
		for _,d in m:GetDescendants() do if d:IsA("BasePart") and d.Transparency<1 then local s,c=d.Size/2,d.CFrame
			local ex=math.abs(c.RightVector.X)*s.X+math.abs(c.UpVector.X)*s.Y+math.abs(c.LookVector.X)*s.Z local ey=math.abs(c.RightVector.Y)*s.X+math.abs(c.UpVector.Y)*s.Y+math.abs(c.LookVector.Y)*s.Z local ez=math.abs(c.RightVector.Z)*s.X+math.abs(c.UpVector.Z)*s.Y+math.abs(c.LookVector.Z)*s.Z
			x0=math.min(x0,c.X-ex) x1=math.max(x1,c.X+ex) y0=math.min(y0,c.Y-ey) y1=math.max(y1,c.Y+ey) z1=math.max(z1,c.Z+ez) end end
		local ctr=Vector3.new((x0+x1)/2,(y0+y1)/2,0) local r=math.max(x1-x0,y1-y0)/2 local d=(r/math.tan(math.rad(12)))/(zoom or 1)+z1*0.6
		local cam=new("Camera",v,{FieldOfView=24}) cam.CFrame=CFrame.lookAt(ctr+Vector3.new(0,0.2,1).Unit*d,ctr) v.CurrentCamera=cam
		-- parts near the camera look bigger: step back when one of them would be cut off at the top or bottom
		local U,most=cam.CFrame.UpVector,0 for _,x in m:GetDescendants() do if x:IsA("BasePart") and x.Transparency<1 then local q,c,s=cam.CFrame:PointToObjectSpace(x.Position),x.CFrame,x.Size/2 most=math.max(most,(math.abs(q.Y)+Vector3.new(c.RightVector:Dot(U)*s.X,c.UpVector:Dot(U)*s.Y,c.LookVector:Dot(U)*s.Z).Magnitude+r*0.075/(zoom or 1))/-q.Z) end end
		most/=math.tan(math.rad(12)) if most>0.99 then cam.CFrame=CFrame.lookAt(ctr+Vector3.new(0,0.2,1).Unit*d*most/0.97,ctr) end
		local depth=0 for _,d in m:GetDescendants() do if d:IsA("BasePart") then depth=math.max(depth,(d.Position-ctr).Magnitude+d.Size.Magnitude/2) end end
		local eye=cam.CFrame.Position local dist=(ctr-eye).Magnitude local k=1+depth*2.2/dist local w=r*0.075/(zoom or 1)
		local hull=new("Folder",v,{Name="Outline"}) for _,d in m:GetDescendants() do if d:IsA("BasePart") and d.Transparency<1 then local h=d:Clone() for _,x in h:GetChildren() do if not x:IsA("SpecialMesh") then x:Destroy() end end
			if h:IsA("MeshPart") then h.TextureID="" end h.Material=Enum.Material.SmoothPlastic h.Color=Color3.fromRGB(5,8,18) h.Reflectance=0 h.Size=(d.Size+Vector3.one*w*2)*k h.CFrame=d.CFrame.Rotation+eye+(d.Position-eye)*k h.Parent=hull end end
	end
	v.Parent=p return v
end
function K.coral(p,id,props,zoom) local T=RS.CoralTemplates return K.item(p,T:FindFirstChild(id) or T:FindFirstChild(id.."_1"),25,props,0,zoom,true) end
function K.gear(p,id,props,zoom,tilt) local g=D.GEAR[id] return K.item(p,g and RS.GearModels:FindFirstChild(g[1]),g and -g[2] or 0,props,tilt or 0,zoom) end
-- a coral pet: the creature with its coral on its back
function K.pet(p,id,props,zoom) return K.item(p,require(RS:WaitForChild("PetKit")).build(id),208,props,0,zoom or 0.94) end
-- a rank's badge (RankConfig)
function K.badge(p,rank,props,zoom) return K.item(p,RS:WaitForChild("RankBadges"):FindFirstChild(rank),180,props,0,zoom or 0.94) end
-- a round picture of a player
function K.head(p,uid,props)
	local f=K.box(p,K.WHITE,99,props) K.grad(f,C3(58,74,128),C3(24,30,60)) K.edge(f,K.WHITE,1.5,0.4)
	local i=new("ImageLabel",f,{BackgroundTransparency=1,Image="rbxthumb://type=AvatarHeadShot&id="..uid.."&w=100&h=100",Size=UDim2.fromScale(1,1),ZIndex=f.ZIndex+1}) K.corner(i,99) return f
end
-- reef scenes. far haze, sky top, sky bottom, rock, light
K.SEA={{C3(120,214,222),C3(98,208,222),C3(18,110,146),C3(120,128,116),C3(255,246,214)},{C3(60,140,186),C3(48,132,186),C3(12,48,98),C3(74,92,112),C3(196,232,255)},
	{C3(32,72,140),C3(30,72,150),C3(7,16,52),C3(42,54,92),C3(150,190,255)},{C3(78,48,150),C3(74,44,156),C3(16,9,46),C3(54,40,96),C3(206,160,255)},{C3(58,34,62),C3(56,30,60),C3(9,6,18),C3(48,38,54),C3(255,186,120)}}
local GROW={{"reef_common","pebble_brain","sand_finger","puffball_tubes"},{"pink_lace","butter_staghorn","mint_bubble","reef_uncommon"},{"tidepipe_organ","plum_feather","ember_fan","reef_rare"},{"velvet_crown","kraken_spire","glowvein_lattice","reef_epic"},{"wisp_tubes","abyss_bloom","starlit_crown","reef_legendary"}}
function K.scene(p,i,props,o)
	o=o or {} local s=K.SEA[i] local rnd=Random.new(i*17+(o.seed or 0))
	local f=K.box(p,K.WHITE,o.r or 8,props) f.ClipsDescendants=true K.grad(f,s[2],s[3])
	K.sprite(f,"glow",s[5],0.45,{Position=UDim2.fromScale(0.62,-0.05),Size=UDim2.fromScale(0.9,1.3)})
	local v=new("ViewportFrame",f,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Ambient=s[1]:Lerp(C3(70,78,100),0.45),LightColor=s[5],LightDirection=Vector3.new(0.35,-1,-0.35),ZIndex=2}) K.corner(v,o.r or 8)
	local S=RS.ReefKit.Scenery
	local function rock(kind,x,y,z,h,haze,ry) local q=S[kind]:Clone() local k=h/q.Size.Y q.Size*=k q.Material=Enum.Material.SmoothPlastic q.Color=s[4]:Lerp(s[1]:Lerp(s[3],0.35),haze) q.CFrame=CFrame.new(x,y+h/2-0.6,z)*CFrame.Angles(0,ry or rnd:NextNumber(0,6),0) q.Parent=v return q end
	local fl=new("Part",v,{Shape=Enum.PartType.Ball,Size=Vector3.new(150,150,150),Color=s[4]:Lerp(s[3],0.25),Material=Enum.Material.SmoothPlastic,Anchored=true}) fl.CFrame=CFrame.new(0,-75,-6)
	rock("spire",-17,-4,-44,26,0.86) rock("spire",11,-4,-50,34,0.92) rock("spire",26,-4,-38,22,0.8)
	if i>=3 then rock("arch",i==5 and 3 or -5,-1,-26,17,0.72,0.35) rock("column",9,-1,-24,13,0.74) end
	rock("rock",-13,0,-9,8,0.35) rock("rock",13,0,-10,9.5,0.4) rock("rock",-5,-0.3,-13,4.5,0.5) rock("rock",6,-0.3,-8,3,0.3) rock("rock",-9,-0.2,-1,2.6,0.1) rock("rock",10.5,-0.2,1,2.4,0.1)
	local g=GROW[i] local spots={{-10.5,-5,1.15,1},{-6.2,-3,0.95,2},{-1.8,-7,1.1,3},{3.2,-5,1,2},{7.4,-3.5,1.15,4},{12,-4,1.1,1},{15.5,-6,1.2,3},{-15,-6,1.2,4}}
	for _,q in spots do local t=RS.CoralTemplates:FindFirstChild(g[q[4]]) if t then local c=t:Clone() for _,d in c:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") then d:Destroy() end end local _,sz=c:GetBoundingBox() c:ScaleTo(c:GetScale()*4.2*q[3]/sz.Y) c.Parent=v local cf,z2=c:GetBoundingBox() local yy=-75+math.sqrt(75^2-q[1]^2-(q[2]+6)^2) c:PivotTo(CFrame.new(q[1],yy+z2.Y/2-0.25,q[2])*CFrame.Angles(0,rnd:NextNumber(0,6),0)*(cf:Inverse()*c:GetPivot())) end end
	local cam=new("Camera",v,{FieldOfView=36}) cam.CFrame=CFrame.lookAt(Vector3.new(0,o.cy or 3.4,o.cz or 17),Vector3.new(0,o.ly or 3.6,-8)) v.CurrentCamera=cam
	for k=1,3 do K.sprite(f,"shaft",s[5],0.72+k*0.05,{Position=UDim2.fromScale(0.2+k*0.23,0.35),Size=UDim2.fromScale(0.34,1.5),Rotation=14,ZIndex=3}) end
	for _=1,o.dust or 10 do K.box(f,s[5],3,{Position=UDim2.fromScale(rnd:NextNumber(),rnd:NextNumber(0.05,0.8)),Size=UDim2.fromOffset(2,2),BackgroundTransparency=rnd:NextNumber(0.3,0.75),ZIndex=3}) end
	local d=K.box(f,K.INK,o.r or 8,{Size=UDim2.fromScale(1,1),ZIndex=4}) K.fade(d,o.top or 1,o.bottom or 0.2) return f
end
function K.tag(p,s,c,props,tc) local t=K.box(p,K.INK,6,{AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,24),BackgroundTransparency=0.25}) for k,v in props or {} do t[k]=v end
	new("UIPadding",t,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)}) K.text(t,s,13,c,{AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),ZIndex=t.ZIndex+1}) return t end
function K.bar(p,k,s,c,props,size)
	local t=K.box(p,K.WELL,7,props) K.edge(t,K.LINE,1.5,0.2)
	if k>0 then local f=K.box(t,K.WHITE,5,{Position=UDim2.fromOffset(3,3),Size=UDim2.new(math.max(k,0.02),-6,1,-6),ZIndex=t.ZIndex+1}) K.grad(f,c:Lerp(K.WHITE,0.25),c:Lerp(K.INK,0.18)) end
	K.text(t,s,size or 15,nil,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=t.ZIndex+2}) return t
end
function K.button(p,s,c,props,cb,size)
	local b=new("TextButton",nil,{Text="",AutoButtonColor=false,BorderSizePixel=0,BackgroundColor3=c:Lerp(K.INK,0.58)}) for k,v in props or {} do b[k]=v end K.corner(b,10) new("UIStroke",b,{Color=K.INK,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local f=K.box(b,K.WHITE,10,{Name="Face",Size=UDim2.new(1,0,1,-7),ZIndex=b.ZIndex}) K.grad(f,c:Lerp(K.WHITE,0.12),c:Lerp(K.INK,0.12)) K.edge(f,c:Lerp(K.WHITE,0.4),1.5,0.85)
	local t=K.text(f,s,size or 20,nil,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=b.ZIndex+1},K.H)
	b.MouseEnter:Connect(function() D.tw(f,0.1,{Position=UDim2.fromOffset(0,-2)}) end) b.MouseLeave:Connect(function() D.tw(f,0.1,{Position=UDim2.new()}) end)
	b.MouseButton1Down:Connect(function() D.tw(f,0.05,{Position=UDim2.fromOffset(0,7)}) end) b.MouseButton1Up:Connect(function() D.tw(f,0.1,{Position=UDim2.new()}) end)
	b.Parent=p if cb then b.Activated:Connect(function() D.click() cb(b) end) end return b,f
end
-- rarity card back: deep colour, light pooled behind the item
function K.rays(p,c,tr,z)
	local v=new("ViewportFrame",p,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ImageTransparency=tr,Ambient=K.WHITE,LightColor=Color3.new(),ZIndex=z or 1}) K.corner(v,10)
	for i=0,8 do local a=i/9*math.pi*2+0.2 local w=new("WedgePart",v,{Anchored=true,Size=Vector3.new(0.05,2.6,9),Color=c,Material=Enum.Material.SmoothPlastic}) w.CFrame=CFrame.Angles(0,0,a)*CFrame.new(0,-4.5,0)*CFrame.Angles(math.rad(90),0,0)*CFrame.Angles(0,0,math.rad(90))*CFrame.new(0,0,0) end
	local cam=new("Camera",v,{FieldOfView=30}) cam.CFrame=CFrame.lookAt(Vector3.new(0,-0.9,16),Vector3.new(0,-0.9,0)) v.CurrentCamera=cam return v
end
function K.back(b,rar,r,lit)
	local c=K.RAR[rar] or K.RAR.Common K.grad(b,c[2]:Lerp(K.INK,lit and 0.3 or 0.72),c[3]:Lerp(K.INK,lit and 0.1 or 0.55)) b.ClipsDescendants=true
	if lit then K.sprite(b,"glow",c[1],0.35,{Position=UDim2.fromScale(0.5,0.4),Size=UDim2.fromScale(1.9,1.25)}) K.sprite(b,"glow",c[1]:Lerp(K.WHITE,0.72),0.12,{Position=UDim2.fromScale(0.5,0.4),Size=UDim2.fromScale(1.15,0.8)}) if r>=12 then K.rays(b,c[1],0.88,b.ZIndex) end end return c
end
function K.card(p,rar,name,view,o)
	o=o or {} local lock=o.locked local b=new("TextButton",nil,{Text="",AutoButtonColor=false,BorderSizePixel=0}) for k,v in o.props or {} do b[k]=v end K.corner(b,10)
	local z=b.ZIndex local c=K.back(b,rar,10,not lock)
	if o.selected then K.edge(b,K.WHITE,3,0) else K.edge(b,lock and c[1]:Lerp(K.INK,0.55) or c[1],2,0.45) end
	local v=view(b,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,o.vy or 0.4),Size=UDim2.fromScale(0.92,o.vh or 0.62),ZIndex=z+1}) if lock and v then v.ImageColor3=Color3.new() end
	local sh=K.box(b,K.INK,10,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,90),ZIndex=z+2}) K.fade(sh,1,0.12)
	K.text(b,lock and "???" or name,o.ns or 17,nil,{Position=UDim2.new(0,12,1,-50),Size=UDim2.new(1,-20,0,22),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=z+3},K.H)
	K.text(b,o.sub or rar,13,c[1],{Position=UDim2.new(0,12,1,-28),Size=UDim2.new(1,-20,0,18),ZIndex=z+3})
	b.Parent=p if o.cb then b.Activated:Connect(function() D.click() o.cb() end) end return b
end
function K.window(name,title,head,w,h)
	local gui=new("ScreenGui",game.Players.LocalPlayer.PlayerGui,{Name=name,ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=36,Enabled=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling}) local cam=workspace.CurrentCamera
	local dim=new("TextButton",gui,{Name="Dim",Text="",AutoButtonColor=false,BackgroundColor3=C3(4,6,14),BackgroundTransparency=0.35,Size=UDim2.fromScale(1,1),BorderSizePixel=0})
	local p=K.box(gui,K.PANEL,14,{Name="Panel",Active=true,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(w,h)}) K.edge(p,K.HEAD[head][1],2,0.55)
	new("TextButton",p,{Name="Stop",Text="",AutoButtonColor=false,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=0}) -- clicks on empty parts of the window must not reach Dim
	local sc=new("UIScale",p) local function base() local v=K.view() local m=v.Y<600 and 16 or 60 return math.min(1.2,(v.X-m)/w,(v.Y-m)/h) end K.onView(function() sc.Scale=base() end)
	local W={gui=gui,panel=p}
	local hd=K.box(p,K.WHITE,14,{Size=UDim2.new(1,0,0,84)}) K.grad(hd,K.HEAD[head][1],K.HEAD[head][2],90)
	K.box(p,K.PANEL,0,{Position=UDim2.fromOffset(0,66),Size=UDim2.new(1,0,0,20)})
	
	local n=math.floor(w/40) local sw=w/n for i=0,n-1 do local lit=i%2==0 local col=K.HEAD[head][2]:Lerp(lit and K.WHITE or K.INK,lit and 0.12 or 0.22)
		if i>0 and i<n-1 then local st=K.box(p,K.WHITE,0,{Position=UDim2.new(0,i*sw,0,2),Size=UDim2.new(0,sw+0.5,0,66)}) K.grad(st,K.HEAD[head][1]:Lerp(lit and K.WHITE or K.INK,lit and 0.08 or 0.14),col) end
		local c=K.box(p,col,99,{Position=UDim2.new(0,i*sw,0,56),Size=UDim2.new(0,sw,0,24),ZIndex=2}) end
	local top=new("Frame",p,{Name="Top",BackgroundTransparency=1,Size=UDim2.new(1,0,0,66),ZIndex=3}) K.text(top,title,30,nil,{Position=UDim2.fromOffset(24,0),Size=UDim2.new(0,500,1,0),ZIndex=3},K.H)
	local cs=K.isPhone() and 62 or 44 -- a thumb needs more room
	K.button(top,"×",K.QUIET,{Name="Close",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-14,0.5,K.isPhone() and 2 or 0),Size=UDim2.fromOffset(cs,cs),ZIndex=4},function() W.close() end,K.isPhone() and 40 or 30)
	W.top=top W.isOpen=false
	function W.open()
		if K.current and K.current~=W then K.current.close(true) end K.current=W
		if not W.isOpen then D.ui("open") end W.isOpen=true gui.Enabled=true sc.Scale=base()*0.93 D.tw(sc,0.24,{Scale=base()},Enum.EasingStyle.Back) dim.BackgroundTransparency=1 D.tw(dim,0.2,{BackgroundTransparency=0.35})
		dim.Selectable=false p.Stop.Selectable=false if game:GetService("UserInputService"):GetLastInputType().Name:find("Gamepad") then task.defer(function() game:GetService("GuiService"):Select(p) end) end -- controllers start on a button
	end
	function W.close(quiet)
		if not W.isOpen then return end W.isOpen=false if K.current==W then K.current=nil end if not quiet then D.ui("close") end
		D.tw(dim,0.13,{BackgroundTransparency=1}) D.tw(sc,0.13,{Scale=base()*0.95}) task.delay(quiet and 0 or 0.13,function() if not W.isOpen then gui.Enabled=false end end)
		if W.onClose then W.onClose() end local G=game:GetService("GuiService") if G.SelectedObject and G.SelectedObject:IsDescendantOf(gui) then G.SelectedObject=nil end
	end
	dim.Activated:Connect(function() W.close() end)
	return W
end
-- windows are built the first time they are opened. build(W) returns a refresh(...) that runs on every open.
K.windows={}
-- maxCut: how much shorter the window may get on a phone, so it fills the wide screen. build() reads W.cut and makes its tall parts that much shorter.
function K.win(id,name,title,head,w,h,build,maxCut)
	local E={} K.windows[id]=E
	function E.open(...) if game.Players.LocalPlayer:GetAttribute("InArena") then return end if not E.W then -- no windows in the middle of a battle
		local v=K.view() local cut=maxCut and K.isPhone() and math.floor(math.clamp(h-w*(v.Y-16)/(v.X-16),0,maxCut)) or 0
		E.W=K.window(name,title,head,w,h-cut) E.W.cut=cut E.refresh=build(E.W)
		-- phones: make room for the bigger close button
		if K.isPhone() then for _,c in E.W.top:GetChildren() do if c:IsA("GuiObject") and c.Position.X.Offset==-74 then c.Position+=UDim2.fromOffset(-18,0) end end end
	 end if E.refresh then E.refresh(...) end if not E.W.isOpen then E.W.open() end end
	function E.close() if E.W then E.W.close() end end
	function E.isOpen() return E.W~=nil and E.W.isOpen end
	function E.toggle() if E.isOpen() then E.close() else E.open() end end
	return E
end
function K.open(id,...) local E=K.windows[id] if E then E.open(...) return true end return false end
function K.toggle(id) local E=K.windows[id] if E then E.toggle() return true end return false end
if game:GetService("RunService"):IsClient() then game:GetService("UserInputService").InputBegan:Connect(function(i) if (i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.ButtonB) and K.current then K.current.close() end end) local me=game.Players.LocalPlayer me:GetAttributeChangedSignal("InArena"):Connect(function() if K.current and me:GetAttribute("InArena") then K.current.close(true) end end) end
-- ---------- small parts
K.SEA_BTN=C3(24,178,186) K.QUIET=C3(74,80,112) K.BUY=C3(38,166,92)
K.LEFT,K.RIGHT,K.MID=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
local PI=require(RS:WaitForChild("PearlIcon")) K.fmt=PI.fmt K.pearl=PI.pearl
function K.sfx(n) D.sfx(n) end
function K.toast(a,b,c) local t=RS:FindFirstChild("LocalToast") if t then t:Fire(a,b or "",c or K.GOLD) end end
-- a marker in the world that leads you to a place (Guide script). at = part or position
function K.guide(at,name) local e=RS:FindFirstChild("GuideTo") if e then e:Fire(at,name) end end
-- the gem-shaped pointer, tip down
function K.pointer(p,size,z)
	local d=K.box(p,K.WHITE,6,{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(size,size),Rotation=45,ZIndex=z or 6}) K.grad(d,K.HEAD.coral[1]:Lerp(K.WHITE,0.15),K.HEAD.coral[2],45) K.edge(d,K.WHITE,2.5,0.1) return d
end
function K.pearls() local l=game.Players.LocalPlayer:FindFirstChild("leaderstats") return l and l.Pearls.Value or 0 end
function K.wipe(p,class) for _,c in p:GetChildren() do if c:IsA("GuiObject") and (not class or c:IsA(class)) then c:Destroy() end end end
function K.money(p,txt,size,props,al) -- al: 0 centre, 1 left, 2 right
	local f=new("Frame",nil,{BackgroundTransparency=1}) for k,v in props do f[k]=v end
	new("UIListLayout",f,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=al==1 and Enum.HorizontalAlignment.Left or al==2 and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
	PI.pearl(f,size*1.3,{LayoutOrder=1,ZIndex=f.ZIndex+1}) local t=K.text(f,txt,size,nil,{LayoutOrder=2,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,size*1.4),ZIndex=f.ZIndex+1},K.H) f.Parent=p return f,t
end
function K.wallet(top)
	local w=K.box(top,K.INK,8,{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-74,0.5,0),Size=UDim2.fromOffset(150,40),BackgroundTransparency=0.35,ZIndex=3}) K.edge(w,K.LINE,1.5,0.2) local _,t=K.money(w,"0",20,{Size=UDim2.fromScale(1,1),ZIndex=4})
	task.spawn(function() -- counts up; HoldPearls makes it wait until flying pearls have landed
		local me=game.Players.LocalPlayer local v=me:WaitForChild("leaderstats"):WaitForChild("Pearls") local n=new("NumberValue",w,{Value=v.Value}) local run
		n.Changed:Connect(function(x) t.Text=PI.fmt(x+0.5) end) t.Text=PI.fmt(v.Value)
		v.Changed:Connect(function() while me:GetAttribute("HoldPearls") do task.wait(0.05) end if run then run:Cancel() end run=D.tw(n,0.55,{Value=v.Value}) end)
	end)
	return w
end
function K.well(p,props) local q=K.box(p,K.INK,10,props) q.BackgroundTransparency=0.3 K.edge(q,K.LINE,1.3,0.4) return q end
function K.shade(p,h,z) local s=K.box(p,K.INK,12,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,h),ZIndex=z or 2}) K.fade(s,1,0.05) return s end
function K.img(p,id,props) local i=new("ImageLabel",nil,{BackgroundTransparency=1,Image=id or "",ScaleType=Enum.ScaleType.Fit}) for k,v in props do i[k]=v end i.Parent=p return i end
function K.plate(p,props,c) local f=K.box(p,K.WHITE,12,props) K.grad(f,C3(28,33,56),K.INK) f.BackgroundTransparency=0.08 local s=K.edge(f,c or K.LINE,2,0.3) return f,s end
-- a bar you can update: set(fraction, text, colour, seconds)
function K.meter(p,c,props,size)
	local t=K.bar(p,1,"",c,props,size) local f,l=nil,nil for _,x in t:GetChildren() do if x:IsA("TextLabel") then l=x elseif x:IsA("Frame") then f=x end end local g=f:FindFirstChildOfClass("UIGradient")
	return function(k,s,col,time) k=math.clamp(k,0,1) f.Visible=k>0.005 local sz=UDim2.new(math.max(k,0.03),-6*math.max(k,0.03),1,-6) if time then D.tw(f,time,{Size=sz}) else f.Size=sz end if s then l.Text=s end if col then g.Color=ColorSequence.new(col:Lerp(K.WHITE,0.25),col:Lerp(K.INK,0.18)) end end,t
end
-- change a button's words and colour
function K.set(b,s,c) local f=b.Face local l=f:FindFirstChildOfClass("TextLabel") if s then l.Text=s end if c then b.BackgroundColor3=c:Lerp(K.INK,0.58) f:FindFirstChildOfClass("UIGradient").Color=ColorSequence.new(c:Lerp(K.WHITE,0.12),c:Lerp(K.INK,0.12)) end end
function K.priceButton(p,s,c,props,cb,size) local b=K.button(p,"",c,props,cb,size) K.money(b.Face,s,size,{Size=UDim2.fromScale(1,1),ZIndex=b.ZIndex+1}) return b end
-- ---------- rewards
-- sparks flying out of a point. at = a UDim2 inside p
function K.burst(p,at,colors,n,power)
	local rnd=Random.new()
	for i=1,n or 16 do
		local size=rnd:NextInteger(5,11) local a,d=rnd:NextNumber(0,math.pi*2),rnd:NextNumber(0.4,1)*(power or 160)
		local b=K.box(p,colors[(i-1)%#colors+1],99,{AnchorPoint=Vector2.new(0.5,0.5),Position=at,Size=UDim2.fromOffset(size,size),ZIndex=50})
		D.tw(b,rnd:NextNumber(0.5,0.9),{Position=at+UDim2.fromOffset(math.cos(a)*d,math.sin(a)*d+30),Size=UDim2.new()}) game.Debris:AddItem(b,1)
	end
end
-- pearls fly from one part of a ScreenGui to another. done() runs when the first one lands
function K.flyPearls(gui,from,to,n,done)
	local h=new("Frame",gui,{Name="Fly",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=60}) local rnd=Random.new()
	local function at(o) local c=o.AbsolutePosition+o.AbsoluteSize/2-h.AbsolutePosition return UDim2.fromOffset(c.X,c.Y) end local a,b=at(from),at(to)
	for i=1,n or 10 do task.delay((i-1)*0.045,function()
		if not h.Parent then return end
		local p=K.pearl(h,rnd:NextInteger(16,26),{AnchorPoint=Vector2.new(0.5,0.5),Position=a,ZIndex=60})
		D.tw(p,0.22,{Position=a+UDim2.fromOffset(rnd:NextInteger(-110,110),rnd:NextInteger(-90,60))}) task.wait(0.2)
		D.tw(p,0.38,{Position=b},Enum.EasingStyle.Quad,Enum.EasingDirection.In) task.wait(0.38) p:Destroy() if i==1 and done then done() end
	end) end
	game.Debris:AddItem(h,2.6)
end
-- white frame round the picked card
function K.ring(b,on) local r=b:FindFirstChild("Ring") if not r then r=new("Frame",b,{Name="Ring",BackgroundTransparency=1,Position=UDim2.fromOffset(3,3),Size=UDim2.new(1,-6,1,-6),ZIndex=20}) K.corner(r,8) new("UIStroke",r,{Color=K.WHITE,Thickness=3.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end r.Visible=on end
function K.count(b,n) local t=b:FindFirstChild("Count") if t then t:FindFirstChildOfClass("TextLabel").Text="x"..n return t end return K.tag(b,"x"..n,K.WHITE,{Name="Count",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),ZIndex=b.ZIndex+4}) end
function K.scroll(p,props,dir) local s=new("ScrollingFrame",nil,{BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),ScrollBarThickness=6,ScrollBarImageColor3=K.SOFT,AutomaticCanvasSize=dir=="X" and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,ScrollingDirection=dir=="X" and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y}) for k,v in props do s[k]=v end s.Parent=p return s end
-- picture tabs: list of {id, label, reefIndex, draw(parent,props)}. cb returns false to refuse.
function K.tabs(p,list,cb)
	local set={} local n=#list local w=(1200-(n-1)*15)/n
	local function pick(id) for k,t in set do local on=k==id t.on.Visible=on t.dark.BackgroundTransparency=on and 1 or 0.45 t.l.TextColor3=on and K.WHITE or K.SOFT end end
	for i,t in list do local id=t[1] local b=new("TextButton",p,{Name="Tab_"..id,Text="",AutoButtonColor=false,BackgroundTransparency=1,Position=UDim2.fromOffset(20+(i-1)*(w+15),98),Size=UDim2.fromOffset(w,84)})
		local s=K.scene(b,t[3],{Size=UDim2.fromScale(1,1)},{r=8,bottom=0.05,dust=8,top=0.9,cz=13,cy=2.6,ly=3}) K.edge(s,K.LINE,1.5,0.3)
		local dark=K.box(s,K.INK,8,{Size=UDim2.fromScale(1,1),ZIndex=5,BackgroundTransparency=0.45})
		if t[4] then t[4](s,{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-18,0.5,0),Size=UDim2.fromOffset(100,80),ZIndex=6}) end
		local l=K.text(s,t[2],20,nil,{Position=UDim2.new(0,16,1,-40),Size=UDim2.new(1,-20,0,26),ZIndex=6},K.H)
		local on=new("Frame",b,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=7}) K.corner(on,8) new("UIStroke",on,{Color=K.WHITE,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		set[id]={on=on,dark=dark,l=l,b=b,s=s} b.Activated:Connect(function() if cb(id)~=false then pick(id) end end) end
	return pick,set
end
return K
