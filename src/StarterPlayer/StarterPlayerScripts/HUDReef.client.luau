-- HUDReef (Living Reef HUD, v3): pearls + bag capsules, level ring, depth/zone readout with sonar sweep,
-- glass menu dock (STORE / BAG / BOOK / SETTINGS), curved air + health gauges.
-- Only the look lives here: the windows (bag, shops, settings) are still built by HUD, which now hides its own v2 widgets.
-- Rollback: ServerStorage.UI_v1_Backup (and archive/ui_v1 in the repo).
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TS=game:GetService("TweenService")
local RS=game.ReplicatedStorage
local A=require(RS:WaitForChild("UIAssets"))
local L=require(RS:WaitForChild("LevelConfig"))
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera

local C3=Color3.fromRGB
-- House style (30 Nov): "sea-worn pirate log with bioluminescent glow" = barnacled leather + brass frames + parchment ink, cyan glow for anything alive/rare.
-- abyss = dark sea-worn leather, lumePale = brass rim, lume = bioluminescent cyan accent. Glass v2 colours: ServerStorage.UI_v2_Backup.HUDReef
local P={abyss=C3(38,24,14),lume=C3(77,234,255),lumePale=C3(206,160,82),text=C3(250,236,206),muted=C3(206,184,150),
	ink=C3(38,24,14),pearl=C3(255,214,128),gold=C3(255,182,73),warn=C3(222,62,62),health=C3(226,80,80)}
local F_DISPLAY=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Regular)
local F_DATA=Font.new("rbxasset://fonts/families/SpecialElite.json",Enum.FontWeight.Regular)
local F_BODY=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)
local ICON={store=Vector2.new(0,0),bag=Vector2.new(128,0),book=Vector2.new(256,0),settings=Vector2.new(384,0),
	pearl=Vector2.new(0,128),air=Vector2.new(128,128),heart=Vector2.new(256,128),pick=Vector2.new(384,128)}

