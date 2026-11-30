-- CoralBook v3: a sea-worn pirate log (barnacled leather cover, torn parchment, brass portholes, wax seals) of real coral photos.
-- Locked corals show as a grey photo; once added to the Book the photo blooms into full colour.
-- Pages: ◀ ▶ (Page 1 = The First Reef; pages 2-5 show each uncharted coral individually).
-- Open with K or the BOOK button (RS.OpenBook). RS.BookStamp:Fire(id) opens it and stamps a coral in.
-- v1 (brass/paper book) is kept disabled in ServerStorage.UI_v1_Backup.
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local RS=game.ReplicatedStorage
local Cat=require(RS:WaitForChild("CoralCatalog"))
local A=require(RS:WaitForChild("UIAssets"))
local R=RS:WaitForChild("Remotes")
local CA=R:WaitForChild("CoralAction")
local SFX=RS:WaitForChild("SFX")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera

local function ev(name) local e=RS:FindFirstChild(name) or Instance.new("BindableEvent") e.Name=name e.Parent=RS return e end
local OpenBook,BookStamp=ev("OpenBook"),ev("BookStamp")

local C3=Color3.fromRGB
-- v3 "sea-worn pirate log" palette (the glass v2 palette is in ServerStorage.UI_v2_Backup / archive/ui_v2)
local P={abyss=C3(40,26,16),deep=C3(11,47,74),shelf=C3(21,94,117),lume=C3(150,32,34),lumeSoft=C3(122,72,32),lumePale=C3(112,80,46),
	text=C3(52,32,16),muted=C3(110,84,56),ink=C3(250,236,206),brass=C3(196,150,72)}
local RAR={Common=C3(191,216,224),Uncommon=C3(77,234,255),Rare=C3(255,115,181),Epic=C3(195,137,255),Legendary=C3(255,182,73)}
local RORDER={"Common","Uncommon","Rare","Epic","Legendary"}
local RINK={Common=C3(96,84,70),Uncommon=C3(22,110,118),Rare=C3(176,42,98),Epic=C3(112,58,176),Legendary=C3(176,108,12)} -- rarity colours as ink on parchment
local F_DISPLAY=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Regular)
local F_BODY=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)
local F_ITALIC=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Regular,Enum.FontStyle.Italic)
local F_DATA=Font.new("rbxasset://fonts/families/SpecialElite.json",Enum.FontWeight.Regular)
local PAGES=5

local function tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
local function sound(name,pitch,vol,delay)
	task.delay(delay or 0,function()
		local s=SFX:FindFirstChild(name) local c
		if s then c=s:Clone() else c=Instance.new("Sound") c.SoundId=name end
		c.PlaybackSpeed=pitch or 1 c.Volume=vol or 0.5 c.Parent=cam c:Play() game.Debris:AddItem(c,3)
	end)
end
local function openSound()
	sound("rbxasset://sounds/swoosh.wav",0.55,0.35)
	sound("rbxasset://sounds/electronicpingshort.wav",0.7,0.25,0.12)
	sound("rbxasset://sounds/electronicpingshort.wav",1.05,0.22,0.3)
end
local function stampSound(order)
	sound("rbxasset://sounds/electronicpingshort.wav",0.8+order*0.08,0.4)
	sound("Buy",0.9+order*0.06,0.45,0.1)
	if order>=4 then sound("rbxasset://sounds/electronicpingshort.wav",1.5,0.35,0.3) end
end

