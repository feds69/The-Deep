-- @studio: Disabled (Enabled=false in Studio)
-- CoralBook: the Pokédex-style book of corals (Page 1 = The First Reef, 20 corals in rarity rows)
-- Open with K or the BOOK menu button (RS.OpenBook). RS.BookStamp:Fire(id) opens it and stamps a new coral in.
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme"))
local Cat=require(RS:WaitForChild("CoralCatalog"))
local Templates=RS:WaitForChild("CoralTemplates")
local R=RS:WaitForChild("Remotes")
local CA=R:WaitForChild("CoralAction")
local SFX=RS:WaitForChild("SFX")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera

local function ev(name) local e=RS:FindFirstChild(name) or Instance.new("BindableEvent") e.Name=name e.Parent=RS return e end
local OpenBook,BookStamp=ev("OpenBook"),ev("BookStamp")

local PAPER=Color3.fromRGB(244,234,212) local PAPER2=Color3.fromRGB(230,216,186) local INK=Color3.fromRGB(26,46,84)
local C3=Color3.fromRGB
local function tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
local function sound(name,pitch,vol,delay)
	task.delay(delay or 0,function()
		local s=SFX:FindFirstChild(name) local c
		if s then c=s:Clone() else c=Instance.new("Sound") c.SoundId=name end
		c.PlaybackSpeed=pitch or 1 c.Volume=vol or 0.5 c.Parent=cam c:Play() game.Debris:AddItem(c,3)
	end)
end
local function openSound()
	sound("Hit",0.45,0.55)                                   -- low leather thud
	sound("Click",0.75,0.6,0.12)                              -- brass clasp
	sound("rbxasset://sounds/swoosh.wav",0.8,0.35,0.2)         -- pages whoosh
	sound("rbxasset://sounds/electronicpingshort.wav",0.9,0.35,0.42) -- rising chime
	sound("rbxasset://sounds/electronicpingshort.wav",1.2,0.35,0.58)
end
local function stampSound(order)
	sound("Hit",0.7,0.6) sound("Buy",0.9+order*0.06,0.6,0.08)
	if order>=4 then sound("rbxasset://sounds/electronicpingshort.wav",1.4,0.4,0.25) end
end

-- ===================== layout =====================
local gui=Instance.new("ScreenGui") gui.Name="CoralBook" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=30 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
local dim=Instance.new("TextButton",gui) dim.Text="" dim.AutoButtonColor=false dim.BackgroundColor3=C3(4,14,30) dim.BackgroundTransparency=1 dim.Size=UDim2.fromScale(1,1)
local holder=Instance.new("Frame",gui) holder.BackgroundTransparency=1 holder.AnchorPoint=Vector2.new(0.5,0.5) holder.Position=UDim2.fromScale(0.5,0.52) holder.Size=UDim2.fromOffset(1000,600)
local scale=Instance.new("UIScale",holder)
local function baseScale() local v=cam.ViewportSize return math.clamp(math.min(v.X/1150,v.Y/700),0.5,1.1) end

-- leather cover (back)
local cover=Instance.new("Frame",holder) cover.Size=UDim2.fromScale(1,1) cover.BackgroundColor3=C3(18,40,82) cover.BorderSizePixel=0
T.corner(cover,22) T.gradient(cover,C3(30,62,118),C3(12,28,62)) local cs=Instance.new("UIStroke",cover) cs.Thickness=4 cs.Color=T.Brass
for _,p in ipairs({Vector2.new(0,0),Vector2.new(1,0),Vector2.new(0,1),Vector2.new(1,1)}) do -- brass corners
	local c=Instance.new("Frame",cover) c.AnchorPoint=p c.Position=UDim2.fromScale(p.X,p.Y) c.Size=UDim2.fromOffset(34,34) c.BackgroundColor3=T.Brass c.BorderSizePixel=0 c.ZIndex=3 T.corner(c,10)
	local r=Instance.new("Frame",c) r.AnchorPoint=Vector2.new(0.5,0.5) r.Position=UDim2.fromScale(0.5,0.5) r.Size=UDim2.fromOffset(8,8) r.BackgroundColor3=T.BrassDark r.BorderSizePixel=0 r.ZIndex=4 T.corner(r,4)
