-- Gear Shop window: same look as the shop's display wall. Dark navy + purple lattice, every item in a glowing
-- rarity ring with its I-V rank tag, a live 3D model, its stat, price and a Buy / Equip button.
-- Opened by the Gear pad (RS.OpenGearShop) or OpenWindow("Gear").
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService") local RunService=game:GetService("RunService")
local plr=Players.LocalPlayer
local S=require(RS:WaitForChild("ShopConfig"))
local R=RS:WaitForChild("Remotes")
local Models=RS:WaitForChild("GearModels")
local toast=RS:WaitForChild("LocalToast")
local FONT=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Bold)
local NAVY=Color3.fromRGB(14,12,30) local INK=Color3.fromRGB(10,8,24) local LATTICE=Color3.fromRGB(130,60,230)
local RAR={Color3.fromRGB(200,215,235),Color3.fromRGB(60,255,130),Color3.fromRGB(50,140,255),Color3.fromRGB(185,70,255),Color3.fromRGB(255,185,30),Color3.fromRGB(255,45,70)}
local RN={"COMMON","UNCOMMON","RARE","EPIC","LEGENDARY","ROBUX"} local RANK={"I","II","III","IV","V","★"}
local MODEL={coral="coral_pick",shell="shell_pick",pearl="pearl_pick",abyss="abyss_pick",song="song_pick",trident="trident",
	basic="snorkel",clear="clear_goggles",reef="reef_visor",glow="glow_goggles",abyssal="abyssal_helmet_a",
	pouch="mesh_pouch",net="net_bag",satchel="satchel",brass="brass_pack",hauler="deep_hauler"}
local function fmt(n) if n>=1e6 then return (string.format("%.2f",n/1e6):gsub("%.?0+$","")).."M" elseif n>=1e4 then return (string.format("%.1f",n/1e3):gsub("%.0$",""))
	.."K" end
	local s=tostring(math.floor(n)) return s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local function stat(it) if it.category=="Picks" then return "Power "..it.power elseif it.category=="Goggles" then return "+"..it.air.."s air" else return "Holds "..it.cap end end
local TABS={{"PICKAXES","Picks"},{"GOGGLES","Goggles"},{"BAGS","Bags"},{"AIR LIFTS","AirLifts"}}
local LIFTS={{name="Air Lift",model="airlift_basic"},{name="Coral Lift",model="airlift_coral"},{name="Pearl Lift",model="airlift_pearl"},{name="Abyss Lift",model="airlift_abyss"}}

local function new(c,p,props) local o=Instance.new(c) for k,v in pairs(props or {}) do o[k]=v end o.Parent=p return o end
local function corner(o,r) new("UICorner",o,{CornerRadius=r or UDim.new(0,14)}) end
local function stroke(o,c,t) return new("UIStroke",o,{Color=c,Thickness=t or 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function text(p,str,size,col,props) local t=new("TextLabel",p,{BackgroundTransparency=1,Text=str,TextColor3=col or Color3.new(1,1,1),FontFace=FONT,TextScaled=true,Size=size}) for k,v in pairs(props or {}) do t[k]=v end return t end

-- premium currency: iridescent coral pearl + heavy gold price font
local PRICE=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy)
local pearls_={}
local function pearl(parent,px,props)
	local p=new("Frame",parent,{Size=UDim2.fromOffset(px,px),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.08,ZIndex=7})
	for k,v in pairs(props or {}) do p[k]=v end
	corner(p,UDim.new(1,0))
	local g=new("UIGradient",p,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,95,140)),ColorSequenceKeypoint.new(0.25,Color3.fromRGB(255,170,110)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(175,120,255)),ColorSequenceKeypoint.new(0.75,Color3.fromRGB(80,225,235)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,225,140))}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.5,0.12),NumberSequenceKeypoint.new(1,0)})})
	local rim=new("UIStroke",p,{Color=Color3.fromRGB(255,240,250),Thickness=math.max(1,px/18),Transparency=0.15})
	local rg=new("UIGradient",rim,{Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(255,170,200))})
	local core=new("Frame",p,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.55,0.58),Size=UDim2.fromScale(0.62,0.62),BackgroundColor3=Color3.fromRGB(255,120,170),BackgroundTransparency=0.6,ZIndex=8}) corner(core,UDim.new(1,0))
	local shine=new("Frame",p,{Position=UDim2.fromScale(0.2,0.16),Size=UDim2.fromScale(0.3,0.22),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.05,Rotation=-30,ZIndex=9}) corner(shine,UDim.new(1,0))
	local dot=new("Frame",p,{Position=UDim2.fromScale(0.62,0.66),Size=UDim2.fromScale(0.12,0.12),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.35,ZIndex=9}) corner(dot,UDim.new(1,0))
	pearls_[g]=rg
	return p