local function tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
local function new(class,parent,props) local o=Instance.new(class) for k,v in pairs(props or {}) do o[k]=v end o.Parent=parent return o end
local function corner(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
local function label(parent,text,size,color,font,props)
	local l=new("TextLabel",parent,{BackgroundTransparency=1,Text=text,TextSize=size,TextColor3=color,FontFace=font or F_BODY,TextXAlignment=Enum.TextXAlignment.Left})
	for k,v in pairs(props or {}) do l[k]=v end return l
end
local function sprite(parent,which,color,props)
	local r=A.Rect[which]
	local i=new("ImageLabel",parent,{BackgroundTransparency=1,Image=A.UI,ImageRectOffset=r[1],ImageRectSize=r[2],ImageColor3=color or Color3.new(1,1,1),AnchorPoint=Vector2.new(0.5,0.5)})
	for k,v in pairs(props or {}) do i[k]=v end return i
end
local function icon(parent,name,color,size,props)
	local i=new("ImageLabel",parent,{BackgroundTransparency=1,Image=A.Icons,ImageRectOffset=ICON[name],ImageRectSize=Vector2.new(128,128),
		ImageColor3=color or P.text,AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(size,size),Position=UDim2.fromScale(0.5,0.5)})
	for k,v in pairs(props or {}) do i[k]=v end return i
end
local function glass(parent,props)
	local f=new("Frame",parent,{BackgroundColor3=P.abyss,BackgroundTransparency=0.12,BorderSizePixel=0})
	corner(f,999)
	local s=new("UIStroke",f,{Color=P.lumePale,Transparency=0.15,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	new("UIGradient",f,{Rotation=90,Transparency=NumberSequence.new(0.05,0.3)})
	for k,v in pairs(props or {}) do f[k]=v end return f,s
end
local function sonar(parent,pos,color,size)
	local r=sprite(parent,"ring",color,{Position=pos,Size=UDim2.fromOffset(size*0.6,size*0.6),ImageTransparency=0.1,ZIndex=20})
	tw(r,0.8,{Size=UDim2.fromOffset(size*2.2,size*2.2),ImageTransparency=1},Enum.EasingStyle.Quint) game.Debris:AddItem(r,0.9)
end

local gui=new("ScreenGui",player:WaitForChild("PlayerGui"),{Name="HUDReef",ResetOnSpawn=false,DisplayOrder=5,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true})
local root=new("Frame",gui,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
local uiScale=new("UIScale",root)
local function rescale() local v=cam.ViewportSize local k=math.clamp(math.min(v.X/1280,v.Y/720),0.62,1.15) uiScale.Scale=k root.Size=UDim2.fromScale(1/k,1/k) end
rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

-- ================= top-left: pearls, bag, level =================
local pCap=glass(root,{Position=UDim2.fromOffset(18,18),Size=UDim2.fromOffset(150,42)})
sprite(pCap,"glow",P.gold,{Position=UDim2.fromOffset(22,21),Size=UDim2.fromOffset(46,46),ImageTransparency=0.55})
local pIcon=icon(pCap,"pearl",P.pearl,20,{Position=UDim2.fromOffset(22,21)})
local pearlLbl=label(pCap,"0",22,P.pearl,F_DATA,{Position=UDim2.fromOffset(42,0),Size=UDim2.new(1,-50,1,0)})

local bCap,bStroke=glass(root,{Position=UDim2.fromOffset(176,18),Size=UDim2.fromOffset(118,42)})
icon(bCap,"bag",P.lumePale,20,{Position=UDim2.fromOffset(22,21)})
local bagLbl=label(bCap,"0/25",20,P.text,F_DATA,{Position=UDim2.fromOffset(40,0),Size=UDim2.new(1,-46,1,0)})
local bagBtn=new("TextButton",bCap,{BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1,1),ZIndex=5})
bagBtn.MouseButton1Click:Connect(function() local ow=RS:FindFirstChild("OpenWindow") if ow then ow:Fire("Inventory") end end)
local bagSc=new("UIScale",bCap)
local function paintBag()
	local n,cap=player:GetAttribute("BagCount") or 0,player:GetAttribute("BagCap") or 25
	bagLbl.Text=n.."/"..cap
	local full=n>=cap
	bagLbl.TextColor3=full and P.warn or (n>=cap*0.8 and P.pearl or P.text)
	bStroke.Color=full and P.warn or P.lumePale bStroke.Transparency=full and 0 or 0.15
end
paintBag()
player:GetAttributeChangedSignal("BagCap"):Connect(paintBag)
player:GetAttributeChangedSignal("BagCount"):Connect(function() paintBag() bagSc.Scale=1.08 tw(bagSc,0.25,{Scale=1},Enum.EasingStyle.Back) end)
do local be=RS:FindFirstChild("BagFullPulse") or new("BindableEvent",RS,{Name="BagFullPulse"})
	be.Event:Connect(function()
		sonar(root,UDim2.fromOffset(235,39),P.warn,60)
		local t0=os.clock() local c c=RunService.RenderStepped:Connect(function()
			local t=os.clock()-t0 if t>0.45 then c:Disconnect() bCap.Rotation=0 return end
			bCap.Rotation=math.sin(t*50)*5*(1-t/0.45)
		end)
	end)
end

-- level ring + title + XP
local lvl=new("Frame",root,{BackgroundTransparency=1,Position=UDim2.fromOffset(18,70),Size=UDim2.fromOffset(260,46)})
local lvGlow=sprite(lvl,"glow",P.lume,{Position=UDim2.fromOffset(23,23),Size=UDim2.fromOffset(70,70),ImageTransparency=0.7})
local lvOrb=new("Frame",lvl,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(23,23),Size=UDim2.fromOffset(42,42),BackgroundColor3=P.abyss,BackgroundTransparency=0.3,BorderSizePixel=0})
corner(lvOrb,999) new("UIStroke",lvOrb,{Color=P.lume,Thickness=2,Transparency=0.1})
local lvT=label(lvOrb,"1",18,P.text,F_DATA,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
local titleL=label(lvl,"BEACH PADDLER",13,P.text,F_DISPLAY,{Position=UDim2.fromOffset(54,4),Size=UDim2.fromOffset(200,16)})
local xpBg=new("Frame",lvl,{Position=UDim2.fromOffset(54,26),Size=UDim2.fromOffset(150,4),BackgroundColor3=P.lumePale,BackgroundTransparency=0.82,BorderSizePixel=0}) corner(xpBg,2)
local xpFill=new("Frame",xpBg,{Size=UDim2.fromScale(0,1),BackgroundColor3=P.lume,BorderSizePixel=0}) corner(xpFill,2)
local xpL=label(lvl,"0 / 100",11,P.muted,F_DATA,{Position=UDim2.fromOffset(210,19),Size=UDim2.fromOffset(60,16)})
local lastLv
local function paintLevel()
	local lv=player:GetAttribute("Level") or 1 local xp=player:GetAttribute("XP") or 0 local need=player:GetAttribute("XPNeed") or L.xpFor(lv)
	local ti=L.titleFor(lv)
	lvT.Text=tostring(lv) titleL.Text=string.upper(ti.name)
	local f=lv>=L.MaxLevel and 1 or math.clamp(xp/need,0,1)
	tw(xpFill,0.35,{Size=UDim2.fromScale(f,1)})
	xpL.Text=lv>=L.MaxLevel and "MAX" or (xp.." / "..need)
	if lastLv and lv>lastLv then sonar(lvl,UDim2.fromOffset(23,23),P.lume,46) lvGlow.ImageTransparency=0.2 tw(lvGlow,1.2,{ImageTransparency=0.7}) end
	lastLv=lv
end
for _,a in ipairs({"Level","XP","XPNeed"}) do player:GetAttributeChangedSignal(a):Connect(paintLevel) end
paintLevel()

-- ================= top-centre: depth + zone =================
local depthF=new("Frame",root,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,12),Size=UDim2.fromOffset(240,74)})
local arcTrack=new("ImageLabel",depthF,{BackgroundTransparency=1,Image=A.Icons,ImageRectOffset=Vector2.new(0,256),ImageRectSize=Vector2.new(512,256),
	ImageColor3=P.lumePale,ImageTransparency=0.82,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,0),Size=UDim2.fromOffset(180,90)})