end
local function page(x)
	local p=Instance.new("Frame",cover) p.Position=UDim2.fromOffset(x,22) p.Size=UDim2.fromOffset(470,556) p.BackgroundColor3=PAPER p.BorderSizePixel=0 p.ZIndex=2 T.corner(p,10)
	local g=Instance.new("UIGradient",p) g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,PAPER2),ColorSequenceKeypoint.new(0.08,PAPER),ColorSequenceKeypoint.new(0.92,PAPER),ColorSequenceKeypoint.new(1,PAPER2)}) g.Rotation=x<400 and 180 or 0
	return p
end
local left,right=page(26),page(504)
-- spine stitching
for i=0,22 do local s=Instance.new("Frame",cover) s.AnchorPoint=Vector2.new(0.5,0) s.Position=UDim2.new(0.5,0,0,34+i*24) s.Size=UDim2.fromOffset(3,12) s.BackgroundColor3=T.Brass s.BackgroundTransparency=0.3 s.BorderSizePixel=0 s.ZIndex=3 end
-- the front cover that swings open
local flap=Instance.new("Frame",holder) flap.AnchorPoint=Vector2.new(0,0) flap.Position=UDim2.fromScale(0.5,0) flap.Size=UDim2.fromScale(0.5,1) flap.BackgroundColor3=C3(22,50,100) flap.BorderSizePixel=0 flap.ZIndex=20 flap.ClipsDescendants=true
T.corner(flap,22) T.gradient(flap,C3(36,74,138),C3(14,32,70)) local fs=Instance.new("UIStroke",flap) fs.Thickness=4 fs.Color=T.Brass
local emb=T.title(flap,"CORAL BOOK",40,T.Brass) emb.AnchorPoint=Vector2.new(0.5,0.5) emb.Position=UDim2.fromScale(0.5,0.42) emb.Size=UDim2.fromOffset(400,50) emb.ZIndex=21
local emb2=T.text(flap,"THE DEEP  ·  FIELD RECORD",16,T.Brass,T.Body) emb2.AnchorPoint=Vector2.new(0.5,0.5) emb2.Position=UDim2.fromScale(0.5,0.52) emb2.Size=UDim2.fromOffset(400,24) emb2.ZIndex=21
local clasp=Instance.new("Frame",flap) clasp.AnchorPoint=Vector2.new(1,0.5) clasp.Position=UDim2.new(1,0,0.5,0) clasp.Size=UDim2.fromOffset(56,70) clasp.BackgroundColor3=T.Brass clasp.BorderSizePixel=0 clasp.ZIndex=22 T.corner(clasp,12)
local cl2=Instance.new("Frame",clasp) cl2.AnchorPoint=Vector2.new(0.5,0.5) cl2.Position=UDim2.fromScale(0.4,0.5) cl2.Size=UDim2.fromOffset(18,18) cl2.BackgroundColor3=T.BrassDark cl2.BorderSizePixel=0 cl2.ZIndex=23 T.corner(cl2,9)

-- close button
local xh,xb=T.button(holder,"X",UDim2.fromOffset(52,52),UDim2.new(1,-30,0,-22),T.Coral) xh.ZIndex=30