-- ---------- helpers
local function new(class,parent,props) local o=Instance.new(class) for k,v in pairs(props or {}) do o[k]=v end o.Parent=parent return o end
local function corner(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
local function label(parent,text,size,color,font,props)
	local l=new("TextLabel",parent,{BackgroundTransparency=1,Text=text,TextSize=size,TextColor3=color,FontFace=font or F_BODY,TextXAlignment=Enum.TextXAlignment.Left})
	for k,v in pairs(props or {}) do l[k]=v end return l
end
local function sprite(parent,which,color,props) -- glow / ring / shaft from the UI atlas
	local r=A.Rect[which]
	local i=new("ImageLabel",parent,{BackgroundTransparency=1,Image=A.UI,ImageRectOffset=r[1],ImageRectSize=r[2],ImageColor3=color or Color3.new(1,1,1),AnchorPoint=Vector2.new(0.5,0.5)})
	for k,v in pairs(props or {}) do i[k]=v end return i
end
local function tile(img,index) -- 5x5 atlas of 204px tiles
	local i=(index-1)%25
	img.ImageRectOffset=Vector2.new((i%5)*204,math.floor(i/5)*204) img.ImageRectSize=Vector2.new(204,204)
end
local function glassPanel(parent,props)
	local f=new("Frame",parent,{BackgroundColor3=P.abyss,BackgroundTransparency=1,BorderSizePixel=0}) -- v3: the parchment is the page
	new("UIGradient",f,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.1),NumberSequenceKeypoint.new(1,0.35)})})
	for k,v in pairs(props or {}) do f[k]=v end return f
end
local function pillButton(parent,text,primary)
	local b=new("TextButton",parent,{AutoButtonColor=false,Text="",BackgroundColor3=primary and P.lume or P.abyss,BackgroundTransparency=primary and 0 or 0.4,BorderSizePixel=0})
	corner(b,999)
	if primary then sprite(b,"glow",P.lume,{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(1.4,0,2.6,0),ImageTransparency=0.55,ZIndex=0})
	else new("UIStroke",b,{Color=P.lumePale,Transparency=0.55,Thickness=1.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	local l=label(b,text,15,primary and P.ink or P.text,F_DISPLAY,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=2})
	local s=new("UIScale",b)
	b.MouseEnter:Connect(function() tw(s,0.15,{Scale=1.05}) end) b.MouseLeave:Connect(function() tw(s,0.15,{Scale=1}) end)
	return b,l
end

-- ---------- layout
local gui=new("ScreenGui",player:WaitForChild("PlayerGui"),{Name="CoralBook",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=30,Enabled=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local dim=new("TextButton",gui,{Text="",AutoButtonColor=false,BackgroundColor3=P.abyss,BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
local holder=new("Frame",gui,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(1060,640)})
local scale=new("UIScale",holder)
local function baseScale() local v=cam.ViewportSize return math.clamp(math.min(v.X/1160,v.Y/720),0.5,1.1) end

-- the water behind the glass
-- barnacled leather cover with a torn, water-stained parchment spread on top
local back=new("ImageLabel",holder,{Size=UDim2.fromScale(1,1),BackgroundColor3=P.abyss,Image=A.BookCover,ScaleType=Enum.ScaleType.Stretch,ClipsDescendants=true})
corner(back,26) new("UIStroke",back,{Color=C3(20,12,6),Transparency=0.2,Thickness=3})
new("ImageLabel",back,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.page[1],ImageRectSize=A.PaperRect.page[2],Position=UDim2.fromOffset(14,12),Size=UDim2.new(1,-28,1,-24)})
new("ImageLabel",back,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.compass[1],ImageRectSize=A.PaperRect.compass[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.79,0,0.31,0),Size=UDim2.fromOffset(330,330),ImageTransparency=0.82,Rotation=12})
local shafts={}
for i=1,0 do -- v3: no light shafts on paper
	local s=sprite(back,"shaft",P.lumePale,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.fromScale(0.12+i*0.2,-0.05),Size=UDim2.fromOffset(180,520),Rotation=-14,ImageTransparency=0.82})
	shafts[i]={s=s,ph=i*1.7}
end
local specks={}
for i=1,28 do
	local s=sprite(back,"glow",C3(255,226,160),{Size=UDim2.fromOffset(6,6),ImageTransparency=0.3})
	specks[i]={s=s,x=math.random(),sp=0.02+math.random()*0.05,ph=math.random(),sz=3+math.random()*7}
end

-- header
label(holder,"The Coral Book",36,P.text,F_DISPLAY,{Position=UDim2.fromOffset(44,22),Size=UDim2.fromOffset(400,40)})
local kicker=label(holder,"PAGE 1  ·  THE FIRST REEF",13,P.lumeSoft,F_DISPLAY,{Position=UDim2.fromOffset(42,60),Size=UDim2.fromOffset(400,18)})
local barBg=new("Frame",holder,{Position=UDim2.fromOffset(330,36),Size=UDim2.fromOffset(170,6),BackgroundColor3=P.lumePale,BackgroundTransparency=0.82,BorderSizePixel=0}) corner(barBg,3)
local barFill=new("Frame",barBg,{Size=UDim2.fromScale(0,1),BackgroundColor3=P.lume,BorderSizePixel=0}) corner(barFill,3)
sprite(barFill,"glow",P.lume,{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.fromScale(1,0.5),Size=UDim2.fromOffset(28,28),ImageTransparency=0.3})
local count=label(holder,"0/20",18,P.text,F_DATA,{Position=UDim2.fromOffset(510,26),Size=UDim2.fromOffset(80,26)})
local closeB=new("TextButton",holder,{AutoButtonColor=false,Text="X",TextSize=18,TextColor3=P.text,FontFace=F_DISPLAY,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-24,0,22),Size=UDim2.fromOffset(42,42),BackgroundColor3=P.abyss,BackgroundTransparency=0.4,BorderSizePixel=0})
corner(closeB,999) new("UIStroke",closeB,{Color=P.lumePale,Transparency=0.55,Thickness=1.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})

