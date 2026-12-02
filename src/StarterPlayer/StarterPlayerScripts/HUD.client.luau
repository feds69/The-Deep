-- THE DEEP HUD v2: depth gauge, vitals, pearls, left menu, Inventory / Shop / Settings windows
local Players=game:GetService("Players") local RunService=game:GetService("RunService") local TweenService=game:GetService("TweenService") local StarterGui=game:GetService("StarterGui") local UIS=game:GetService("UserInputService")
local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme")) local C=require(RS:WaitForChild("CoralConfig")) local S=require(RS:WaitForChild("ShopConfig"))
local R=RS:WaitForChild("Remotes")
local player=Players.LocalPlayer
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health,false) end)
local function tw(o,t,p,s,d) local x=TweenService:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
local gui=Instance.new("ScreenGui") gui.Name="HUD" gui.ResetOnSpawn=false gui.DisplayOrder=5 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame",gui) root.BackgroundTransparency=1 root.Size=UDim2.fromScale(1,1)
local uiScale=Instance.new("UIScale",root)
local function rescale() local v=workspace.CurrentCamera.ViewportSize uiScale.Scale=math.clamp(math.min(v.X/1280,v.Y/720),0.62,1.15) end
rescale() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

-- ================= DEPTH GAUGE (top centre) =================
local dHold,dCard=T.card(root,UDim2.fromOffset(250,74),UDim2.new(0.5,0,0,8),Vector2.new(0.5,0),T.Navy,22)
local gauge=T.icon(dCard,"depth",86) gauge.AnchorPoint=Vector2.new(0,0.5) gauge.Position=UDim2.new(0,-14,0.5,0)
local needle=gauge:FindFirstChild("Needle",true)
local dLbl=T.text(dCard,"DEPTH",13,T.Muted,T.Body) dLbl.Position=UDim2.fromOffset(80,8) dLbl.Size=UDim2.fromOffset(150,16) dLbl.TextXAlignment=Enum.TextXAlignment.Left
local depthNum=T.title(dCard,"0",34) depthNum.Position=UDim2.fromOffset(80,22) depthNum.Size=UDim2.fromOffset(120,42) depthNum.TextXAlignment=Enum.TextXAlignment.Left
local unit=T.title(dCard,"m",22,T.Aqua) unit.Position=UDim2.fromOffset(104,30) unit.Size=UDim2.fromOffset(150,36) unit.TextXAlignment=Enum.TextXAlignment.Left
local zHold,zCard=T.card(root,UDim2.fromOffset(170,28),UDim2.new(0.5,0,0,74),Vector2.new(0.5,0),T.Coral,14)
local zone=T.title(zCard,"SURFACE",15) zone.Size=UDim2.fromScale(1,1)

-- ================= PEARLS (top right) =================
local pHold,pCard=T.card(root,UDim2.fromOffset(186,56),UDim2.new(0,16,0,8),Vector2.new(0,0),T.Navy,28)
local pIcon=T.icon(pCard,"pearl",50) pIcon.AnchorPoint=Vector2.new(0,0.5) pIcon.Position=UDim2.new(0,2,0.5,0)
local pearlLbl=T.title(pCard,"0",28) pearlLbl.Size=UDim2.new(1,-66,1,0) pearlLbl.Position=UDim2.fromOffset(56,0) pearlLbl.TextXAlignment=Enum.TextXAlignment.Left
-- bag counter (corals carried / bag size)
local bHold,bCard=T.card(root,UDim2.fromOffset(150,56),UDim2.new(0,212,0,8),Vector2.new(0,0),T.Navy,28)
local bIcon=T.icon(bCard,"bag",44) bIcon.AnchorPoint=Vector2.new(0,0.5) bIcon.Position=UDim2.new(0,4,0.5,0)
local bagLbl=T.title(bCard,"0/25",24) bagLbl.Size=UDim2.new(1,-56,1,0) bagLbl.Position=UDim2.fromOffset(52,0) bagLbl.TextXAlignment=Enum.TextXAlignment.Left
local bagSc=Instance.new("UIScale",bHold)
local function paintBag()
	local n,cap=player:GetAttribute("BagCount") or 0,player:GetAttribute("BagCap") or 25
	bagLbl.Text=n.."/"..cap
	bagLbl.TextColor3=n>=cap and Color3.fromRGB(255,120,100) or (n>=cap*0.8 and T.Sun or T.Cream)
end
paintBag() player:GetAttributeChangedSignal("BagCount"):Connect(paintBag) player:GetAttributeChangedSignal("BagCap"):Connect(paintBag)
player:GetAttributeChangedSignal("BagCount"):Connect(function() bagSc.Scale=1.08 tw(bagSc,0.25,{Scale=1},Enum.EasingStyle.Back) end)
do local be=RS:FindFirstChild("BagFullPulse") or Instance.new("BindableEvent") be.Name="BagFullPulse" be.Parent=RS
	be.Event:Connect(function()
		local t0=os.clock() local c c=game:GetService("RunService").RenderStepped:Connect(function()
			local t=os.clock()-t0 if t>0.45 then c:Disconnect() bHold.Rotation=0 return end
			bHold.Rotation=math.sin(t*50)*6*(1-t/0.45)
		end)
	end)
end
bHold.Active=true
local bClick=Instance.new("TextButton",bHold) bClick.BackgroundTransparency=1 bClick.Text="" bClick.Size=UDim2.fromScale(1,1) bClick.ZIndex=20
bClick.MouseButton1Click:Connect(function() local ow=RS:FindFirstChild("OpenWindow") if ow then ow:Fire("Inventory") end end)