end
local function goldText(lbl)
	lbl.FontFace=PRICE lbl.TextColor3=Color3.new(1,1,1)
	new("UIGradient",lbl,{Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,250,225)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,214,110)),ColorSequenceKeypoint.new(1,Color3.fromRGB(240,150,60))})})
	local st=new("UIStroke",lbl,{Color=Color3.fromRGB(70,30,10),Thickness=1.5}) st.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
end
local gui=new("ScreenGui",plr:WaitForChild("PlayerGui"),{Name="GearShopUI",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=30,Enabled=false})
local dim=new("Frame",gui,{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,Size=UDim2.fromScale(1,1)})
local panel=new("Frame",gui,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.52),Size=UDim2.fromOffset(980,600),BackgroundColor3=NAVY,ClipsDescendants=true})
corner(panel,UDim.new(0,22)) stroke(panel,LATTICE,4)
local scale=new("UIScale",panel)
local function rescale() local v=workspace.CurrentCamera.ViewportSize scale.Scale=math.min(1,(v.X-40)/980,(v.Y-40)/620) end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale) rescale()
-- purple lattice backdrop
local lat=new("Frame",panel,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=0})
for i=-8,16 do for _,a in ipairs({45,-45}) do
	new("Frame",lat,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(i*80,300),Size=UDim2.fromOffset(2,1600),Rotation=a,BackgroundColor3=LATTICE,BackgroundTransparency=0.72,BorderSizePixel=0,ZIndex=0})
end end
new("UIGradient",lat,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(1,0.85)}),Rotation=90})
-- header
local title=text(panel,"GEAR SHOP",UDim2.fromOffset(420,62),Color3.fromRGB(205,150,255),{Position=UDim2.fromOffset(32,18),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=3})
stroke(title,Color3.fromRGB(70,20,140),3).ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
text(panel,"Walk the reef deeper with better gear",UDim2.fromOffset(420,22),Color3.fromRGB(170,160,210),{Position=UDim2.fromOffset(34,78),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=3})
local purse=new("Frame",panel,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-90,0,26),Size=UDim2.fromOffset(220,48),BackgroundColor3=INK,ZIndex=3}) corner(purse,UDim.new(1,0)) stroke(purse,RAR[5],2)
local purseT=text(purse,"0",UDim2.new(1,-24,0.7,0),RAR[5],{Position=UDim2.new(0,12,0.15,0),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=4})
pearl(purse,36,{Position=UDim2.fromOffset(8,6)}) goldText(purseT)
local close=new("TextButton",panel,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-24,0,26),Size=UDim2.fromOffset(48,48),BackgroundColor3=Color3.fromRGB(60,20,50),Text="X",TextColor3=Color3.new(1,1,1),FontFace=FONT,TextScaled=true,ZIndex=4,AutoButtonColor=true})
corner(close,UDim.new(1,0)) stroke(close,RAR[6],2)
-- tabs
local tabBar=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(32,116),Size=UDim2.new(1,-64,0,46),ZIndex=3})
new("UIListLayout",tabBar,{SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,12)})
-- card row
local row=new("ScrollingFrame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(20,178),Size=UDim2.new(1,-40,1,-196),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ScrollingDirection=Enum.ScrollingDirection.X,ScrollBarThickness=6,ScrollBarImageColor3=LATTICE,BorderSizePixel=0,ZIndex=3})
new("UIListLayout",row,{SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,14),HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center})
new("UIPadding",row,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})

local spinning={}
RunService.RenderStepped:Connect(function()
	local t=os.clock()
	for g,rg in pairs(pearls_) do if g.Parent then g.Rotation=(t*40)%360 g.Offset=Vector2.new(math.sin(t*1.3)*0.15,0) rg.Rotation=(-t*60)%360 else pearls_[g]=nil end end
	if not gui.Enabled then return end
	for vp,d in pairs(spinning) do if vp.Parent then d.cam.CFrame=CFrame.Angles(0,t*0.8+d.ph,0)*CFrame.new(0,math.sin(t*1.6+d.ph)*0.06*d.r,d.r*2.3) else spinning[vp]=nil end end
end)
local function viewport(parent,modelName)
	local vp=new("ViewportFrame",parent,{BackgroundTransparency=1,Size=UDim2.fromScale(0.86,0.86),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Ambient=Color3.fromRGB(170,160,200),LightColor=Color3.new(1,1,1),LightDirection=Vector3.new(-0.5,-0.7,-1),ZIndex=6})
	local src=Models:FindFirstChild(modelName) if not src then return end
	local m=src:Clone() m:PivotTo(CFrame.new()) local cf,sz=m:GetBoundingBox() m:PivotTo(CFrame.new(-cf.Position)) m.Parent=vp
	local r=math.max(sz.X,sz.Y,sz.Z)*0.55
	local cam=new("Camera",vp,{FieldOfView=40}) vp.CurrentCamera=cam
	spinning[vp]={cam=cam,r=r,ph=math.random()*6}
	return vp