-- left: the grid (glass)
local gridPanel=glassPanel(holder,{Position=UDim2.fromOffset(28,92),Size=UDim2.fromOffset(560,470)})
for ri,rar in ipairs(RORDER) do
	local y=8+(ri-1)*91
	sprite(gridPanel,"glow",RAR[rar],{Position=UDim2.fromOffset(26,y+44),Size=UDim2.fromOffset(16,16)})
	label(gridPanel,rar,17,RINK[rar],F_DISPLAY,{Position=UDim2.fromOffset(38,y+36),Size=UDim2.fromOffset(100,16)})
end
local cells={}
for i=1,20 do
	local ri=math.floor((i-1)/4)+1 local col=(i-1)%4
	local b=new("TextButton",gridPanel,{Text="",AutoButtonColor=false,BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(190+col*98,8+(ri-1)*91+44),Size=UDim2.fromOffset(80,80)})
	local sc=new("UIScale",b)
	local glow=sprite(b,"glow",Color3.new(1,1,1),{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.9,1.9),ImageTransparency=1})
	local ring=sprite(b,"ring",Color3.new(1,1,1),{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.32,1.32),ImageTransparency=1})
	local well=new("ImageLabel",b,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.well[1],ImageRectSize=A.PaperRect.well[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.3,1.3)})
	local grey=new("ImageLabel",b,{Size=UDim2.fromScale(1,1),BackgroundColor3=P.abyss,Image=A.BookGrey})
	corner(grey,999)
	local colour=new("ImageLabel",b,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image=A.BookColour,ImageTransparency=1})
	corner(colour,999)
	local edge=new("UIStroke",grey,{Color=P.lumePale,Transparency=1,Thickness=1.2})
	new("ImageLabel",b,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.porthole[1],ImageRectSize=A.PaperRect.porthole[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.24,1.24),Rotation=math.random(0,359)})
	local seal=new("ImageLabel",b,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.seal[1],ImageRectSize=A.PaperRect.seal[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(1,-6,1,-6),Size=UDim2.fromOffset(34,34),Rotation=math.random(-25,25),Visible=false})
	local q=label(b,"?",30,P.lumePale,F_DISPLAY,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=0.35})
	local badge=new("TextButton",b,{AutoButtonColor=false,Text="ADD",TextSize=12,FontFace=F_DISPLAY,TextColor3=P.ink,BackgroundColor3=P.lume,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,1,-2),Size=UDim2.fromOffset(50,20),BorderSizePixel=0,Visible=false})
	corner(badge,999)
	local sel=new("Frame",b,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(1,8,1,8),Visible=false})
	corner(sel,22) new("UIStroke",sel,{Color=P.lume,Thickness=2,Transparency=0.1})
	cells[i]={b=b,sc=sc,glow=glow,ring=ring,grey=grey,colour=colour,edge=edge,q=q,badge=badge,sel=sel,seal=seal}