local depthNum=label(depthF,"0",30,P.lumePale,F_DATA,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,14),Size=UDim2.fromOffset(200,32),TextXAlignment=Enum.TextXAlignment.Center})
local zoneL=label(depthF,"SURFACE",12,P.lume,F_DISPLAY,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,48),Size=UDim2.fromOffset(240,16),TextXAlignment=Enum.TextXAlignment.Center})
local sweep=new("Frame",depthF,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,68),Size=UDim2.fromOffset(200,2),BackgroundColor3=P.lume,BorderSizePixel=0})
local sweepG=new("UIGradient",sweep,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.45,1),NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)}),Offset=Vector2.new(-1,0)})
local function zoneSweep() sweepG.Offset=Vector2.new(-0.6,0) tw(sweepG,0.9,{Offset=Vector2.new(0.6,0)},Enum.EasingStyle.Sine) end
local function arenaVis() depthF.Visible=player:GetAttribute("InArena")~=true end
arenaVis() player:GetAttributeChangedSignal("InArena"):Connect(arenaVis)

-- ================= left: menu dock =================
local dock=new("Frame",root,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,20,0.5,10),Size=UDim2.fromOffset(80,360)})
new("UIListLayout",dock,{Padding=UDim.new(0,14),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center})
local function orb(order,name,text,key,onClick)
	local h=new("Frame",dock,{BackgroundTransparency=1,Size=UDim2.fromOffset(80,78),LayoutOrder=order})
	local glow=sprite(h,"glow",P.lume,{Position=UDim2.fromOffset(40,28),Size=UDim2.fromOffset(96,96),ImageTransparency=1})
	local o,st=glass(h,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,0),Size=UDim2.fromOffset(56,56)})
	local ic=icon(o,name,P.lumePale,30)
	local tl=label(h,text,11,P.text,F_DISPLAY,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,0),Size=UDim2.fromOffset(80,14),TextXAlignment=Enum.TextXAlignment.Center})
	new("UIStroke",tl,{Color=P.abyss,Transparency=0.45,Thickness=1.5})
	if key then
		local k=new("Frame",o,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(1,-4,0,4),Size=UDim2.fromOffset(18,18),BackgroundColor3=P.abyss,BackgroundTransparency=0.15,BorderSizePixel=0})
		corner(k,999) new("UIStroke",k,{Color=P.lumePale,Transparency=0.6,Thickness=1})
		label(k,key,10,P.lumePale,F_DATA,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
	end
	local b=new("TextButton",h,{BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1,1),ZIndex=5})
	local sc=new("UIScale",o)
	b.MouseEnter:Connect(function() tw(sc,0.15,{Scale=1.08}) tw(glow,0.2,{ImageTransparency=0.6}) tw(ic,0.2,{ImageColor3=P.lume}) tw(st,0.2,{Transparency=0}) end)
	b.MouseLeave:Connect(function() tw(sc,0.15,{Scale=1}) tw(glow,0.25,{ImageTransparency=1}) tw(ic,0.25,{ImageColor3=P.lumePale}) tw(st,0.25,{Transparency=0.15}) end)
	b.MouseButton1Click:Connect(function()
		sonar(h,UDim2.fromOffset(40,28),P.lume,56)
		local s=RS:FindFirstChild("SFX") and RS.SFX:FindFirstChild("Click") if s then local c=s:Clone() c.PlaybackSpeed=1.2 c.Parent=cam c:Play() game.Debris:AddItem(c,2) end
		onClick()
	end)
	return h,o