end
local current="Picks"
local refresh
local function card(spec)
	local t=spec.tier local col=RAR[t]
	local c=new("Frame",row,{Size=UDim2.fromOffset(142,382),BackgroundColor3=INK,BackgroundTransparency=0.15,ZIndex=4,LayoutOrder=spec.order})
	corner(c,UDim.new(0,18)) local cs=stroke(c,col,spec.equipped and 4 or 2) if not spec.equipped then cs.Transparency=0.4 end
	local ring=new("Frame",c,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,14),Size=UDim2.fromOffset(120,120),BackgroundColor3=Color3.fromRGB(8,6,20),ZIndex=5})
	corner(ring,UDim.new(1,0)) stroke(ring,col,3+t)
	local glow=new("Frame",ring,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.25,1.25),BackgroundColor3=col,BackgroundTransparency=0.86-t*0.02,ZIndex=4}) corner(glow,UDim.new(1,0))
	viewport(ring,spec.model)
	local tg=new("Frame",c,{Position=UDim2.fromOffset(8,146),Size=UDim2.new(1,-16,0,50),BackgroundColor3=Color3.fromRGB(8,6,20),ZIndex=5}) corner(tg,UDim.new(0.3,0)) stroke(tg,col,2)
	text(tg,RANK[t],UDim2.fromScale(0.24,0.9),col,{Position=UDim2.fromScale(0.02,0.05),ZIndex=6})
	text(tg,spec.name,UDim2.fromScale(0.72,0.5),Color3.new(1,1,1),{Position=UDim2.fromScale(0.27,0.06),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
	text(tg,RN[t],UDim2.fromScale(0.72,0.36),col,{Position=UDim2.fromScale(0.27,0.56),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6})
	text(c,spec.stat or "",UDim2.new(1,-16,0,24),Color3.fromRGB(200,195,230),{Position=UDim2.fromOffset(8,206),ZIndex=5})
	text(c,spec.desc or "",UDim2.new(1,-16,0,42),Color3.fromRGB(150,140,190),{Position=UDim2.fromOffset(8,232),TextWrapped=true,ZIndex=5,FontFace=Font.new("rbxasset://fonts/families/GothamSSm.json")})
	if spec.pearlPrice then
		local h=new("Frame",c,{BackgroundTransparency=1,Position=UDim2.fromOffset(8,278),Size=UDim2.new(1,-16,0,32),ZIndex=5})
		new("UIListLayout",h,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
		pearl(h,26,{LayoutOrder=1})
		local pl=text(h,spec.priceText,UDim2.fromOffset(0,28),Color3.new(1,1,1),{AutomaticSize=Enum.AutomaticSize.X,TextScaled=false,TextSize=24,LayoutOrder=2,ZIndex=6})
		goldText(pl) if spec.affordable==false then pl.UIGradient.Color=ColorSequence.new(Color3.fromRGB(255,170,170),Color3.fromRGB(220,70,90)) end
	else
		local pl=text(c,spec.priceText or "",UDim2.new(1,-16,0,28),spec.btnColor==RAR[6] and RAR[6] or Color3.new(1,1,1),{Position=UDim2.fromOffset(8,280),ZIndex=5}) pl.FontFace=PRICE
	end
	local b=new("TextButton",c,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-12),Size=UDim2.new(1,-20,0,44),Text=spec.button,TextScaled=true,FontFace=FONT,TextColor3=Color3.new(1,1,1),BackgroundColor3=spec.btnColor or col,AutoButtonColor=true,ZIndex=6})
	corner(b,UDim.new(0.4,0)) new("UIPadding",b,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8)}) stroke(b,Color3.new(1,1,1),1).Transparency=0.6
	if spec.disabled then b.AutoButtonColor=false b.BackgroundTransparency=0.55 b.TextTransparency=0.3 end
	if spec.onClick and not spec.disabled then b.MouseButton1Click:Connect(spec.onClick) end
	c.Size=UDim2.fromOffset(142,0) TS:Create(c,TweenInfo.new(0.25+spec.order*0.04,Enum.EasingStyle.Back),{Size=UDim2.fromOffset(142,382)}):Play()
end
local function buy(it)
	local ok,msg=R.Buy:InvokeServer(it.id)
	if ok then toast:Fire(it.name.." unlocked!",stat(it),RAR[5]) local s=RS:FindFirstChild("SFX") and RS.SFX:FindFirstChild("Buy") if s then local c=s:Clone() c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,2) end
	else toast:Fire(msg or "Can't buy that","Sell coral for more pearls",RAR[6]) end
	task.wait(0.1) refresh()