end

-- page nav
local prevB=new("TextButton",holder,{AutoButtonColor=false,Text="◀",TextSize=16,TextColor3=P.text,FontFace=F_BODY,Position=UDim2.fromOffset(220,574),Size=UDim2.fromOffset(38,38),BackgroundColor3=P.abyss,BackgroundTransparency=0.35,BorderSizePixel=0})
corner(prevB,999) new("UIStroke",prevB,{Color=P.lumePale,Transparency=0.5,Thickness=1.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
local pageL=label(holder,"PAGE 1 / 5",14,P.text,F_DATA,{Position=UDim2.fromOffset(262,574),Size=UDim2.fromOffset(110,38),TextXAlignment=Enum.TextXAlignment.Center})
local nextB=prevB:Clone() nextB.Text="▶" nextB.Position=UDim2.fromOffset(376,574) nextB.Parent=holder

-- right: the entry
local entry=glassPanel(holder,{Position=UDim2.fromOffset(606,92),Size=UDim2.fromOffset(426,520)})
local bigGlow=sprite(entry,"glow",Color3.new(1,1,1),{Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(420,420),ImageTransparency=1})
local bigRing=sprite(entry,"ring",Color3.new(1,1,1),{Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(300,300),ImageTransparency=1})
local bigGrey=new("ImageLabel",entry,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(250,250),BackgroundColor3=P.abyss,Image=A.BookGrey})
corner(bigGrey,999)
local bigColour=new("ImageLabel",entry,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(250,250),BackgroundTransparency=1,Image=A.BookColour,ImageTransparency=1})
corner(bigColour,999)
new("ImageLabel",entry,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.porthole[1],ImageRectSize=A.PaperRect.porthole[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(312,312)})
local bigQ=label(entry,"?",72,P.lumePale,F_DISPLAY,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(100,100),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=0.4})
local nameL=label(entry,"",26,P.text,F_DISPLAY,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,300),Size=UDim2.fromOffset(400,32),TextXAlignment=Enum.TextXAlignment.Center})
local chip=new("Frame",entry,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,336),Size=UDim2.fromOffset(110,22),BackgroundTransparency=1})
corner(chip,999) local chipStroke=new("UIStroke",chip,{Thickness=1.3})
local chipL=label(chip,"",11,P.text,F_DISPLAY,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
local function dataRow(y,key)
	label(entry,key,11,P.muted,F_DISPLAY,{Position=UDim2.fromOffset(44,y),Size=UDim2.fromOffset(90,18)})
	return label(entry,"",15,P.text,F_DATA,{Position=UDim2.fromOffset(140,y-1),Size=UDim2.fromOffset(250,20)})
end
local whereV,pickV,valueV=dataRow(372,"GROWS"),dataRow(396,"PICK"),dataRow(420,"VALUE")
local loreL=label(entry,"",14,P.muted,F_ITALIC,{Position=UDim2.fromOffset(44,446),Size=UDim2.fromOffset(340,40),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top})
local addB=pillButton(entry,"ADD TO BOOK",true) addB.AnchorPoint=Vector2.new(0.5,1) addB.Position=UDim2.new(0.5,0,1,-18) addB.Size=UDim2.fromOffset(200,40)
local statusL=label(entry,"",13,P.muted,F_DISPLAY,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-28),Size=UDim2.fromOffset(380,20),TextXAlignment=Enum.TextXAlignment.Center})

