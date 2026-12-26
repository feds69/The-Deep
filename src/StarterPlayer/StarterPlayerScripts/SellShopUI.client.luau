-- Sell window (E on the Sell pad): one row per coral with - / + (hold to go faster, or type a number), Max, Add to Book,
-- and one Sell button for everything you picked. Always asks "Are you sure?".
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local plr=Players.LocalPlayer
local K=require(RS:WaitForChild("ReefKit")) local Cat=require(RS:WaitForChild("CoralCatalog"))
local R=RS:WaitForChild("Remotes") local CA=R:WaitForChild("CoralAction") RS:WaitForChild("CoralTemplates")
local RORD={Legendary=1,Epic=2,Rare=3,Uncommon=4,Common=5}
local function mult() return (plr:GetAttribute("PearlMult") or 1)*(plr:GetAttribute("PotionPearlMult") or 1)*(plr:GetAttribute("FriendMult") or 1) end
local E E=K.win("Sell","SellShopUI","Sell","coral",1240,754,function(W)
	local p,cut=W.panel,W.cut local purse=K.wallet(W.top)
	local Z=K.scene(p,1,{Position=UDim2.fromOffset(20,98),Size=UDim2.fromOffset(850,636-cut)},{r=12,top=0.4,bottom=0.3,dust=20,seed=4}) K.edge(Z,K.LINE,1.5,0.3)
	local list=K.scroll(Z,{Name="List",Position=UDim2.fromOffset(16,16),Size=UDim2.new(1,-22,1,-32),ZIndex=6}) K.new("UIListLayout",list,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder}) K.new("UIPadding",list,{PaddingTop=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,12),PaddingBottom=UDim.new(0,3)})
	local empty=K.text(Z,"Your bag is empty. Dive and mine some coral!",22,nil,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,Visible=false,ZIndex=7},K.H)
	local L=K.box(p,K.WHITE,12,{Name="Side",Position=UDim2.fromOffset(888,98),Size=UDim2.fromOffset(332,636-cut)}) K.grad(L,K.HEAD.coral[2]:Lerp(K.INK,0.15),K.INK) L.ClipsDescendants=true K.edge(L,K.HEAD.coral[1],2,0.4) K.sprite(L,"glow",Color3.fromRGB(255,190,200),0.45,{Position=UDim2.fromScale(0.5,0.3),Size=UDim2.fromScale(1.7,0.75)})
	local boosts=K.new("Frame",L,{Name="Boosts",BackgroundTransparency=1,Position=UDim2.fromOffset(0,12),Size=UDim2.new(1,0,0,26),ZIndex=4}) K.new("UIListLayout",boosts,{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,6)})
	local function paintBoosts() K.wipe(boosts) for _,b in {{"PearlMult",nil,"2x Pearls",K.GOLD},{"PotionPearlMult",nil,"Potion",K.RAR.Mythic[1]},{"FriendMult",nil,"Friends",K.GREEN}} do local m=plr:GetAttribute(b[1]) or 1 if m>1 then K.tag(boosts,b[3].." +"..math.floor((m-1)*100+0.5).."%",b[4],{ZIndex=5}) end end end
	local bigPearl=K.pearl(L,150-cut*0.6,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,108-cut*0.21),ZIndex=3}) K.text(L,"You'll get",17,K.SOFT,{Position=UDim2.fromOffset(0,40),Size=UDim2.new(1,0,0,26),TextXAlignment=K.MID,ZIndex=3})
	local total=K.text(L,"0",56,nil,{Name="Total",Position=UDim2.fromOffset(0,286-cut),Size=UDim2.new(1,0,0,66),TextXAlignment=K.MID,ZIndex=3},K.H) local countL=K.text(L,"",17,K.SOFT,{Position=UDim2.fromOffset(0,352-cut),Size=UDim2.new(1,0,0,26),TextXAlignment=K.MID,ZIndex=3})
	local q=K.well(L,{Position=UDim2.fromOffset(16,404-cut),Size=UDim2.new(1,-32,0,60),ZIndex=3}) K.text(q,K.isPhone() and "Bag" or "Bag space",14,K.SOFT,{Position=UDim2.fromOffset(14,0),Size=UDim2.fromOffset(90,60),ZIndex=4}) local setBag=K.meter(q,K.GOLD,{Position=UDim2.fromOffset(108,15),Size=UDim2.new(1,-122,0,30),ZIndex=4},14)
	local rows,pickN={},{} local refresh local busy=false local allB,sellB
	local function sum() local w,n=0,0 for _,r in rows do w+=r.sp.value*r.n n+=r.n end return math.floor(w*mult()),n end
	local function anyLeft() for _,r in rows do if r.n<r.have then return true end end return false end
	local function paint() local w,n=sum() total.Text=K.fmt(w) countL.Text=n>0 and ("for "..n.." coral") or "Pick some coral" K.set(sellB,n>0 and ("Sell "..n.." coral") or "Sell",n>0 and K.SEA_BTN or K.QUIET) K.set(allB,(n>0 and not anyLeft()) and "Clear all" or "Select all") end
	-- are you sure?
	local conf=K.new("TextButton",p,{Name="Confirm",Text="",AutoButtonColor=false,BackgroundColor3=K.INK,BackgroundTransparency=0.25,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=40,BorderSizePixel=0}) K.corner(conf,14)
	local cb=K.box(conf,K.PANEL,14,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(500,250),ZIndex=41}) K.edge(cb,K.HEAD.coral[1],2.5,0.3)
	K.text(cb,"Are you sure?",32,nil,{Position=UDim2.fromOffset(28,24),Size=UDim2.new(1,-56,0,42),TextXAlignment=K.MID,ZIndex=42},K.H) local cT=K.text(cb,"",18,K.SOFT,{Position=UDim2.fromOffset(28,76),Size=UDim2.new(1,-56,0,56),TextWrapped=true,TextXAlignment=K.MID,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=42})
	local function doSell()
		if busy then return end busy=true conf.Visible=false
		plr:SetAttribute("HoldPearls",true) -- the counters wait for the flying pearls
		local got,cnt=0,0 if not anyLeft() then local ok,t,n=pcall(function() return R.Sell:InvokeServer() end) if ok and t then got,cnt=t,n or 0 end end
		if got==0 then for id,r in rows do if r.n>0 then local ok,a,b=CA:InvokeServer("sell",id,r.n) if ok then got+=a cnt+=b else K.toast(tostring(a),"",K.RAR.Mythic[1]) break end end end end
		if got>0 then
			K.flyPearls(W.gui,bigPearl,purse,math.clamp(math.floor(cnt*0.8),6,18),function() plr:SetAttribute("HoldPearls",nil) K.sfx("Buy") K.burst(purse,UDim2.fromScale(0.5,0.5),{K.GOLD,K.WHITE,K.HEAD.coral[1]},14,90) end)
			K.toast("+"..K.fmt(got).." pearls","Sold "..cnt.." coral",K.GOLD) task.delay(1.2,function() plr:SetAttribute("HoldPearls",nil) end)
		else plr:SetAttribute("HoldPearls",nil) end
		pickN={} task.wait(0.15) busy=false refresh()
	end
	K.button(cb,"Keep them",K.QUIET,{Name="No",Position=UDim2.new(0,28,1,-92),Size=UDim2.fromOffset(215,64),ZIndex=42},function() conf.Visible=false end,20) K.button(cb,"Yes, sell",K.SEA_BTN,{Name="Yes",Position=UDim2.new(0,257,1,-92),Size=UDim2.fromOffset(215,64),ZIndex=42},doSell,20)
	allB=K.button(L,"Select all",K.QUIET,{Name="All",Position=UDim2.fromOffset(16,478-cut),Size=UDim2.new(1,-32,0,54),ZIndex=4},function() local any=anyLeft() for _,r in rows do r.set(any and r.have or 0) end paint() end,18)
	sellB=K.button(L,"Sell",K.QUIET,{Name="Sell",Position=UDim2.fromOffset(16,546-cut),Size=UDim2.new(1,-32,0,74),ZIndex=4},function() local w,n=sum() if n==0 then return end cT.Text="Sell "..n.." coral for "..K.fmt(w).." pearls. You can't undo this." conf.Visible=true end,25)
	local function hold(b,fn) local tok=0
		b.MouseButton1Down:Connect(function() tok+=1 local my=tok fn(1) local t0=os.clock() task.wait(0.35) while tok==my and b.Parent do local h=os.clock()-t0 fn(h<1.2 and 1 or h<2.4 and 5 or h<3.6 and 25 or 100) task.wait(h<1.2 and 0.12 or 0.07) end end)
		local function stop() tok+=1 end b.MouseButton1Up:Connect(stop) b.MouseLeave:Connect(stop) end
	local by,bh=cut>0 and 12 or 24,cut>0 and 70 or 46 -- taller buttons on phones
	local function row(id,sp,have,order)
		local c=K.RAR[sp.rarity] local f=K.well(list,{Name=id,Size=UDim2.new(1,0,0,94),LayoutOrder=order,ZIndex=6}) f.BackgroundTransparency=0.18
		local glow=K.new("Frame",f,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=7}) K.corner(glow,10) K.edge(glow,c[1],2,0.35)
		local a=K.box(f,K.WHITE,8,{Position=UDim2.fromOffset(9,9),Size=UDim2.fromOffset(76,76),ZIndex=7}) K.back(a,sp.rarity,8,true) K.edge(a,c[1],1.5,0.4) K.coral(a,id,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.92,0.92),ZIndex=8},0.94)
		K.text(f,sp.name,20,nil,{Position=UDim2.fromOffset(102,18),Size=UDim2.fromOffset(220,28),ZIndex=7,TextTruncate=Enum.TextTruncate.AtEnd},K.H) K.text(f,sp.rarity,14,c[1],{Position=UDim2.fromOffset(102,48),Size=UDim2.fromOffset(100,24),ZIndex=7}) K.money(f,K.fmt(sp.value*mult()),15,{Position=UDim2.fromOffset(204,48),Size=UDim2.fromOffset(110,24),ZIndex=7},1)
		local inBook=plr:FindFirstChild("Book") and plr.Book:FindFirstChild(id)
		if inBook then K.text(f,"In your Book",14,K.SOFT,{Position=UDim2.fromOffset(330,24),Size=UDim2.fromOffset(140,46),TextXAlignment=K.MID,ZIndex=7})
		elseif sp.book then K.button(f,"Add to Book",K.HEAD.coral[1],{Name="Book",Position=UDim2.fromOffset(330,by),Size=UDim2.fromOffset(140,bh),ZIndex=7},function() local ok,msg=CA:InvokeServer("book",id) K.toast(ok and "Added to your Coral Book" or tostring(msg),ok and (sp.name..", "..sp.rarity) or "",ok and K.GREEN or K.RAR.Mythic[1]) if ok then K.sfx("Buy") end task.wait(0.1) refresh() end,15) end
		local minus=K.button(f,"-",K.QUIET,{Name="Minus",Position=UDim2.fromOffset(484,by),Size=UDim2.fromOffset(54,bh),ZIndex=7},nil,24) local plus=K.button(f,"+",K.QUIET,{Name="Plus",Position=UDim2.fromOffset(662,by),Size=UDim2.fromOffset(54,bh),ZIndex=7},nil,24)
		local box=K.new("TextBox",f,{Position=UDim2.fromOffset(540,24),Size=UDim2.fromOffset(60,44),BackgroundTransparency=1,FontFace=K.H,TextSize=24,TextColor3=K.WHITE,ClearTextOnFocus=true,TextXAlignment=K.RIGHT,Text="0",ZIndex=7}) K.text(f,"/ "..have,16,K.SOFT,{Position=UDim2.fromOffset(606,24),Size=UDim2.fromOffset(56,46),ZIndex=7})
		local r={sp=sp,have=have,n=0} function r.set(n) r.n=math.clamp(math.floor(n),0,have) pickN[id]=r.n box.Text=tostring(r.n) box.TextColor3=r.n>0 and K.WHITE or K.SOFT glow.Visible=r.n>0 end
		K.button(f,"Max",K.QUIET,{Name="Max",Position=UDim2.fromOffset(724,by),Size=UDim2.fromOffset(72,bh),ZIndex=7},function() r.set(have) paint() end,15)
		hold(minus,function(s) r.set(r.n-s) paint() end) hold(plus,function(s) r.set(r.n+s) paint() end) box.FocusLost:Connect(function() r.set(tonumber((box.Text:gsub("%D",""))) or 0) paint() end)
		rows[id]=r r.set(math.min(pickN[id] or 0,have))
	end
	refresh=function(fresh)
		-- opens with everything picked, except one of each coral your Book still needs
		if fresh then conf.Visible=false pickN={} local ts=plr:GetAttribute("TutorialStep") local learning=ts~=nil and ts~="done" local inv=plr:FindFirstChild("Inventory") local bk=plr:FindFirstChild("Book") if inv then for _,v in inv:GetChildren() do local sp=Cat.ById[v.Name] if sp then pickN[v.Name]=math.max(0,v.Value-((sp.book and not learning and not (bk and bk:FindFirstChild(v.Name))) and 1 or 0)) end end end end
		paintBoosts() K.wipe(list) rows={}
		local items={} local inv=plr:FindFirstChild("Inventory") if inv then for _,v in inv:GetChildren() do local sp=Cat.ById[v.Name] if sp and v.Value>0 then items[#items+1]={v.Name,sp,v.Value} end end end
		table.sort(items,function(a,b) local x,y=RORD[a[2].rarity] or 9,RORD[b[2].rarity] or 9 if x~=y then return x<y end return a[1]<b[1] end)
		for i,e in items do row(e[1],e[2],e[3],i) end empty.Visible=#items==0
		local n,c=plr:GetAttribute("BagCount") or 0,plr:GetAttribute("BagCap") or 25 setBag(n/c,n.." / "..c) paint()
	end
	return refresh
end,180)
local ev=RS:FindFirstChild("OpenSellShop") or Instance.new("BindableEvent") ev.Name="OpenSellShop" ev.Parent=RS ev.Event:Connect(function() E.open(true) end)