-- ================= VITALS (bottom left) =================
local stack=Instance.new("Frame",root) stack.BackgroundTransparency=1 stack.AnchorPoint=Vector2.new(0,1) stack.Position=UDim2.new(0,30,1,-22) stack.Size=UDim2.fromOffset(310,92)
local airBg,airFill,airLbl=T.bar(stack,UDim2.fromOffset(270,34),UDim2.fromOffset(32,4),T.Air,"AIR")
local hpBg,hpFill,hpLbl=T.bar(stack,UDim2.fromOffset(270,34),UDim2.fromOffset(32,52),T.Health,"HEALTH")
T.badge(stack,50,UDim2.fromOffset(28,21),T.Air,"air")
T.badge(stack,50,UDim2.fromOffset(28,69),T.Health,"heart")
-- the depth gauge means nothing in the Coral Arena, and its spot is used by the arena timer
-- v3 (Living Reef): these widgets are now drawn by HUDReef; HUD keeps the windows
local function arenaVis() end
for _,f in ipairs({dHold,zHold,pHold,bHold,stack}) do f.Visible=false end
arenaVis() player:GetAttributeChangedSignal("InArena"):Connect(arenaVis)

-- ================= LEFT MENU =================
local menu=Instance.new("Frame",root) menu.BackgroundTransparency=1 menu.AnchorPoint=Vector2.new(0,0.5) menu.Position=UDim2.new(0,16,0.5,-20) menu.Size=UDim2.fromOffset(86,410)
menu.Visible=false -- v3: the dock is drawn by HUDReef
local ml=Instance.new("UIListLayout",menu) ml.Padding=UDim.new(0,16) ml.SortOrder=Enum.SortOrder.LayoutOrder
local windows={} local openWin=nil

-- ================= WINDOW SYSTEM =================
local dim=Instance.new("TextButton",gui) dim.Text="" dim.AutoButtonColor=false dim.BackgroundColor3=Color3.fromRGB(4,14,30) dim.BackgroundTransparency=1 dim.Size=UDim2.fromScale(1,1) dim.Visible=false dim.ZIndex=20
local function makeWindow(name,title,col,w,h)
	local win=Instance.new("Frame",gui) win.Name=name win.BackgroundTransparency=1 win.AnchorPoint=Vector2.new(0.5,0.5) win.Position=UDim2.fromScale(0.5,0.53) win.Size=UDim2.fromOffset(w or 720,h or 480) win.Visible=false win.ZIndex=30
	local sc=Instance.new("UIScale",win)
	local hh,card=T.card(win,UDim2.fromScale(1,1),UDim2.new(),nil,T.Navy,26)
	-- header ribbon with sunburst
	local rib=T.nameplate(win,title,col or T.Coral)
	local cx,cb=T.button(win,"X",UDim2.fromOffset(50,50),UDim2.new(1,-32,0,-20),T.Coral)
	cb.MouseButton1Click:Connect(function() windows.close() end)
	local tabs=Instance.new("Frame",card) tabs.BackgroundTransparency=1 tabs.Position=UDim2.fromOffset(24,44) tabs.Size=UDim2.new(1,-48,0,48)
	local tl2=Instance.new("UIListLayout",tabs) tl2.FillDirection=Enum.FillDirection.Horizontal tl2.Padding=UDim.new(0,12) tl2.SortOrder=Enum.SortOrder.LayoutOrder
	local body=Instance.new("Frame",card) body.Name="Body" body.BackgroundColor3=T.Deep body.BackgroundTransparency=0.1 body.Position=UDim2.fromOffset(18,102) body.Size=UDim2.new(1,-36,1,-120) T.corner(body,18) T.stroke(body,2,T.Ink,0.2)
	local obj={frame=win,scale=sc,tabs=tabs,body=body,pages={},tabBtns={}}
	function obj:page(id,label,order,iconKind)
		local pg=Instance.new("ScrollingFrame",body) pg.Name=id pg.BackgroundTransparency=1 pg.BorderSizePixel=0 pg.Size=UDim2.new(1,-16,1,-16) pg.Position=UDim2.fromOffset(8,8) pg.ScrollBarThickness=6 pg.ScrollBarImageColor3=T.Aqua pg.CanvasSize=UDim2.new() pg.AutomaticCanvasSize=Enum.AutomaticSize.Y pg.Visible=false
		local pad=Instance.new("UIPadding",pg) pad.PaddingTop=UDim.new(0,8) pad.PaddingLeft=UDim.new(0,8) pad.PaddingRight=UDim.new(0,12) pad.PaddingBottom=UDim.new(0,12)
		self.pages[id]=pg
		if label then
			local th,tb,tlab,tcard,setc=T.button(tabs,"   "..label,UDim2.fromOffset(176,42),UDim2.new(),T.Deep) th.LayoutOrder=order or 1
			if iconKind then local ic=T.icon(tcard,iconKind,32) ic.AnchorPoint=Vector2.new(0,0.5) ic.Position=UDim2.new(0,8,0.5,0) for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=9 end end end
			self.tabBtns[id]=setc
			tb.MouseButton1Click:Connect(function() self:show(id) end)
		end
		return pg
	end
	function obj:show(id)
		for k,pg in pairs(self.pages) do pg.Visible=(k==id) end
		for k,setc in pairs(self.tabBtns) do setc(k==id and T.Aqua or T.Sand) end
		self.current=id if self.onShow then self.onShow(id) end
	end
	windows[name]=obj
	return obj
end
function windows.open(name)
	if openWin==name then windows.close() return end
	if openWin then windows[openWin].frame.Visible=false end
	local o=windows[name] openWin=name
	dim.Visible=true tw(dim,0.2,{BackgroundTransparency=0.45})
	o.frame.Visible=true o.scale.Scale=0.82 tw(o.scale,0.32,{Scale=1},Enum.EasingStyle.Back)
	if o.onOpen then o.onOpen() end