-- ---------- state
local ZONENAME={Any="Any depth",Shallows="The Shallows",Twilight="Twilight Walls",Trench="Deep Trench",GlowCaves="Glow Caves",Bottom="The Bottom"}
local COND={cave=" · caves",night=" · Night Tide",shark=" · shark waters"}
local PICKNAME={[1]="Coral Pick",[2]="Shell Pick",[3]="Pearl Pick",[5]="Abyss Pick",[8]="Song Pick"}
local function inBook(id) return player:FindFirstChild("Book") and player.Book:FindFirstChild(id)~=nil end
local function inBag(id) local v=player:FindFirstChild("Inventory") and player.Inventory:FindFirstChild(id) return v and v.Value>0 end
local pageNo,selected=1,1
local isOpen=false
local animT=0

local function setEntry(i)
	selected=i
	for k,c in ipairs(cells) do c.sel.Visible=(k==i) end
	if pageNo==1 then
		local sp=Cat.Book[i] local rc=RAR[sp.rarity] local o=table.find(RORDER,sp.rarity)
		local found=inBook(sp.id)
		bigGrey.Image=A.BookGrey tile(bigGrey,i) tile(bigColour,i)
		bigColour.ImageTransparency=found and 0 or 1
		bigQ.Visible=not found
		bigGlow.ImageColor3=rc bigGlow.ImageTransparency=found and (0.75-o*0.08) or 1
		bigRing.ImageColor3=rc bigRing.ImageTransparency=(found and o==5) and 0.35 or 1
		nameL.Text=found and string.upper(sp.name) or "UNKNOWN"
		chipL.Text=string.upper(sp.rarity) chipL.TextColor3=RINK[sp.rarity] chipStroke.Color=RINK[sp.rarity]
		whereV.Text=(ZONENAME[sp.zone] or sp.zone)..(COND[sp.condition or ""] or "")
		pickV.Text=PICKNAME[sp.minPower] or ("Power "..sp.minPower)
		valueV.Text=sp.value.." pearls" valueV.TextColor3=C3(150,98,18)
		loreL.Text=found and ("\""..sp.fact.."\"") or ("Hint: "..sp.hint)
		local canAdd=not found and inBag(sp.id)
		addB.Visible=canAdd
		statusL.Visible=not canAdd
		statusL.Text=found and "IN YOUR BOOK" or "NOT FOUND YET"
		statusL.TextColor3=found and P.lume or P.muted
	else
		local rar=RORDER[math.floor((i-1)/4)+1]
		bigGrey.Image=A.BookFuture tile(bigGrey,(pageNo-2)*20+i)
		bigColour.ImageTransparency=1 bigQ.Visible=true
		bigGlow.ImageTransparency=1 bigRing.ImageTransparency=1
		nameL.Text="UNCHARTED"
		chipL.Text=string.upper(rar) chipL.TextColor3=RINK[rar] chipStroke.Color=RINK[rar]
		whereV.Text="Beyond the First Reef" pickV.Text="???" valueV.Text="???" valueV.TextColor3=P.text
		loreL.Text=player:GetAttribute("Page1Done") and "More of the ocean is coming soon." or "Complete Page 1 to start charting this page."
		addB.Visible=false statusL.Visible=true statusL.Text="PAGE "..pageNo.." IS LOCKED" statusL.TextColor3=P.muted
	end
end

local function drawCell(i)
	local c=cells[i]
	if pageNo==1 then
		local sp=Cat.Book[i] local rc=RAR[sp.rarity] local o=table.find(RORDER,sp.rarity)
		local found=inBook(sp.id)
		c.grey.Image=A.BookGrey tile(c.grey,i) tile(c.colour,i)
		c.colour.ImageTransparency=found and 0 or 1
		c.q.Visible=not found
		c.edge.Color=found and rc or P.lumePale c.edge.Transparency=found and 0.25 or 0.75
		c.glow.ImageColor3=rc c.glow.ImageTransparency=(found and o>=2) and (0.8-o*0.07) or 1
		c.ring.ImageColor3=rc c.ring.ImageTransparency=(found and o==5) and 0.4 or 1
		c.badge.Visible=(not found) and inBag(sp.id)
		c.seal.Visible=found
		c.found,c.order=found,o
	else
		c.grey.Image=A.BookFuture tile(c.grey,(pageNo-2)*20+i)
		c.colour.ImageTransparency=1 c.q.Visible=false c.seal.Visible=false
		c.edge.Color=P.lumePale c.edge.Transparency=1
		c.glow.ImageTransparency=1 c.ring.ImageTransparency=1 c.badge.Visible=false
		c.found,c.order=false,0
	end