-- page ribbons (Page 1 open, later pages locked)
local tabs=Instance.new("Frame",holder) tabs.BackgroundTransparency=1 tabs.Position=UDim2.new(1,-2,0,70) tabs.Size=UDim2.fromOffset(120,300)
local tl=Instance.new("UIListLayout",tabs) tl.Padding=UDim.new(0,8)
local PAGES={{"1","THE FIRST REEF"},{"2","???"},{"3","???"},{"4","???"}}
for i,pg in ipairs(PAGES) do
	local t=Instance.new("TextButton",tabs) t.AutoButtonColor=false t.Text="" t.Size=UDim2.fromOffset(i==1 and 64 or 54,54) t.BackgroundColor3=i==1 and T.Coral or C3(40,62,96) t.BorderSizePixel=0
	T.corner(t,10) local st=Instance.new("UIStroke",t) st.Thickness=3 st.Color=i==1 and T.Brass or C3(70,92,128)
	local l=T.title(t,i==1 and "1" or "",24) l.Size=UDim2.fromScale(1,1)
	if i>1 then -- padlock
		local body=Instance.new("Frame",t) body.AnchorPoint=Vector2.new(0.5,0) body.Position=UDim2.new(0.5,0,0.45,0) body.Size=UDim2.fromOffset(22,17) body.BackgroundColor3=T.Brass body.BorderSizePixel=0 T.corner(body,4)
		local sh=Instance.new("Frame",t) sh.AnchorPoint=Vector2.new(0.5,1) sh.Position=UDim2.new(0.5,0,0.47,0) sh.Size=UDim2.fromOffset(14,13) sh.BackgroundTransparency=1 T.corner(sh,7) local ss=Instance.new("UIStroke",sh) ss.Thickness=3 ss.Color=T.Brass
		t.MouseButton1Click:Connect(function()
			local toast=RS:FindFirstChild("LocalToast")
			if toast then toast:Fire("Page "..i.." is locked",player:GetAttribute("Page1Done") and "More of the ocean is coming soon." or "Complete Page 1 to open the rest of the Book.",T.Coral) end
		end)
	end
end

-- ===================== left page: header + grid =====================
local hTitle=T.title(left,"THE FIRST REEF",30,INK) hTitle.Position=UDim2.fromOffset(24,14) hTitle.Size=UDim2.fromOffset(300,36) hTitle.TextXAlignment=Enum.TextXAlignment.Left hTitle.ZIndex=4
for _,s in ipairs(hTitle:GetChildren()) do if s:IsA("UIStroke") then s.Enabled=false end end
local hSub=T.text(left,"Page 1",15,C3(90,96,110),T.Body) hSub.Position=UDim2.fromOffset(26,48) hSub.Size=UDim2.fromOffset(300,20) hSub.TextXAlignment=Enum.TextXAlignment.Left hSub.ZIndex=4
local pBg=Instance.new("Frame",left) pBg.AnchorPoint=Vector2.new(1,0) pBg.Position=UDim2.new(1,-24,0,26) pBg.Size=UDim2.fromOffset(130,14) pBg.BackgroundColor3=C3(214,198,166) pBg.BorderSizePixel=0 pBg.ZIndex=4 T.corner(pBg,7)
local pFill=Instance.new("Frame",pBg) pFill.Size=UDim2.fromScale(0,1) pFill.BackgroundColor3=T.Coral pFill.BorderSizePixel=0 pFill.ZIndex=5 T.corner(pFill,7)
local pTxt=T.title(left,"0/20",18,INK) pTxt.AnchorPoint=Vector2.new(1,0) pTxt.Position=UDim2.new(1,-24,0,42) pTxt.Size=UDim2.fromOffset(130,22) pTxt.ZIndex=4
for _,s in ipairs(pTxt:GetChildren()) do if s:IsA("UIStroke") then s.Enabled=false end end

local slots={} -- id -> slot record
local animators={} -- functions(dt,t) run while open
local selected