end
function windows.close()
	if not openWin then return end
	local o=windows[openWin] openWin=nil
	tw(dim,0.15,{BackgroundTransparency=1}).Completed:Connect(function() if not openWin then dim.Visible=false end end)
	tw(o.scale,0.15,{Scale=0.85}).Completed:Connect(function() if openWin~=o.frame.Name then o.frame.Visible=false end end)
end
dim.MouseButton1Click:Connect(windows.close)

local function grid(pg,cell) local g=Instance.new("UIGridLayout",pg) g.CellSize=cell or UDim2.fromOffset(206,232) g.CellPadding=UDim2.fromOffset(14,18) g.SortOrder=Enum.SortOrder.LayoutOrder return g end
local function clear(pg) for _,c in ipairs(pg:GetChildren()) do if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end end end
local function emptyState(pg,iconKind,title,sub)
	local f=Instance.new("Frame",pg) f.BackgroundTransparency=1 f.Size=UDim2.new(1,0,0,300) f.LayoutOrder=999
	local ic=T.icon(f,iconKind,120) ic.AnchorPoint=Vector2.new(0.5,0) ic.Position=UDim2.new(0.5,0,0,20)
	local t=T.fancyTitle(f,title,30) t.AnchorPoint=Vector2.new(0.5,0) t.Position=UDim2.new(0.5,0,0,156) t.Size=UDim2.fromOffset(520,36)
	local s=T.text(f,sub,16,T.Muted,T.Body) s.AnchorPoint=Vector2.new(0.5,0) s.Position=UDim2.new(0.5,0,0,196) s.Size=UDim2.fromOffset(480,44) s.TextWrapped=true
	return f
end
-- premium item card
local function itemCard(pg,order,o)
	local h,card=T.card(pg,UDim2.new(),UDim2.new(),nil,T.Blue,18) h.LayoutOrder=order
	local stripe=Instance.new("Frame",card) stripe.BackgroundColor3=o.color or T.Aqua stripe.BorderSizePixel=0 stripe.Size=UDim2.new(1,-16,0,6) stripe.Position=UDim2.fromOffset(8,8) T.corner(stripe,3)
	local plate=Instance.new("Frame",card) plate.BackgroundColor3=Color3.new(1,1,1) plate.BorderSizePixel=0 plate.Position=UDim2.fromOffset(10,18) plate.Size=UDim2.new(1,-20,0,100) T.corner(plate,14)
	local pg2=Instance.new("UIGradient",plate) pg2.Rotation=90 pg2.Color=ColorSequence.new(Color3.fromRGB(70,48,28),Color3.fromRGB(34,22,12))
	plate.ClipsDescendants=true
	T.porthole(plate,o.color or T.Aqua,94)
	local ic=T.icon(plate,o.icon,80) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.5) ic.ZIndex=8
	for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=math.max(d.ZIndex,8) end end
	if o.color and not T.Images[o.icon] then
		local hd=ic:FindFirstChild("Head") if hd then hd.BackgroundColor3=o.color end
		local gem=ic:FindFirstChild("Gem") if gem then gem.BackgroundColor3=o.color end
		for _,l in ipairs(ic:GetChildren()) do if l.Name=="Lens" then l.BackgroundColor3=o.color end end
	end
	local nm=T.title(card,o.name,19) nm.Position=UDim2.fromOffset(8,122) nm.Size=UDim2.new(1,-16,0,24) nm.TextTruncate=Enum.TextTruncate.AtEnd
	local ds=T.text(card,o.sub or "",13,T.Muted,T.Body) ds.Position=UDim2.fromOffset(12,146) ds.Size=UDim2.new(1,-24,0,34) ds.TextWrapped=true ds.TextYAlignment=Enum.TextYAlignment.Top
	local bh,bb,bl
	if o.button then bh,bb,bl=T.button(card,o.button,UDim2.new(1,-24,0,40),UDim2.new(0,12,1,-50),o.buttonColor or T.Coral) end
	if o.badge then local k,kc=T.card(h,UDim2.fromOffset(84,26),UDim2.new(1,6,0,-8),Vector2.new(1,0),T.Coral,13,true) local kl=T.title(kc,o.badge,13) kl.Size=UDim2.fromScale(1,1) kl.ZIndex=9 k.ZIndex=12 end
	if o.count then local k,kc=T.card(h,UDim2.fromOffset(64,30),UDim2.new(1,4,0,-8),Vector2.new(1,0),T.Ink,15,true) local kl=T.title(kc,o.count,17) kl.Size=UDim2.fromScale(1,1) kl.ZIndex=9 end
	-- hover lift
	local hs=Instance.new("UIScale",h)
	card.MouseEnter:Connect(function() tw(hs,0.15,{Scale=1.03},Enum.EasingStyle.Back) end) card.MouseLeave:Connect(function() tw(hs,0.15,{Scale=1}) end)
	return h,bb,bl,bh,card
end
local function owned(id) return player:FindFirstChild("Owned") and player.Owned:FindFirstChild(id)~=nil end
local toastEv=RS:WaitForChild("LocalToast")
local function sfx(n) local s=RS.SFX:FindFirstChild(n) if s then local c=s:Clone() c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,2) end end