end

local function refresh()
	local n=0 for _,sp in ipairs(Cat.Book) do if inBook(sp.id) then n+=1 end end
	count.Text=n.."/"..#Cat.Book
	tw(barFill,0.4,{Size=UDim2.fromScale(n/#Cat.Book,1)})
	local ROMAN={"I","II","III","IV","V"}
	kicker.Text=pageNo==1 and (player:GetAttribute("Page1Done") and "PAGE I  ·  THE FIRST REEF  ·  CHARTED" or "PAGE I  ·  THE FIRST REEF") or ("PAGE "..ROMAN[pageNo].."  ·  UNCHARTED WATERS")
	pageL.Text="PAGE "..pageNo.." / "..PAGES
	prevB.TextTransparency=pageNo==1 and 0.7 or 0 nextB.TextTransparency=pageNo==PAGES and 0.7 or 0
	for i=1,20 do drawCell(i) end
	setEntry(selected)
end

local function flip(d)
	local np=math.clamp(pageNo+d,1,PAGES) if np==pageNo then return end
	pageNo=np sound("rbxasset://sounds/swoosh.wav",1.2,0.25)
	gridPanel.Position=UDim2.fromOffset(28+(d>0 and 30 or -30),92)
	refresh()
	tw(gridPanel,0.3,{Position=UDim2.fromOffset(28,92)},Enum.EasingStyle.Quint)
end
prevB.MouseButton1Click:Connect(function() flip(-1) end)
nextB.MouseButton1Click:Connect(function() flip(1) end)

-- ---------- stamp: grey photo blooms into colour
local function sonar(parent,pos,color,size)
	local r=sprite(parent,"ring",color,{Position=pos,Size=UDim2.fromOffset(size*0.6,size*0.6),ImageTransparency=0.1,ZIndex=20})
	tw(r,0.9,{Size=UDim2.fromOffset(size*2.4,size*2.4),ImageTransparency=1},Enum.EasingStyle.Quint) game.Debris:AddItem(r,1)
end
local function stamp(id)
	local i for k,sp in ipairs(Cat.Book) do if sp.id==id then i=k end end
	if not i then return end
	pageNo=1 selected=i refresh()
	local c=cells[i] local sp=Cat.Book[i] local rc=RAR[sp.rarity] local o=table.find(RORDER,sp.rarity)
	c.colour.ImageTransparency=1 c.q.Visible=false bigColour.ImageTransparency=1 bigQ.Visible=false
	tw(c.colour,1.1,{ImageTransparency=0},Enum.EasingStyle.Sine)
	tw(bigColour,1.4,{ImageTransparency=0},Enum.EasingStyle.Sine)
	c.sc.Scale=1.25 tw(c.sc,0.6,{Scale=1},Enum.EasingStyle.Back)
	sonar(c.b,UDim2.fromScale(0.5,0.5),rc,80)
	sonar(entry,UDim2.new(0.5,0,0,160),rc,250) task.delay(0.25,function() sonar(entry,UDim2.new(0.5,0,0,160),rc,250) end)
	for k=1,10+o*3 do
		local s=sprite(entry,"glow",rc,{Position=UDim2.new(0.5,0,0,160),Size=UDim2.fromOffset(8,8),ZIndex=21})
		local a=math.random()*math.pi*2 local d=110+math.random()*90
		tw(s,0.9+math.random()*0.5,{Position=UDim2.new(0.5,math.cos(a)*d,0,160+math.sin(a)*d),ImageTransparency=1},Enum.EasingStyle.Quint)
		game.Debris:AddItem(s,1.5)
	end
	stampSound(o)
end
local function addToBook(id)
	local ok,msg=CA:InvokeServer("book",id)
	if ok then stamp(id)
	else local toast=RS:FindFirstChild("LocalToast") if toast then toast:Fire("Can't add that",tostring(msg),RAR.Rare) end end
end
for i,c in ipairs(cells) do
	c.b.MouseButton1Click:Connect(function() setEntry(i) sound("Click",1.2,0.3) end)
	c.b.MouseEnter:Connect(function() tw(c.sc,0.15,{Scale=1.06}) end)
	c.b.MouseLeave:Connect(function() tw(c.sc,0.15,{Scale=1}) end)
	c.badge.MouseButton1Click:Connect(function() if pageNo==1 then addToBook(Cat.Book[i].id) end end)
end
addB.MouseButton1Click:Connect(function() if pageNo==1 then addToBook(Cat.Book[selected].id) end end)

-- ---------- open / close
local blur
local function close()
	if not isOpen then return end isOpen=false
	tw(dim,0.2,{BackgroundTransparency=1})
	if blur then tw(blur,0.2,{Size=0}) end
	tw(holder,0.2,{Position=UDim2.new(0.5,0,0.5,24)},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	tw(scale,0.2,{Scale=baseScale()*0.96}).Completed:Connect(function() if not isOpen then gui.Enabled=false if blur then blur:Destroy() blur=nil end end end)
	sound("rbxasset://sounds/swoosh.wav",0.9,0.2)
end
local function open(stampId)
	if isOpen then if stampId then stamp(stampId) end return end
	if player.PlayerGui:FindFirstChild("IntroGui") then return end
	isOpen=true gui.Enabled=true
	if stampId then pageNo=1 for k,sp in ipairs(Cat.Book) do if sp.id==stampId then selected=k end end end
	refresh()
	if not blur then blur=new("BlurEffect",cam,{Name="BookBlur",Size=0}) end
	tw(blur,0.35,{Size=14})
	dim.BackgroundTransparency=1 tw(dim,0.3,{BackgroundTransparency=0.45})
	holder.Position=UDim2.new(0.5,0,0.5,28) scale.Scale=baseScale()*0.97
	tw(holder,0.45,{Position=UDim2.fromScale(0.5,0.5)},Enum.EasingStyle.Back)
	tw(scale,0.45,{Scale=baseScale()},Enum.EasingStyle.Quint)
	sonar(gui,UDim2.fromScale(0.5,0.5),P.lume,500)
	openSound()
	if stampId then task.delay(0.45,function() stamp(stampId) end) end
end
-- ---------- Page 1 complete: the server confirms it (RemoteEvent PageComplete) and we celebrate
do
	local PC=R:WaitForChild("PageComplete",10)
	if PC then PC.OnClientEvent:Connect(function(info)
		task.wait(0.4)
		if not isOpen then open() task.wait(0.6) end
		pageNo=1 refresh()
		local gold=C3(255,196,90)
		local big=sprite(holder,"glow",gold,{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(200,200),ImageTransparency=0.2,ZIndex=30})
		tw(big,1.6,{Size=UDim2.fromOffset(1300,1300),ImageTransparency=1},Enum.EasingStyle.Quint) game.Debris:AddItem(big,1.7)
		for k=0,2 do task.delay(k*0.25,function() sonar(holder,UDim2.fromScale(0.5,0.5),gold,420) end) end
		local seal=new("ImageLabel",holder,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.seal[1],ImageRectSize=A.PaperRect.seal[2],AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.45),Size=UDim2.fromOffset(520,520),Rotation=-18,ImageTransparency=1,ZIndex=31})
		tw(seal,0.35,{Size=UDim2.fromOffset(190,190),ImageTransparency=0},Enum.EasingStyle.Back,Enum.EasingDirection.In)
		local t1=label(holder,"Page I Charted",44,C3(250,236,206),F_DISPLAY,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.72),Size=UDim2.fromOffset(700,56),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=1,ZIndex=32})
		new("UIStroke",t1,{Color=C3(40,22,10),Thickness=3})
		local t2=label(holder,"The First Reef is yours.  +"..tostring(info and info.xp or 0).." XP  ·  Coral Cracker",18,C3(255,226,160),F_BODY,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.8),Size=UDim2.fromOffset(700,26),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=1,ZIndex=32})
		new("UIStroke",t2,{Color=C3(40,22,10),Thickness=2})
		task.delay(0.3,function()
			sound("Hit",0.6,0.7) sound("rbxasset://sounds/electronicpingshort.wav",0.7,0.4,0.1) sound("rbxasset://sounds/electronicpingshort.wav",0.94,0.4,0.45) sound("rbxasset://sounds/electronicpingshort.wav",1.25,0.4,0.8)
			tw(t1,0.5,{TextTransparency=0}) tw(t2,0.5,{TextTransparency=0})
		end)
		task.delay(4.5,function()
			for _,o in ipairs({seal,t1,t2}) do tw(o,0.8,o:IsA("ImageLabel") and {ImageTransparency=1} or {TextTransparency=1}) end
			for _,o in ipairs({t1,t2}) do local s=o:FindFirstChildOfClass("UIStroke") if s then tw(s,0.8,{Transparency=1}) end end
			game.Debris:AddItem(seal,1) game.Debris:AddItem(t1,1) game.Debris:AddItem(t2,1)
		end)
	end) end
	player:GetAttributeChangedSignal("Page1Done"):Connect(function() if isOpen then refresh() end end)