local function viewport(parent,id,size,silhouette)
	local vp=Instance.new("ViewportFrame") vp.BackgroundTransparency=1 vp.AnchorPoint=Vector2.new(0.5,0.5) vp.Position=UDim2.fromScale(0.5,0.5) vp.Size=UDim2.fromOffset(size,size) vp.ZIndex=8
	if silhouette then vp.Ambient=C3(0,0,0) vp.LightColor=C3(0,0,0) vp.ImageColor3=C3(20,34,58) vp.ImageTransparency=0.15
	else vp.Ambient=C3(175,185,205) vp.LightColor=C3(255,255,255) vp.LightDirection=Vector3.new(-0.4,-1,-0.6) end
	local t=Templates:FindFirstChild(id)
	local model
	if t then
		model=t:Clone() for _,d in ipairs(model:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Light") then d:Destroy() end end
		model.Parent=vp
		local cf,sz=model:GetBoundingBox() local d=math.max(sz.X,sz.Y*1.1,sz.Z)*1.75
		local c=Instance.new("Camera") c.FieldOfView=30 c.CFrame=CFrame.lookAt(cf.Position+Vector3.new(d*0.55,d*0.3,d*0.78),cf.Position) c.Parent=vp vp.CurrentCamera=c
	end
	vp.Parent=parent
	return vp,model
end

-- rarity dressing on a porthole (the rarer, the nicer)
local function dress(port,rarity,size)
	local r=Cat.Rarities[rarity] local o=r.order
	local ring=port:FindFirstChild("Ring") local water=port:FindFirstChild("Water")
	if ring and o==5 then local g=ring:FindFirstChildOfClass("UIGradient") if g then g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C3(255,246,206)),ColorSequenceKeypoint.new(0.5,C3(255,200,80)),ColorSequenceKeypoint.new(1,C3(176,120,30))}) end end
	if ring and o==4 then local st=Instance.new("UIStroke",ring) st.Thickness=3 st.Color=r.color st.Transparency=0.2 end
	if ring and o==2 then local st=Instance.new("UIStroke",ring) st.Thickness=2 st.Color=C3(80,200,170) end
	-- glow halo behind the porthole
	local halo
	if o>=2 then
		halo=Instance.new("Frame") halo.AnchorPoint=Vector2.new(0.5,0.5) halo.Position=port.Position halo.Size=UDim2.fromOffset(size+10+o*4,size+10+o*4) halo.BackgroundColor3=r.glow halo.BackgroundTransparency=0.8-o*0.06 halo.BorderSizePixel=0 halo.ZIndex=3 T.corner(halo,999) halo.Parent=port.Parent
		local ph=math.random()*6
		table.insert(animators,function(dt,t) if halo.Parent then halo.BackgroundTransparency=(0.8-o*0.06)+math.sin(t*(1.2+o*0.2)+ph)*0.08 end end)
	end
	-- caustic ripples across the glass (Rare+)
	if water and o>=3 then
		local rip=Instance.new("Frame",water) rip.Size=UDim2.fromScale(1,1) rip.BackgroundColor3=C3(255,255,255) rip.BackgroundTransparency=0 rip.BorderSizePixel=0 rip.ZIndex=9 T.corner(rip,999)
		local g=Instance.new("UIGradient",rip) g.Rotation=35
		g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.42,1),NumberSequenceKeypoint.new(0.5,o==5 and 0.55 or 0.75),NumberSequenceKeypoint.new(0.58,1),NumberSequenceKeypoint.new(1,1)})
		if o==5 then g.Color=ColorSequence.new(C3(255,236,170)) end
		local ph=math.random()*3
		table.insert(animators,function(dt,t) if rip.Parent then g.Offset=Vector2.new(((t*(o==5 and 0.45 or 0.3)+ph)%2)-1,0) end end)
	end
	-- drifting specks (Epic+)
	if water and o>=4 then
		for i=1,(o==5 and 5 or 3) do
			local m=Instance.new("Frame",water) m.Size=UDim2.fromOffset(4,4) m.BackgroundColor3=r.glow m.BorderSizePixel=0 m.ZIndex=10 T.corner(m,2)
			local ph,x=math.random()*5,math.random()
			table.insert(animators,function(dt,t) if m.Parent then local k=((t*0.25+ph)%1) m.Position=UDim2.fromScale(0.15+x*0.7+math.sin(t+ph)*0.05,1-k) m.BackgroundTransparency=k<0.15 and 1-k/0.15 or (k>0.8 and (k-0.8)/0.2 or 0) end end)
		end
	end
	-- light rising from below (Legendary)
	if water and o==5 then
		for i=1,3 do
			local b=Instance.new("Frame",water) b.AnchorPoint=Vector2.new(0.5,1) b.Position=UDim2.fromScale(0.25+i*0.25,1) b.Size=UDim2.new(0,5,0.9,0) b.BackgroundColor3=C3(255,226,150) b.BorderSizePixel=0 b.ZIndex=9
			local g=Instance.new("UIGradient",b) g.Rotation=-90 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(1,1)})
			local ph=i*1.3
			table.insert(animators,function(dt,t) if b.Parent then b.BackgroundTransparency=0.4+math.sin(t*1.5+ph)*0.3 end end)
		end
	end
	return halo