-- ---------- BAG ----------
local inv=makeWindow("Inventory","BACKPACK",T.Aqua)
local pgGear=inv:page("Gear","GEAR",1,"pick") grid(pgGear)
local pgItems=inv:page("Items","CORAL",2,"shard_reef") grid(pgItems,UDim2.fromOffset(206,252))
local pgPets=inv:page("Pets","PETS",3,"pets")
local Cat=require(RS:WaitForChild("CoralCatalog"))
local CoralTemplates=RS:WaitForChild("CoralTemplates")
local CA=R:WaitForChild("CoralAction")
-- 3D coral icon (placeholder until each coral gets rendered icon art)
local function coralView(parent,id,size)
	local vp=Instance.new("ViewportFrame") vp.BackgroundTransparency=1 vp.AnchorPoint=Vector2.new(0.5,0.5) vp.Position=UDim2.fromScale(0.5,0.5) vp.Size=UDim2.fromOffset(size,size) vp.ZIndex=8
	vp.Ambient=Color3.fromRGB(170,180,200) vp.LightColor=Color3.new(1,1,1) vp.LightDirection=Vector3.new(-0.4,-1,-0.6)
	local t=CoralTemplates:FindFirstChild(id) or CoralTemplates:FindFirstChild(id.."_1")
	if t then
		local m=t:Clone() m.Parent=vp
		local cf,sz=m:GetBoundingBox() local d=math.max(sz.X,sz.Y,sz.Z)*1.9
		local cam=Instance.new("Camera") cam.FieldOfView=30 cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(d*0.55,d*0.35,d*0.75),cf.Position) cam.Parent=vp vp.CurrentCamera=cam
	end
	vp.Parent=parent
	return vp
end
local sellPlainH,sellPlainB=T.button(inv.frame,"SELL ALL PLAIN CORAL",UDim2.fromOffset(260,42),UDim2.new(0.5,-130,1,-22),T.Coral)
sellPlainH.ZIndex=40
sellPlainB.MouseButton1Click:Connect(function()
	local total,count=R.Sell:InvokeServer()
	if total and total>0 then toastEv:Fire("+"..total.." pearls",count.." plain coral sold to Finn",T.Sun) sfx("Buy")
	else toastEv:Fire("Can't sell here","Bring your coral to Finn's stall on the island",T.Coral) end
end)
local function refreshInventory()
	clear(pgGear) clear(pgItems)
	local n=0
	for _,set in ipairs({{S.Picks,"Pick","pick",function(it) return "Power "..it.power end},{S.Goggles,"Goggles","goggles",function(it) return "+"..it.air.."s air" end}}) do
		for i,it in ipairs(set[1]) do if owned(it.id) then n+=1
			local eq=player:GetAttribute(set[2])==it.id
			local h,b=itemCard(pgGear,n,{icon=(T.Images[set[3].."_"..it.id] and set[3].."_"..it.id or set[3]),color=it.color,name=it.name,sub=set[4](it).."  ·  "..it.desc,button=eq and "EQUIPPED" or "EQUIP",buttonColor=eq and T.Aqua or T.Coral,badge=it.robux and "OP" or nil})
			b.MouseButton1Click:Connect(function() if not eq then R.Equip:InvokeServer(it.id) sfx("Click") refreshInventory() end end)
		end end
	end
	local invF=player:FindFirstChild("Inventory") local any=false
	local list={}
	for _,v in ipairs(invF and invF:GetChildren() or {}) do local sp=Cat.ById[v.Name] if sp and v.Value>0 then table.insert(list,{sp=sp,n=v.Value}) end end
	-- Book corals first (rarest first), then plain coral
	table.sort(list,function(a,b)
		if a.sp.book~=b.sp.book then return a.sp.book end
		local ra,rb=Cat.Rarities[a.sp.rarity].order,Cat.Rarities[b.sp.rarity].order
		if ra~=rb then return ra>rb end
		return a.sp.value>b.sp.value
	end)
	local book=player:FindFirstChild("Book")
	for i,e in ipairs(list) do any=true
		local sp,n=e.sp,e.n local rr=Cat.Rarities[sp.rarity]
		local canBook=sp.book and not (book and book:FindFirstChild(sp.id))
		local sub=(sp.book and sp.rarity or "Plain coral").."  ·  "..sp.value.." pearls each"..(canBook and "\nNot in your Book yet!" or "")
		local h,_,_,_,card=itemCard(pgItems,i,{icon="bag",color=sp.book and rr.color or Color3.fromRGB(150,160,176),name=sp.name,sub=sub,count="x"..n,badge=canBook and "NEW" or nil})
		-- swap the flat icon for the coral itself
		local plate=card:FindFirstChildWhichIsA("Frame",false)
		for _,f in ipairs(card:GetChildren()) do if f:IsA("Frame") and f.ClipsDescendants then plate=f end end
		if plate then for _,d in ipairs(plate:GetChildren()) do if d:IsA("Frame") and d.Name~="Porthole" then d:Destroy() end end coralView(plate,sp.id,92) end
		-- buttons: ADD TO BOOK (if new) + SELL
		local function act(action,amount)
			local ok,a,b=CA:InvokeServer(action,sp.id,amount)
			if ok and action=="book" then
				-- open the Book on that slot and stamp it in
				windows.close() local bs=RS:FindFirstChild("BookStamp") if bs then task.delay(0.2,function() bs:Fire(sp.id) end) end
			elseif ok then toastEv:Fire("+"..a.." pearls","Sold "..b.." "..sp.name,T.Sun) sfx("Buy")
			else toastEv:Fire("Can't do that",tostring(a),T.Coral) end
			task.wait(0.05) refreshInventory()
		end
		if canBook then
			local _,bb=T.button(card,"ADD TO BOOK",UDim2.new(0.62,-14,0,40),UDim2.new(0,10,1,-50),T.Aqua)
			bb.MouseButton1Click:Connect(function() act("book") end)
			local _,sb=T.button(card,"SELL",UDim2.new(0.38,-8,0,40),UDim2.new(0.62,0,1,-50),T.Coral)
			sb.MouseButton1Click:Connect(function() act("sell",1) end)
		else
			local _,sb=T.button(card,n>1 and ("SELL ALL  ("..(n*sp.value)..")") or ("SELL  ("..sp.value..")"),UDim2.new(1,-20,0,40),UDim2.new(0,10,1,-50),T.Coral)
			sb.MouseButton1Click:Connect(function() act("sell",n) end)
		end
	end
	local grid2=pgItems:FindFirstChildOfClass("UIGridLayout")
	if not any then if grid2 then grid2.Parent=nil pgItems:SetAttribute("Grid",true) end emptyState(pgItems,"bag","Your bag is empty","Mine coral with your pick and it'll show up here.")
	elseif not grid2 then grid(pgItems,UDim2.fromOffset(206,252)) end