end
local function openWin(n) local ow=RS:FindFirstChild("OpenWindow") if ow then ow:Fire(n) end end
orb(1,"store","STORE","G",function() openWin("Store") end)
orb(2,"bag","BAG","B",function() openWin("Inventory") end)
local _,bookOrb=orb(3,"book","BOOK","K",function() local ob=RS:FindFirstChild("OpenBook") if ob then ob:Fire() end end)
do -- Book progress chip
	local c=new("Frame",bookOrb,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,2,0,4),Size=UDim2.fromOffset(34,16),BackgroundColor3=P.lume,BorderSizePixel=0})
	corner(c,999)
	local cl=label(c,"0/20",10,P.ink,F_DATA,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center})
	local function paint() cl.Text=(player:GetAttribute("BookCount") or 0).."/20" end
	paint() player:GetAttributeChangedSignal("BookCount"):Connect(paint)
end
orb(4,"settings","SETTINGS",nil,function() openWin("Settings") end)

-- ================= bottom-left: air + health gauges =================
local function gauge(x,iconName,color)
	local g=new("Frame",root,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,x,1,-18),Size=UDim2.fromOffset(120,66)})
	local track=new("ImageLabel",g,{BackgroundTransparency=1,Image=A.Icons,ImageRectOffset=Vector2.new(0,256),ImageRectSize=Vector2.new(512,256),ImageColor3=color,ImageTransparency=0.82,Size=UDim2.fromOffset(120,60)})
	local fill=track:Clone() fill.ImageTransparency=0 fill.Parent=g
	local grad=new("UIGradient",fill)
	local ic=icon(g,iconName,color,18,{Position=UDim2.fromOffset(60,30)})
	local v=label(g,"",16,P.text,F_DATA,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-2),Size=UDim2.fromOffset(120,18),TextXAlignment=Enum.TextXAlignment.Center})
	return {g=g,fill=fill,grad=grad,ic=ic,v=v,shown=1,color=color}