end

local ROW_Y=78 local ROW_H=94 local SLOT=78
local rarities={"Common","Uncommon","Rare","Epic","Legendary"}
for ri,rar in ipairs(rarities) do
	local r=Cat.Rarities[rar]
	local y=ROW_Y+(ri-1)*ROW_H
	local pill=Instance.new("Frame",left) pill.Position=UDim2.fromOffset(14,y+28) pill.Size=UDim2.fromOffset(92,24) pill.BackgroundColor3=rar=="Common" and C3(214,198,166) or r.color pill.BorderSizePixel=0 pill.ZIndex=4 T.corner(pill,12)
	local pl=T.title(pill,string.upper(rar),12,rar=="Common" and INK or T.Cream) pl.Size=UDim2.fromScale(1,1) pl.ZIndex=5
	if rar=="Common" then for _,s in ipairs(pl:GetChildren()) do if s:IsA("UIStroke") then s.Enabled=false end end end
end
for i,sp in ipairs(Cat.Book) do
	local ri=Cat.Rarities[sp.rarity].order local col=(i-1)%4
	local cell=Instance.new("TextButton",left) cell.Text="" cell.AutoButtonColor=false cell.BackgroundTransparency=1
	cell.AnchorPoint=Vector2.new(0.5,0.5) cell.Position=UDim2.fromOffset(160+col*88,ROW_Y+(ri-1)*ROW_H+40) cell.Size=UDim2.fromOffset(SLOT+12,SLOT+12) cell.ZIndex=4
	local sc=Instance.new("UIScale",cell)
	slots[sp.id]={sp=sp,cell=cell,scale=sc}
	cell.MouseButton1Click:Connect(function() selectSlot(sp.id) sound("Click",1.1,0.4) end)
	cell.MouseEnter:Connect(function() tw(sc,0.12,{Scale=1.07},Enum.EasingStyle.Back) end)
	cell.MouseLeave:Connect(function() tw(sc,0.12,{Scale=1}) end)
end