end
inv.onShow=function(id) sellPlainH.Visible=(id=="Items") end
do emptyState(pgPets,"pets","No pets yet","Befriend sea creatures in the deep and they'll join your pod here.") end
inv.onOpen=function() refreshInventory() inv:show(inv.current or "Items") end

-- ---------- STORE (Robux) ----------
local MPS=game:GetService("MarketplaceService")
local store=makeWindow("Store","STORE",Color3.fromRGB(255,170,60))
local pgPass=store:page("Passes","GAME PASSES",1,"pass_vip") grid(pgPass,UDim2.fromOffset(206,246))
local pgOP=store:page("OP","OP ITEMS",2,"op_trident") grid(pgOP,UDim2.fromOffset(206,246))
local ROBUX_GREEN=Color3.fromRGB(46,196,110)
local function refreshStore()
	clear(pgPass) clear(pgOP)
	for i,p in ipairs(S.Passes) do
		local has=player:GetAttribute("Pass_"..p.key)
		local h,b=itemCard(pgPass,i,{icon=p.icon,color=p.color,name=p.name,sub=p.desc,button=has and "OWNED" or ("R$ "..p.robux),buttonColor=has and T.Aqua or ROBUX_GREEN,badge=nil})
		if not has then b.MouseButton1Click:Connect(function()
			if p.id>0 then MPS:PromptGamePassPurchase(player,p.id) else toastEv:Fire("Coming soon!",p.name.." isn't on sale yet",T.Coral) end end) end
	end
	for i,pr in ipairs(S.Products) do
		local h,b=itemCard(pgOP,i,{icon=pr.icon,color=pr.color,name=pr.name,sub=pr.desc,button="R$ "..pr.robux,buttonColor=ROBUX_GREEN,badge=nil})
		b.MouseButton1Click:Connect(function()
			if pr.id>0 then MPS:PromptProductPurchase(player,pr.id) else toastEv:Fire("Coming soon!",pr.name.." isn't on sale yet",T.Coral) end end)
	end
end
store.onOpen=function() refreshStore() store:show(store.current or "Passes") end

-- ---------- LEILANI'S GEAR SHOP (pearls, opened from her dialogue) ----------
local gear=makeWindow("Gear","GEAR SHOP",T.Coral)
local pgSP=gear:page("Pickaxes","PICKAXES",1,"pick") grid(pgSP,UDim2.fromOffset(206,256))
local pgSG=gear:page("Goggles","GOGGLES",2,"goggles") grid(pgSG,UDim2.fromOffset(206,256))
local pgSB=gear:page("Bags","BAGS",3,"bag") grid(pgSB,UDim2.fromOffset(206,256))
local function refreshGear()
	clear(pgSP) clear(pgSG) clear(pgSB)
	do -- bags: the biggest one you own is used automatically
		local pearls=player:FindFirstChild("leaderstats") and player.leaderstats.Pearls.Value or 0
		local cap=player:GetAttribute("BagCap") or 25
		for i,it in ipairs(S.Bags) do
			local own=it.price==0 or owned(it.id) local inUse=own and it.cap==cap-(player:GetAttribute("BonusBag") or 0)
			local label,col
			if inUse then label,col="IN USE",T.Aqua elseif own then label,col="OWNED",T.Blue elseif pearls>=it.price then label,col="BUY",T.Coral else label,col="LOCKED",Color3.fromRGB(70,92,120) end
			local h,b,l,bh,card=itemCard(pgSB,i,{icon="bag",color=it.color,name=it.name,sub="Holds "..it.cap.."  ·  "..it.desc,button=label,buttonColor=col})
			if not own then
				local pf=Instance.new("Frame",card) pf.BackgroundTransparency=1 pf.Position=UDim2.new(0,0,1,-86) pf.Size=UDim2.new(1,0,0,28)
				local pi=T.icon(pf,"pearl",28) pi.AnchorPoint=Vector2.new(1,0.5) pi.Position=UDim2.new(0.5,-4,0.5,0)
				local pt=T.title(pf,tostring(it.price),21,pearls>=it.price and T.Sun or Color3.fromRGB(255,140,140)) pt.Position=UDim2.new(0.5,2,0,0) pt.Size=UDim2.new(0.5,-4,1,0) pt.TextXAlignment=Enum.TextXAlignment.Left
				b.MouseButton1Click:Connect(function()
					local ok,msg=R.Buy:InvokeServer(it.id)
					if ok then toastEv:Fire(it.name.." unlocked!","You can now carry "..it.cap.." corals",T.Aqua) sfx("Buy")
					else toastEv:Fire(msg or "Can't buy that yet","Sell coral to Finn for pearls",T.Coral) end
					task.wait(0.1) refreshGear()
				end)
			end
		end
	end
	local pearls=player:FindFirstChild("leaderstats") and player.leaderstats.Pearls.Value or 0
	for _,set in ipairs({{S.Picks,pgSP,"pick","Pick",function(it) return "Power "..it.power end},{S.Goggles,pgSG,"goggles","Goggles",function(it) return "+"..it.air.."s air" end}}) do
		local list,pg,kind,attr,stat=set[1],set[2],set[3],set[4],set[5]
		local n=0
		for _,it in ipairs(list) do if not it.robux then n+=1
			local own=owned(it.id) local eq=player:GetAttribute(attr)==it.id
			local label,col
			if eq then label,col="EQUIPPED",T.Aqua elseif own then label,col="EQUIP",T.Blue elseif pearls>=it.price then label,col="BUY",T.Coral else label,col="LOCKED",Color3.fromRGB(70,92,120) end
			local h,b,l,bh,card=itemCard(pg,n,{icon=(T.Images[kind.."_"..it.id] and kind.."_"..it.id or kind),color=it.color,name=it.name,sub=stat(it).."  ·  "..it.desc,button=label,buttonColor=col})
			if not own then
				local pf=Instance.new("Frame",card) pf.BackgroundTransparency=1 pf.Position=UDim2.new(0,0,1,-86) pf.Size=UDim2.new(1,0,0,28)
				local pi=T.icon(pf,"pearl",28) pi.AnchorPoint=Vector2.new(1,0.5) pi.Position=UDim2.new(0.5,-4,0.5,0)
				local pt=T.title(pf,tostring(it.price),21,pearls>=it.price and T.Sun or Color3.fromRGB(255,140,140)) pt.Position=UDim2.new(0.5,2,0,0) pt.Size=UDim2.new(0.5,-4,1,0) pt.TextXAlignment=Enum.TextXAlignment.Left
			end
			b.MouseButton1Click:Connect(function()
				if eq then return end
				if own then R.Equip:InvokeServer(it.id) sfx("Click") refreshGear() return end
				local ok,msg=R.Buy:InvokeServer(it.id)
				if ok then toastEv:Fire(it.name.." unlocked!","Equipped and ready to go",T.Aqua) sfx("Buy")
				else toastEv:Fire(msg or "Can't buy that yet","Sell coral to Finn for pearls",T.Coral) end
				task.wait(0.1) refreshGear()
			end)
		end end
	end