end
OpenBook.Event:Connect(function() if isOpen then close() else open() end end)
BookStamp.Event:Connect(function(id) open(id) end)
closeB.MouseButton1Click:Connect(close)
dim.MouseButton1Click:Connect(close)
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if i.KeyCode==Enum.KeyCode.K then if isOpen then close() else open() end
	elseif isOpen and i.KeyCode==Enum.KeyCode.Escape then close()
	elseif isOpen and (i.KeyCode==Enum.KeyCode.Right or i.KeyCode==Enum.KeyCode.E) then flip(1)
	elseif isOpen and (i.KeyCode==Enum.KeyCode.Left or i.KeyCode==Enum.KeyCode.Q) then flip(-1) end
end)
local pend=false
local function bump() if isOpen and not pend then pend=true task.delay(0.2,function() pend=false if isOpen then refresh() end end) end end
player:GetAttributeChangedSignal("BagCount"):Connect(bump)

-- ---------- living water (only while open)
RunService.RenderStepped:Connect(function(dt)
	if not isOpen then return end
	animT+=dt local t=animT
	for _,s in ipairs(shafts) do s.s.ImageTransparency=0.8+math.sin(t*0.4+s.ph)*0.08 s.s.Rotation=-14+math.sin(t*0.2+s.ph)*3 end
	for _,p in ipairs(specks) do
		local k=(p.ph+t*p.sp)%1
		p.s.Position=UDim2.fromScale(p.x+math.sin(t*0.6+p.ph*6)*0.01,1.02-k*1.05)
		p.s.Size=UDim2.fromOffset(p.sz,p.sz)
		p.s.ImageTransparency=0.35+(k<0.1 and (1-k/0.1)*0.65 or (k>0.85 and (k-0.85)/0.15*0.65 or 0))
	end
	if pageNo==1 then
		for i,c in ipairs(cells) do
			if c.found and c.order>=2 then
				c.glow.ImageTransparency=(0.8-c.order*0.07)+math.sin(t*(1+c.order*0.25)+i)*0.08
				if c.order==5 then c.ring.Rotation=t*20 c.ring.ImageTransparency=0.35+math.sin(t*2+i)*0.15 end
			end
		end
		local sp=Cat.Book[selected]
		if sp and inBook(sp.id) then
			local o=table.find(RORDER,sp.rarity)
			bigGlow.ImageTransparency=(0.75-o*0.08)+math.sin(t*1.4)*0.06
			bigGlow.Size=UDim2.fromOffset(410+math.sin(t*1.1)*14,410+math.sin(t*1.1)*14)
		end
	end
end)