-- ===================== right page: info =====================
local info={}
do
	local big=Instance.new("Frame",right) big.BackgroundTransparency=1 big.AnchorPoint=Vector2.new(0.5,0) big.Position=UDim2.new(0.5,0,0,26) big.Size=UDim2.fromOffset(230,230) big.ZIndex=4
	info.big=big
	local nm=T.title(right,"",30,INK) nm.AnchorPoint=Vector2.new(0.5,0) nm.Position=UDim2.new(0.5,0,0,266) nm.Size=UDim2.fromOffset(420,36) nm.ZIndex=5
	for _,s in ipairs(nm:GetChildren()) do if s:IsA("UIStroke") then s.Enabled=false end end info.name=nm
	local pill=Instance.new("Frame",right) pill.AnchorPoint=Vector2.new(0.5,0) pill.Position=UDim2.new(0.5,0,0,306) pill.Size=UDim2.fromOffset(130,26) pill.BorderSizePixel=0 pill.ZIndex=5 T.corner(pill,13) info.pill=pill
	local pl=T.title(pill,"",13) pl.Size=UDim2.fromScale(1,1) pl.ZIndex=6 info.pillText=pl
	local function row(y,label)
		local l=T.text(right,label,14,C3(110,104,92),T.Body) l.Position=UDim2.fromOffset(40,y) l.Size=UDim2.fromOffset(120,20) l.TextXAlignment=Enum.TextXAlignment.Left l.ZIndex=5
		local v=T.text(right,"",15,INK,T.Body) v.Position=UDim2.fromOffset(160,y) v.Size=UDim2.fromOffset(270,20) v.TextXAlignment=Enum.TextXAlignment.Left v.ZIndex=5
		return v
	end
	info.where=row(348,"GROWS") info.pick=row(372,"PICK NEEDED") info.value=row(396,"SELLS FOR")
	local line=Instance.new("Frame",right) line.Position=UDim2.fromOffset(40,428) line.Size=UDim2.fromOffset(390,2) line.BackgroundColor3=C3(214,198,166) line.BorderSizePixel=0 line.ZIndex=5
	local fact=T.text(right,"",16,INK,T.Body) fact.Position=UDim2.fromOffset(40,440) fact.Size=UDim2.fromOffset(390,48) fact.TextWrapped=true fact.TextXAlignment=Enum.TextXAlignment.Left fact.TextYAlignment=Enum.TextYAlignment.Top fact.ZIndex=5
	fact.FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Medium,Enum.FontStyle.Italic) info.fact=fact
	local ah,ab,al=T.button(right,"ADD TO BOOK",UDim2.fromOffset(260,48),UDim2.new(0.5,-130,1,-64),T.Aqua) ah.ZIndex=6 info.addH,info.addB,info.addL=ah,ab,al
	local st=T.text(right,"",15,C3(110,104,92),T.Body) st.AnchorPoint=Vector2.new(0.5,1) st.Position=UDim2.new(0.5,0,1,-22) st.Size=UDim2.fromOffset(400,22) st.ZIndex=5 info.status=st
end
local ZONENAME={Any="Any depth",Shallows="The Shallows",Twilight="Twilight Walls",Trench="Deep Trench",GlowCaves="Glow Caves",Bottom="The Bottom"}
local COND={cave=" · caves only",night=" · Night Tide only",shark=" · where the shark hunts"}
local PICKNAME={[1]="Coral Pick",[2]="Shell Pick",[3]="Pearl Pick",[5]="Abyss Pick",[8]="Song Pick"}

local function inBook(id) return player:FindFirstChild("Book") and player.Book:FindFirstChild(id)~=nil end
local function inBag(id) local v=player:FindFirstChild("Inventory") and player.Inventory:FindFirstChild(id) return v and v.Value>0 end

local spin -- {model,vp}
function selectSlot(id)
	selected=id
	local s=slots[id] local sp=s.sp local r=Cat.Rarities[sp.rarity]
	local found=inBook(id)
	info.big:ClearAllChildren()
	local port=T.porthole(info.big,r.color,220) port.ZIndex=5
	dress(port,sp.rarity,220)
	local vp,model=viewport(port,id,190,not found)
	vp.ZIndex=12
	spin=found and {model=model,cf=model and model:GetPivot()} or nil
	if not found then local q=T.title(port,"?",64,T.Cream) q.AnchorPoint=Vector2.new(0.5,0.5) q.Position=UDim2.fromScale(0.5,0.5) q.Size=UDim2.fromOffset(80,80) q.ZIndex=14 end
	info.name.Text=found and sp.name or "???"
	info.pill.BackgroundColor3=sp.rarity=="Common" and C3(150,140,120) or r.color
	info.pillText.Text=string.upper(sp.rarity)
	info.where.Text=(ZONENAME[sp.zone] or sp.zone)..(COND[sp.condition or ""] or "")
	info.pick.Text=PICKNAME[sp.minPower] or ("Power "..sp.minPower)
	info.value.Text=sp.value.." pearls"
	info.fact.Text=found and ("\""..sp.fact.."\"") or ("Hint: "..sp.hint)
	local canAdd=not found and inBag(id)
	info.addH.Visible=canAdd
	info.status.Text=found and "✓  In your Book" or (canAdd and "" or "Not found yet")
	info.status.TextColor3=found and C3(40,140,110) or C3(110,104,92)
	for oid,o in pairs(slots) do if o.sel then o.sel.Visible=(oid==id) end end