end
gear.onOpen=function() refreshGear() gear:show(gear.current or "Pickaxes") end

-- ---------- SETTINGS ----------
local set=makeWindow("Settings","SETTINGS",T.Blue,620,470)
local pgSet=set:page("Main",nil)
local sl=Instance.new("UIListLayout",pgSet) sl.Padding=UDim.new(0,12) sl.SortOrder=Enum.SortOrder.LayoutOrder
local function toggleRow(order,label,desc,attr,default)
	if player:GetAttribute(attr)==nil then player:SetAttribute(attr,default) end
	local h,card=T.card(pgSet,UDim2.new(1,-6,0,68),UDim2.new(),nil,T.Blue,16) h.LayoutOrder=order
	local t=T.title(card,label,22) t.Position=UDim2.fromOffset(20,9) t.Size=UDim2.new(1,-140,0,28) t.TextXAlignment=Enum.TextXAlignment.Left
	local d=T.text(card,desc,13,T.Muted,T.Body) d.Position=UDim2.fromOffset(20,37) d.Size=UDim2.new(1,-140,0,20) d.TextXAlignment=Enum.TextXAlignment.Left
	local sw=Instance.new("TextButton",card) sw.Text="" sw.AutoButtonColor=false sw.AnchorPoint=Vector2.new(1,0.5) sw.Position=UDim2.new(1,-20,0.5,0) sw.Size=UDim2.fromOffset(78,38) sw.BorderSizePixel=0 T.corner(sw,99) T.stroke(sw,3)
	local knob=Instance.new("Frame",sw) knob.AnchorPoint=Vector2.new(0,0.5) knob.Size=UDim2.fromOffset(30,30) knob.BackgroundColor3=T.Cream knob.BorderSizePixel=0 T.corner(knob,99) T.stroke(knob,2)
	local function paint() local on=player:GetAttribute(attr) tw(sw,0.15,{BackgroundColor3=on and T.Aqua or Color3.fromRGB(40,66,100)}) tw(knob,0.18,{Position=on and UDim2.new(1,-34,0.5,0) or UDim2.new(0,4,0.5,0)},Enum.EasingStyle.Back) end
	paint() sw.MouseButton1Click:Connect(function() player:SetAttribute(attr,not player:GetAttribute(attr)) paint() sfx("Click") end)
end
toggleRow(1,"Music","Chill island beats","SetMusic",true)
toggleRow(2,"Sound Effects","Coral, splashes and UI sounds","SetSFX",true)
toggleRow(3,"Camera Shake","Shake when the shark bites","SetShake",true)
toggleRow(4,"Low Graphics","Turns off underwater haze, glow and particles","SetLowGfx",false)
do local h,b=T.button(pgSet,"NEXT TRACK",UDim2.fromOffset(220,46),UDim2.new(),T.Coral) h.LayoutOrder=5 b.MouseButton1Click:Connect(function() local e=RS:FindFirstChild("NextTrack") if e then e:Fire() end end) end
set.onOpen=function() set:show("Main") end

-- ---------- ADMIN (owner only; the server checks every request) ----------
local adm=makeWindow("Admin","ADMIN",T.Coral,720,480)
local pgAP=adm:page("Picks","PICKAXES",1,"pick") grid(pgAP)
local pgAG=adm:page("Goggles","GOGGLES",2,"goggles") grid(pgAG)
local pgAT=adm:page("Tools","TOOLS",3,"settings")
local atl=Instance.new("UIGridLayout",pgAT) atl.CellSize=UDim2.fromOffset(300,42) atl.CellPadding=UDim2.fromOffset(12,10) atl.SortOrder=Enum.SortOrder.LayoutOrder
local function refreshAdmin()
	clear(pgAP) clear(pgAG)
	for _,set2 in ipairs({{S.Picks,pgAP,"pick","Pick",function(it) return "Power "..it.power end},{S.Goggles,pgAG,"goggles","Goggles",function(it) return "+"..it.air.."s air" end}}) do
		local list,pg,kind,attr,stat=set2[1],set2[2],set2[3],set2[4],set2[5]
		for i,it in ipairs(list) do
			local eq=player:GetAttribute(attr)==it.id
			local icon=T.Images[kind.."_"..it.id] and (kind.."_"..it.id) or kind
			local hh,b=itemCard(pg,i,{icon=icon,color=it.color,name=it.name,sub=stat(it)..(it.robux and "  ·  Robux item" or ""),button=eq and "EQUIPPED" or "EQUIP",buttonColor=eq and T.Aqua or T.Coral,badge=it.robux and "ROBUX" or nil})
			if not eq then b.MouseButton1Click:Connect(function()
				local ok,msg=RS.Remotes.AdminEquip:InvokeServer(it.id)
				toastEv:Fire(ok and "Equipped" or "Admin",ok and msg or tostring(msg),ok and T.Aqua or T.Coral)
				task.wait(0.1) refreshAdmin()
			end) end
		end
	end