end
local function setArc(gg,f)
	f=math.clamp(f,0,1)
	local x=(1-math.cos(math.pi*f))/2
	if f<=0.002 then gg.fill.Visible=false return end gg.fill.Visible=true
	if f>=0.998 then gg.grad.Transparency=NumberSequence.new(0) return end
	x=math.clamp(x,0.003,0.997)
	gg.grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(x-0.002,0),NumberSequenceKeypoint.new(x,1),NumberSequenceKeypoint.new(1,1)})
end
local air=gauge(20,"air",P.lume)
local hp=gauge(150,"heart",P.health)

-- ================= live updates =================
task.spawn(function()
	local pv=player:WaitForChild("leaderstats"):WaitForChild("Pearls") local shown=pv.Value
	pearlLbl.Text=tostring(shown)
	local nv=new("NumberValue",gui,{Name="PearlCounter",Value=shown})
	nv.Changed:Connect(function(v) pearlLbl.Text=tostring(math.floor(v+0.5)) end)
	local cur
	pv.Changed:Connect(function()
		local from,to=shown,pv.Value shown=to
		if cur then cur:Cancel() end
		cur=tw(nv,0.6,{Value=to})
		if to>from then pIcon.Size=UDim2.fromOffset(28,28) tw(pIcon,0.4,{Size=UDim2.fromOffset(20,20)},Enum.EasingStyle.Back) end
	end)
end)

local zones={{40,"THE SHALLOWS"},{100,"TWILIGHT WALLS"},{180,"DEEP TRENCH"},{238,"GLOW CAVES"},{1e9,"THE BOTTOM"}}
local lastZone,flashT="",0
RunService.Heartbeat:Connect(function(dt)
	local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart") local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	local depth=math.max(0,math.floor(-hrp.Position.Y))
	depthNum.Text=depth.." m"
	local zn="SURFACE"
	if depth>1 then for _,z in ipairs(zones) do if depth<z[1] then zn=z[2] break end end end
	if zn~=lastZone then zoneL.Text=zn if lastZone~="" then zoneSweep() end lastZone=zn end
	local b=player:GetAttribute("Breath") or 1 local mb=player:GetAttribute("MaxBreath") or 1
	local a=math.clamp(b/mb,0,1)
	air.shown+=(a-air.shown)*math.min(1,dt*8) setArc(air,air.shown)
	air.v.Text=math.ceil(b).."s"
	local low=a<0.25
	if low then flashT+=dt*7 end
	local ac=low and P.warn or P.lume
	air.fill.ImageColor3=ac air.ic.ImageColor3=ac air.fill.ImageTransparency=low and (0.3+0.3*math.sin(flashT)) or 0
	local h=math.clamp(hum.Health/hum.MaxHealth,0,1)
	hp.shown+=(h-hp.shown)*math.min(1,dt*8) setArc(hp,hp.shown)
	hp.v.Text=tostring(math.ceil(hum.Health))
end)

-- hide during the intro, and hide the old level card (LevelUI keeps its XP popups and banners)
task.spawn(function()
	local pg=player:WaitForChild("PlayerGui")
	gui.Enabled=false pg:WaitForChild("IntroGui",4)
	while pg:FindFirstChild("IntroGui") do gui.Enabled=false task.wait(0.25) end
	gui.Enabled=true
end)
task.spawn(function()
	local lu=player:WaitForChild("PlayerGui"):WaitForChild("LevelUI",20)
	local card=lu and lu:WaitForChild("LevelCard",10)
	if card then card.Visible=false card:GetPropertyChangedSignal("Visible"):Connect(function() card.Visible=false end) end
end)