end

-- ===================== slot contents =====================
local function buildSlot(id)
	local s=slots[id] local sp=s.sp local r=Cat.Rarities[sp.rarity]
	for _,c in ipairs(s.cell:GetChildren()) do if not c:IsA("UIScale") then c:Destroy() end end
	for _,c in ipairs(left:GetChildren()) do if c:GetAttribute("HaloOf")==id then c:Destroy() end end
	local found=inBook(id)
	local port=T.porthole(s.cell,found and r.color or C3(120,130,146),SLOT) port.ZIndex=5
	local halo
	if found then halo=dress(port,sp.rarity,SLOT) if halo then halo:SetAttribute("HaloOf",id) end end
	local vp=viewport(port,id,SLOT-14,not found) vp.ZIndex=12
	if not found then local q=T.title(port,"?",26,C3(220,226,236)) q.AnchorPoint=Vector2.new(0.5,0.5) q.Position=UDim2.fromScale(0.5,0.5) q.Size=UDim2.fromOffset(40,40) q.ZIndex=14 end
	-- selection ring
	local sel=Instance.new("Frame",s.cell) sel.AnchorPoint=Vector2.new(0.5,0.5) sel.Position=UDim2.fromScale(0.5,0.5) sel.Size=UDim2.fromOffset(SLOT+12,SLOT+12) sel.BackgroundTransparency=1 sel.ZIndex=15 sel.Visible=(selected==id) T.corner(sel,999)
	local ss=Instance.new("UIStroke",sel) ss.Thickness=3 ss.Color=T.Coral s.sel=sel
	-- in your bag but not in the Book yet
	if not found and inBag(id) then
		local b=Instance.new("TextButton",s.cell) b.AutoButtonColor=false b.Text="" b.AnchorPoint=Vector2.new(0.5,0.5) b.Position=UDim2.new(0.5,0,1,-4) b.Size=UDim2.fromOffset(54,22) b.BackgroundColor3=T.Coral b.BorderSizePixel=0 b.ZIndex=16 T.corner(b,11)
		local bs=Instance.new("UIStroke",b) bs.Thickness=2 bs.Color=T.Ink bs.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		local bl=T.title(b,"ADD",13) bl.Size=UDim2.fromScale(1,1) bl.ZIndex=17
		local bsc=Instance.new("UIScale",b)
		table.insert(animators,function(dt,t) if b.Parent then bsc.Scale=1+math.sin(t*5)*0.07 end end)
		b.MouseButton1Click:Connect(function() addToBook(id) end)
	end