end
do
	local acts={{"GIVE 10,000 PEARLS","pearls"},{"REFILL AIR + HEALTH","air"},{"USE AIR LIFT NOW (NO COOLDOWN)","airlift"},{"SPAWN GOLDEN CORAL","golden"},{"GOLDEN CORAL (SOLO ARENA TEST)","golden_solo"},{"START NIGHT TIDE","nighttide"},{"COMPLETE PAGE 1 (TEST)","page1"},{"RESTART TUTORIAL","tutorial"},{"START CORAL RUSH (BATTLE)","rush"},{"GIVE ALL MATERIALS","materials"},{"CRAFT EVERY UPGRADE","craftall"},{"BREW EVERY POTION","brewall"},{"RESET CRAFTS + POTIONS","resetcraft"},{"RESET DAILY SPIN","spinreset"},{"FINISH BREEDING NOW","breedready"},{"UNLOCK REEF II FERRY","ferryunlock"},{"TELEPORT: REEF II","reef2"},{"TELEPORT: SUNKEN RUINS","ruins"},{"TELEPORT: ISLAND","island"}}
	for i,a in ipairs(acts) do
		local hh,b=T.button(pgAT,a[1],UDim2.fromOffset(300,42),UDim2.new(),T.Blue) hh.LayoutOrder=i
		b.MouseButton1Click:Connect(function() local ok,msg=RS.Remotes.AdminAction:InvokeServer(a[2]) toastEv:Fire("Admin",tostring(msg),ok and T.Aqua or T.Coral) end)
	end
end
adm.onOpen=function() refreshAdmin() adm:show(adm.current or "Picks") end
-- entry button inside Settings, only shown to admins
do
	local hh,b=T.button(pgSet,"ADMIN PANEL",UDim2.fromOffset(220,46),UDim2.new(),T.Coral) hh.LayoutOrder=6
	local function vis() hh.Visible=player:GetAttribute("IsAdmin")==true end
	vis() player:GetAttributeChangedSignal("IsAdmin"):Connect(vis)
	b.MouseButton1Click:Connect(function() windows.open("Admin") end)
end