end
refresh=function()
	for _,c in ipairs(row:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	spinning={}
	local pearls=(plr:FindFirstChild("leaderstats") and plr.leaderstats.Pearls.Value) or 0
	purseT.Text=fmt(pearls)
	for _,b in ipairs(tabBar:GetChildren()) do if b:IsA("TextButton") then local on=b.Name==current b.BackgroundColor3=on and LATTICE or INK b.TextColor3=on and Color3.new(1,1,1) or Color3.fromRGB(170,160,210) end end
	if current=="AirLifts" then
		for i,l in ipairs(LIFTS) do card({tier=i+1,order=i,name=l.name,model=l.model,stat="Rise faster",desc="Upgraded air bladders for quicker escapes.",priceText="COMING SOON",button="SOON",disabled=true}) end
		return
	end
	local list=S[current] local owned=plr:FindFirstChild("Owned")
	local eq=current=="Picks" and plr:GetAttribute("Pick") or current=="Goggles" and plr:GetAttribute("Goggles") or nil
	for i,it in ipairs(list) do
		local t=it.robux and 6 or math.min(i,5)
		local has=(it.price==0 and not it.robux) or (owned and owned:FindFirstChild(it.id))
		local spec={tier=t,order=i,name=it.name,model=MODEL[it.id] or "",stat=stat(it),desc=it.desc,equipped=(eq==it.id)}
		if it.robux then
			spec.priceText="ROBUX" spec.button=has and (eq==it.id and "EQUIPPED" or "EQUIP") or "GET" spec.btnColor=RAR[6]
			spec.onClick=function() if has then R.Equip:InvokeServer(it.id) refresh() else gui.Enabled=false local ow=RS:FindFirstChild("OpenWindow") if ow then ow:Fire("Store") end end end
			card(spec)
			if it.id=="abyssal" then local s2=table.clone(spec) s2.name="Abyssal Helmet II" s2.model="abyssal_helmet_b" s2.order=i+0.5 s2.equipped=false card(s2) end
		elseif has then
			spec.priceText="OWNED"
			if current=="Bags" then spec.button="OWNED" spec.disabled=true
			elseif eq==it.id then spec.button="EQUIPPED" spec.disabled=true
			else spec.button="EQUIP" spec.onClick=function() R.Equip:InvokeServer(it.id) refresh() end end
		else
			spec.priceText=fmt(it.price) spec.pearlPrice=true spec.affordable=pearls>=it.price
			spec.button=pearls>=it.price and "BUY" or "NEED MORE" spec.btnColor=pearls>=it.price and Color3.fromRGB(40,170,90) or Color3.fromRGB(70,40,80)
			spec.onClick=function() buy(it) end
		end
		if not it.robux then card(spec) end
	end
end
for i,tb in ipairs(TABS) do
	local b=new("TextButton",tabBar,{Name=tb[2],Size=UDim2.fromOffset(190,46),Text=tb[1],TextScaled=true,FontFace=FONT,TextColor3=Color3.new(1,1,1),BackgroundColor3=INK,LayoutOrder=i,ZIndex=4})
	corner(b,UDim.new(0.4,0)) stroke(b,LATTICE,2) new("UIPadding",b,{PaddingTop=UDim.new(0,9),PaddingBottom=UDim.new(0,9)})
	b.MouseButton1Click:Connect(function() current=tb[2] refresh() end)
end
local function open(tab)
	if tab then current=tab end
	gui.Enabled=true panel.Position=UDim2.fromScale(0.5,0.58) TS:Create(panel,TweenInfo.new(0.3,Enum.EasingStyle.Back),{Position=UDim2.fromScale(0.5,0.52)}):Play()
	refresh()
	pcall(function() R:FindFirstChild("Tutorial"):InvokeServer("gearOpened") end)
end
local function shut() gui.Enabled=false spinning={} end
close.MouseButton1Click:Connect(shut)
dim.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then shut() end end)
UIS.InputBegan:Connect(function(i) if gui.Enabled and i.KeyCode==Enum.KeyCode.Escape then shut() end end)
local ev=RS:FindFirstChild("OpenGearShop") or Instance.new("BindableEvent") ev.Name="OpenGearShop" ev.Parent=RS
ev.Event:Connect(open)
plr:GetAttributeChangedSignal("Pick"):Connect(function() if gui.Enabled then refresh() end end)
plr:GetAttributeChangedSignal("Goggles"):Connect(function() if gui.Enabled then refresh() end end)
task.spawn(function() local ls=plr:WaitForChild("leaderstats") ls:WaitForChild("Pearls").Changed:Connect(function() if gui.Enabled then purseT.Text=fmt(ls.Pearls.Value) end end) end)