end
local function refreshAll()
	animators={}
	local n=0
	for id in pairs(slots) do buildSlot(id) if inBook(id) then n+=1 end end
	pTxt.Text=n.."/"..#Cat.Book
	hSub.Text="Page 1  ·  "..(n>=#Cat.Book and "Complete!" or (#Cat.Book-n).." left to find")
	pFill.Size=UDim2.fromScale(n/#Cat.Book,1)
	selectSlot(selected or Cat.Book[1].id)
end

-- ===================== stamp-in =====================
local function stamp(id)
	local s=slots[id] if not s then return end
	local r=Cat.Rarities[s.sp.rarity]
	selected=id refreshAll()
	s.scale.Scale=1.9 tw(s.scale,0.45,{Scale=1},Enum.EasingStyle.Back)
	local fl=Instance.new("Frame",s.cell) fl.AnchorPoint=Vector2.new(0.5,0.5) fl.Position=UDim2.fromScale(0.5,0.5) fl.Size=UDim2.fromOffset(SLOT,SLOT) fl.BackgroundColor3=Color3.new(1,1,1) fl.BackgroundTransparency=0 fl.ZIndex=20 T.corner(fl,999)
	tw(fl,0.5,{BackgroundTransparency=1,Size=UDim2.fromOffset(SLOT*1.8,SLOT*1.8)}) game.Debris:AddItem(fl,0.6)
	local ringF=Instance.new("Frame",s.cell) ringF.AnchorPoint=Vector2.new(0.5,0.5) ringF.Position=UDim2.fromScale(0.5,0.5) ringF.Size=UDim2.fromOffset(SLOT,SLOT) ringF.BackgroundTransparency=1 ringF.ZIndex=19 T.corner(ringF,999)
	local rs=Instance.new("UIStroke",ringF) rs.Thickness=4 rs.Color=r.glow
	tw(ringF,0.7,{Size=UDim2.fromOffset(SLOT*2.4,SLOT*2.4)}) tw(rs,0.7,{Transparency=1}) game.Debris:AddItem(ringF,0.8)
	stampSound(r.order)
end
function addToBook(id)
	local ok,msg=CA:InvokeServer("book",id)
	if ok then stamp(id)
	else local toast=RS:FindFirstChild("LocalToast") if toast then toast:Fire("Can't add that",tostring(msg),T.Coral) end end
end
info.addB.MouseButton1Click:Connect(function() if selected then addToBook(selected) end end)

-- ===================== open / close =====================
local isOpen=false
local function close()
	if not isOpen then return end isOpen=false
	tw(dim,0.2,{BackgroundTransparency=1})
	tw(scale,0.18,{Scale=baseScale()*0.85}).Completed:Connect(function() if not isOpen then gui.Enabled=false end end)
	sound("Click",0.6,0.4)
end
local function open(stampId)
	if isOpen then if stampId then stamp(stampId) end return end
	if player.PlayerGui:FindFirstChild("IntroGui") then return end
	isOpen=true gui.Enabled=true
	if stampId then selected=stampId end
	refreshAll()
	dim.BackgroundTransparency=1 tw(dim,0.25,{BackgroundTransparency=0.4})
	scale.Scale=baseScale()*0.7 tw(scale,0.4,{Scale=baseScale()},Enum.EasingStyle.Back)
	-- cover swings open: shrinks toward the spine, then the pages are revealed
	flap.Visible=true flap.Size=UDim2.fromScale(0.5,1) flap.Position=UDim2.fromScale(0.5,0)
	openSound()
	task.delay(0.18,function()
		tw(flap,0.38,{Size=UDim2.fromScale(0,1)},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Connect(function()
			flap.Visible=false
			if stampId then task.wait(0.1) stamp(stampId) end
		end)
	end)
end
OpenBook.Event:Connect(function() if isOpen then close() else open() end end)
BookStamp.Event:Connect(function(id) open(id) end)
xb.MouseButton1Click:Connect(close)
dim.MouseButton1Click:Connect(close)
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if i.KeyCode==Enum.KeyCode.K then if isOpen then close() else open() end
	elseif i.KeyCode==Enum.KeyCode.Escape and isOpen then close() end
end)
-- keep the open book in sync with the bag / Book
local pend=false
local function bump() if isOpen and not pend then pend=true task.delay(0.2,function() pend=false if isOpen then refreshAll() end end) end end
player:GetAttributeChangedSignal("BagCount"):Connect(bump)

-- animation loop (only while open)
local t=0
RunService.RenderStepped:Connect(function(dt)
	if not isOpen then return end
	t+=dt
	for _,f in ipairs(animators) do f(dt,t) end
	if spin and spin.model and spin.model.Parent then spin.model:PivotTo(spin.cf*CFrame.Angles(0,t*0.6,0)) end
end)