-- ---------- MENU ----------
local function menuButton(order,label,kind,col,key)
	local h,b,l,card=T.button(menu,"",UDim2.fromOffset(86,86),UDim2.new(),col) h.LayoutOrder=order
	local ic=T.icon(card,kind,58) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.42)
	for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=math.max(d.ZIndex,7) end end
	task.spawn(function() local t0=order while ic.Parent do t0+=1/30 ic.Position=UDim2.new(0.5,0,0.42,math.sin(t0*2)*2) task.wait(1/30) end end)
	local t=T.title(card,label,14) t.AnchorPoint=Vector2.new(0.5,1) t.Position=UDim2.new(0.5,0,1,-3) t.Size=UDim2.new(1,0,0,16) t.ZIndex=9
	if key then local k,kc=T.card(h,UDim2.fromOffset(26,24),UDim2.new(1,6,0,-8),Vector2.new(1,0),T.Ink,9,true) local kl=T.text(kc,key,13,T.Cream,T.Body) kl.Size=UDim2.fromScale(1,1) kl.ZIndex=12 for _,d in ipairs(k:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=12 end end end
	return b
end
menuButton(1,"STORE","store",Color3.fromRGB(255,170,60),"G").MouseButton1Click:Connect(function() windows.open("Store") end)
menuButton(2,"BAG","bag",T.Aqua,"B").MouseButton1Click:Connect(function() windows.open("Inventory") end)
do -- BOOK (K): opens the Coral Book (its own script, CoralBook)
	local ob=RS:FindFirstChild("OpenBook") or Instance.new("BindableEvent") ob.Name="OpenBook" ob.Parent=RS
	local bb=menuButton(3,"BOOK","book",T.Coral,"K")
	bb.MouseButton1Click:Connect(function() windows.close() ob:Fire() end)
	-- hand-drawn book icon (brass-cornered navy cover, coral ribbon) until it gets rendered art
	local holderF=bb.Parent
	local card=holderF:FindFirstChild("Card",true) or holderF
	local ic=Instance.new("Frame",card) ic.BackgroundTransparency=1 ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.42) ic.Size=UDim2.fromOffset(46,54) ic.ZIndex=7
	local cov=Instance.new("Frame",ic) cov.Size=UDim2.fromScale(1,1) cov.BackgroundColor3=Color3.fromRGB(26,56,110) cov.BorderSizePixel=0 cov.ZIndex=7 T.corner(cov,6) T.stroke(cov,3,T.Ink)
	local pg=Instance.new("Frame",ic) pg.Position=UDim2.new(1,-4,0,4) pg.Size=UDim2.new(0,5,1,-8) pg.BackgroundColor3=T.Cream pg.BorderSizePixel=0 pg.ZIndex=6
	local sp=Instance.new("Frame",cov) sp.Size=UDim2.new(0,9,1,0) sp.BackgroundColor3=Color3.fromRGB(14,32,70) sp.BorderSizePixel=0 sp.ZIndex=8 T.corner(sp,4)
	local em=Instance.new("Frame",cov) em.AnchorPoint=Vector2.new(0.5,0.5) em.Position=UDim2.fromScale(0.58,0.42) em.Size=UDim2.fromOffset(18,18) em.Rotation=45 em.BackgroundColor3=T.Brass em.BorderSizePixel=0 em.ZIndex=9 T.corner(em,3)
	local rb=Instance.new("Frame",ic) rb.AnchorPoint=Vector2.new(0.5,0) rb.Position=UDim2.new(0.62,0,1,-4) rb.Size=UDim2.fromOffset(7,12) rb.BackgroundColor3=T.Coral rb.BorderSizePixel=0 rb.ZIndex=9
	for _,c in ipairs(card:GetChildren()) do if c~=ic and c:IsA("Frame") and #c:GetChildren()==0 and c.BackgroundTransparency==1 then c:Destroy() end end
	-- progress count on the button
	local k,kc=T.card(holderF,UDim2.fromOffset(46,22),UDim2.new(0,-8,0,-8),Vector2.new(0,0),T.Ink,9,true)
	local kl=T.title(kc,"0/20",12) kl.Size=UDim2.fromScale(1,1) kl.ZIndex=12 for _,d in ipairs(k:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=12 end end k.ZIndex=12
	local function paintN() kl.Text=(player:GetAttribute("BookCount") or 0).."/20" end
	paintN() player:GetAttributeChangedSignal("BookCount"):Connect(paintN)
end
menuButton(4,"SETTINGS","settings",T.Blue).MouseButton1Click:Connect(function() windows.open("Settings") end)
UIS.InputBegan:Connect(function(i,gp) if gp then return end
	if i.KeyCode==Enum.KeyCode.B then windows.open("Inventory") elseif i.KeyCode==Enum.KeyCode.G then windows.open("Store") elseif i.KeyCode==Enum.KeyCode.Escape then windows.close() end end)
local openEv=RS:FindFirstChild("OpenWindow") or Instance.new("BindableEvent",RS) openEv.Name="OpenWindow" openEv.Event:Connect(function(n) windows.open(n) end)
local refreshShop=function() if openWin=="Gear" then refreshGear() end end

-- ================= DATA BINDINGS =================
task.spawn(function()
	local ls=player:WaitForChild("leaderstats") local pv=ls:WaitForChild("Pearls") local shown=pv.Value
	pearlLbl.Text=tostring(shown)
	-- one counter that is kept alive (a loose NumberValue can be garbage-collected mid-tween and freeze the label)
	local nv=Instance.new("NumberValue") nv.Name="PearlCounter" nv.Value=shown nv.Parent=gui
	nv.Changed:Connect(function(v) pearlLbl.Text=tostring(math.floor(v+0.5)) end)
	local cur
	pv.Changed:Connect(function()
		local from,to=shown,pv.Value shown=to
		if cur then cur:Cancel() end
		cur=tw(nv,0.6,{Value=to})
		if to>from then pIcon.Rotation=-15 tw(pIcon,0.4,{Rotation=0},Enum.EasingStyle.Back) end
		if openWin=="Shop" then refreshShop() end
	end)
end)
-- refresh the bag window whenever its contents change (debounced)
do local pendingInv=false
	local function bump() if openWin=="Inventory" and not pendingInv then pendingInv=true task.delay(0.15,function() pendingInv=false if openWin=="Inventory" then refreshInventory() end end) end end
	player:GetAttributeChangedSignal("BagCount"):Connect(bump)
	player:WaitForChild("Book").ChildAdded:Connect(bump)
end
player:GetAttributeChangedSignal("Pick"):Connect(function() if openWin=="Inventory" then refreshInventory() end end)

-- same zone bands as CoralCatalog
local zones={{40,"THE SHALLOWS",T.Coral},{100,"TWILIGHT WALLS",Color3.fromRGB(150,104,230)},{180,"DEEP TRENCH",Color3.fromRGB(40,96,200)},{238,"GLOW CAVES",Color3.fromRGB(40,170,170)},{1e9,"THE BOTTOM",Color3.fromRGB(214,160,50)}}
local airShown,hpShown,needleA,flashT=1,1,-135,0
RunService.Heartbeat:Connect(function(dt)
	local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart") local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	local depth=math.max(0,math.floor(-hrp.Position.Y))
	depthNum.Text=tostring(depth)
	unit.Position=UDim2.fromOffset(84+depthNum.TextBounds.X,30)
	local zc
	if depth<=1 then zone.Text="SURFACE" zc=T.Coral else for _,z in ipairs(zones) do if depth<z[1] then zone.Text=z[2] zc=z[3] break end end end
	zCard.BackgroundColor3=Color3.new(1,1,1) local g=zCard:FindFirstChildOfClass("UIGradient") if g then local h,s,v=zc:ToHSV() g.Color=ColorSequence.new(Color3.fromHSV(h,math.max(0,s-0.1),math.min(1,v+0.15)),zc) end
	needleA=needleA+((-135+math.clamp(depth/240,0,1)*270)-needleA)*math.min(1,dt*5) if needle then needle.Rotation=needleA end
	local b=player:GetAttribute("Breath") or 1 local mb=player:GetAttribute("MaxBreath") or 1
	local a=math.clamp(b/mb,0,1)
	airShown+= (a-airShown)*math.min(1,dt*8) airFill.Size=UDim2.fromScale(airShown,1)
	airLbl.Text=math.ceil(b).."s"
	if a<0.25 then flashT+=dt*7 airFill.BackgroundTransparency=0.35+0.35*math.sin(flashT) else airFill.BackgroundTransparency=0 end
	local h=math.clamp(hum.Health/hum.MaxHealth,0,1)
	hpShown+= (h-hpShown)*math.min(1,dt*8) hpFill.Size=UDim2.fromScale(hpShown,1)
	hpLbl.Text=math.ceil(hum.Health).." / "..math.floor(hum.MaxHealth)
end)
