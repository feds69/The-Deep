-- BreedTradeUI: the Breed window (Breeding shop) and the Trade window. The server (Districts) decides everything; this only shows it.
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local plr=Players.LocalPlayer
local K=require(RS:WaitForChild("ReefKit")) local Cat=require(RS:WaitForChild("CoralCatalog")) local R=RS:WaitForChild("Remotes") local Fn=R:WaitForChild("District") local Ev=R:WaitForChild("DistrictEvt") RS:WaitForChild("CoralTemplates")
local RED=K.RAR.Mythic[1] local ORDER={"Common","Uncommon","Rare","Epic","Legendary"}
local function fmtTime(s) s=math.max(0,math.floor(s)) return string.format("%d:%02d",s//60,s%60) end
local function mine(bookOnly) local out={} local inv=plr:FindFirstChild("Inventory") if inv then for _,v in inv:GetChildren() do local sp=Cat.ById[v.Name] if sp and v.Value>0 and (not bookOnly or sp.page==1) then out[#out+1]={sp=sp,n=v.Value} end end end
	table.sort(out,function(a,b) local x,y=Cat.Rarities[a.sp.rarity].order,Cat.Rarities[b.sp.rarity].order if x~=y then return x>y end return a.sp.id<b.sp.id end) return out end
local function strip(p,props) local s=K.scroll(p,props,"X") K.new("UIListLayout",s,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder}) K.new("UIPadding",s,{PaddingLeft=UDim.new(0,4),PaddingTop=UDim.new(0,4),PaddingRight=UDim.new(0,4)}) return s end
local function coralCard(p,sp,order,w,h,cb) return K.card(p,sp.rarity,sp.name,function(b,pr) return K.coral(b,sp.id,pr,0.94) end,{ns=15,vy=0.38,vh=0.62,cb=cb,props={Name=sp.id,LayoutOrder=order,Size=UDim2.fromOffset(w,h),ZIndex=6}}) end
-- shows a list of corals in a strip: {sp=, n=, act=, on=, off=, order=}. Cards stay when the list changes, so their pictures don't blink at every click
local acts=setmetatable({},{__mode="k"})
local function fill(s,list,w,h)
	local keep={}
	for i,e in list do local id=e.sp.id keep[id]=true
		local c=s:FindFirstChild(id) if not c then c=coralCard(s,e.sp,i,w,h,function() local f=acts[s:FindFirstChild(id)] if f then f() end end) end
		c.LayoutOrder=e.order or i acts[c]=e.act K.count(c,e.n) K.ring(c,e.on==true)
		local off=c:FindFirstChild("Off") or K.box(c,K.INK,10,{Name="Off",Size=UDim2.fromScale(1,1),BackgroundTransparency=0.4,ZIndex=12}) off.Visible=e.off==true
	end
	for _,c in s:GetChildren() do if c:IsA("TextButton") and not keep[c.Name] then c:Destroy() end end
end

-- ================= BREED
local TIME={Common=30,Uncommon=60,Rare=120,Epic=240,Legendary=480}
local Breed Breed=K.win("Breed","BreedUI","Breed coral","pink",1240,754,function(W)
	local p,a=W.panel,math.floor(W.cut*0.61) local b2=W.cut-a -- on phones the scene gives up a, the bag strip b2
	local Z=K.scene(p,4,{Position=UDim2.fromOffset(20,98),Size=UDim2.fromOffset(1200,372-a)},{r=12,top=0.55,bottom=0.1,dust=30,seed=6}) K.edge(Z,K.HEAD.pink[1],2,0.4)
	local stage=K.new("Frame",Z,{Name="Stage",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=6}) local title=K.text(p,"Pick two of the same rarity",22,nil,{Position=UDim2.fromOffset(24,480-a),Size=UDim2.fromOffset(600,34)},K.H) local note=K.text(p,"",15,K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-24,0,482-a),Size=UDim2.fromOffset(500,30),TextXAlignment=K.RIGHT})
	local bag=strip(p,{Name="Bag",Position=UDim2.fromOffset(16,516-a),Size=UDim2.fromOffset(1208,226-b2)}) local empty=K.text(p,"No corals to breed. Dive and mine some first!",20,K.SOFT,{Position=UDim2.fromOffset(0,590-a-b2/2),Size=UDim2.new(1,0,0,40),TextXAlignment=K.MID,Visible=false})
	local picked,tok,busy={},0,false local refresh
	local function sign(s,x) K.text(stage,s,60,nil,{Position=UDim2.fromOffset(x,150-a/2),Size=UDim2.fromOffset(86,80),TextXAlignment=K.MID,ZIndex=7},K.H) end
	local function known(id) return plr:FindFirstChild("Book")~=nil and plr.Book:FindFirstChild(id)~=nil end
	-- a card with a chance on it. id = the coral it shows (black until it's in your Book)
	local function chance(x,rar,txt,id,name) local c=K.RAR[rar] local b=K.box(stage,K.WHITE,10,{Position=UDim2.fromOffset(x,78-a*0.18),Size=UDim2.fromOffset(154,220-a*0.72),ZIndex=6}) K.back(b,rar,10,true) K.edge(b,c[1],2,0.4)
		local v=K.coral(b,id or "reef_"..rar:lower(),{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.36),Size=UDim2.fromScale(0.9,0.6),ZIndex=7},0.94) if not (id and known(id)) then v.ImageColor3=Color3.new() end K.shade(b,96,7)
		K.text(b,txt,24,nil,{Position=UDim2.new(0,0,1,-70),Size=UDim2.new(1,0,0,32),TextXAlignment=K.MID,ZIndex=8},K.H) K.text(b,name or rar,15,c[1],{Position=UDim2.new(0,0,1,-38),Size=UDim2.new(1,0,0,22),TextXAlignment=K.MID,ZIndex=8}) end
	local function nothing(x,txt) local q=K.well(stage,{Position=UDim2.fromOffset(x,78-a*0.18),Size=UDim2.fromOffset(154,220-a*0.72),ZIndex=6}) K.text(q,"Nothing",20,K.SOFT,{Size=UDim2.new(1,0,1,-60),TextXAlignment=K.MID,ZIndex=7},K.H) K.text(q,txt,24,nil,{Position=UDim2.new(0,0,1,-70),Size=UDim2.new(1,0,0,32),TextXAlignment=K.MID,ZIndex=8},K.H) end
	local function result(res) -- the new coral, big
		K.wipe(stage)
		if res.fail then K.text(stage,"It came to nothing this time",32,nil,{Position=UDim2.fromOffset(0,110-a/2),Size=UDim2.new(1,0,0,42),TextXAlignment=K.MID,ZIndex=7},K.H) K.text(stage,"A random partner doesn't always work. Two corals of your own always do.",18,K.SOFT,{Position=UDim2.fromOffset(0,158-a/2),Size=UDim2.new(1,0,0,30),TextXAlignment=K.MID,ZIndex=7})
			K.button(stage,"Try again",K.HEAD.pink[1],{Name="Again",AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,212-a/2),Size=UDim2.fromOffset(220,70),ZIndex=7},function() refresh() end,22) K.sfx("close") return end
		K.text(stage,res.hybrid and (res.new and "A new hybrid!" or "You bred a hybrid!") or res.upgraded and "It grew up a rarity!" or "You got a new coral!",32,(res.upgraded or res.new) and K.GOLD or K.WHITE,{Position=UDim2.fromOffset(0,16),Size=UDim2.new(1,0,0,42),TextXAlignment=K.MID,ZIndex=7},K.H)
		local sp=Cat.ById[res.id] local c=coralCard(stage,sp,1,210,270) c.AnchorPoint=Vector2.new(0.5,0.5) c.Position=UDim2.new(0.5,0,0,200-a/2) c.Size=UDim2.fromOffset(120,90) K.D.tw(c,0.5,{Size=UDim2.fromOffset(210,270-a)},Enum.EasingStyle.Back)
		K.button(stage,"Breed again",K.HEAD.pink[1],{Name="Again",Position=UDim2.fromOffset(980,146-a/2),Size=UDim2.fromOffset(200,76),ZIndex=7},function() refresh() end,22) K.sfx(res.new and "success" or "Buy")
		if res.new then K.button(stage,"Add to Book",K.HEAD.coral[1],{Name="Stamp",Position=UDim2.fromOffset(20,146-a/2),Size=UDim2.fromOffset(200,76),ZIndex=7},function() local ok,why=R.CoralAction:InvokeServer("book",res.id) if ok then Breed.close() local e=RS:FindFirstChild("BookStamp") if e then task.delay(0.2,function() e:Fire(res.id) end) end else K.toast("Can't add that",tostring(why),RED) end end,22)
			K.burst(stage,UDim2.new(0.5,0,0,190-a/2),{K.RAR[res.rarity][1],K.WHITE,K.GOLD},36,300) end
	end
	refresh=function()
		tok+=1 local my=tok K.wipe(stage) local until_=plr:GetAttribute("S_BreedUntil") or 0
		if until_>0 then picked={}
			local rar=plr:GetAttribute("S_BreedRarity") or "Common" local pair,luck=plr:GetAttribute("S_BreedPair"),plr:GetAttribute("S_BreedLuck")
			K.text(stage,pair and "Your "..rar.." hybrid is growing" or luck and "Let's see if this partner works" or "Your "..rar.." pair is growing",30,nil,{Position=UDim2.fromOffset(0,20),Size=UDim2.new(1,0,0,42),TextXAlignment=K.MID,ZIndex=7},K.H)
			local v=K.coral(stage,pair or "reef_"..rar:lower(),{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,282-a),Size=UDim2.fromOffset(200,205-a),ZIndex=7},0.94) v.ImageColor3=Color3.new()
			local set,mt=K.meter(stage,K.HEAD.pink[1],{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,300-a),Size=UDim2.fromOffset(460,42),ZIndex=7},17)
			local b=K.button(stage,"Collect",K.HEAD.pink[1],{Name="Collect",AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,288-a),Size=UDim2.fromOffset(260,68),ZIndex=8,Visible=false},function() if busy then return end busy=true local ok,res=Fn:InvokeServer("breed_collect") busy=false if ok then tok+=1 task.wait(0.1) refresh() result(res) else K.toast(tostring(res),"",RED) end end,24)
			task.spawn(function() local tot=TIME[rar] or 60 while my==tok and W.isOpen or my==tok and not W.gui.Enabled do local left=until_-os.time() set(1-left/tot,left>0 and "Ready in "..fmtTime(left) or "Ready!") b.Visible=left<=0 mt.Visible=left>0 v.ImageColor3=left<=0 and not luck and K.WHITE or Color3.new() if left<=0 or not stage.Parent then break end task.wait(0.5) if not W.isOpen then break end end end)
		else
			local A=picked[1] and Cat.ById[picked[1] ] local B=picked[2] and Cat.ById[picked[2] ] local luck,page2=picked[2]=="random",plr:GetAttribute("Page1Done")==true local hy=page2 and A and B and Cat.hybridOf(A.id,B.id)
			for i=1,2 do local s=i==1 and A or B local x=i==1 and 60 or 366 if s then local c=coralCard(stage,s,1,220,280-a,function() table.remove(picked,i) refresh() end) c.Position=UDim2.fromOffset(x,46) else local q=K.well(stage,{Position=UDim2.fromOffset(x,46),Size=UDim2.fromOffset(220,280-a),ZIndex=6}) 				if i==2 and luck then K.text(q,"?",96,K.HEAD.pink[1]:Lerp(K.WHITE,0.3),{Size=UDim2.new(1,0,1,-50),TextXAlignment=K.MID,ZIndex=7},K.H) K.text(q,"Random partner",17,nil,{Position=UDim2.new(0,0,1,-54),Size=UDim2.new(1,0,0,30),TextXAlignment=K.MID,ZIndex=7},K.H) K.new("TextButton",q,{Name="Undo",BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1,1),ZIndex=9}).Activated:Connect(function() picked[2]=nil refresh() end)
				else K.text(q,i==1 and "First coral" or "Second coral",17,K.SOFT,{Size=UDim2.new(1,0,1,i==2 and A and -96 or 0),TextXAlignment=K.MID,ZIndex=7})
					if i==2 and A then K.button(q,"Random partner",K.HEAD.violet[1],{Name="Random",AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-34),Size=UDim2.new(1,-24,0,56),ZIndex=8},function() picked[2]="random" refresh() end,17) K.text(q,"Costs 1 coral, 4 in 10 fail",13,K.SOFT,{Position=UDim2.new(0,0,1,-30),Size=UDim2.new(1,0,0,20),TextXAlignment=K.MID,ZIndex=8}) end end end end
			sign("+",280) sign("=",586)
			if A and luck then if page2 then chance(672,A.rarity,"6 in 10",nil,"Any hybrid") else chance(672,A.rarity,"6 in 10",nil,A.rarity=="Legendary" and "Legendary" or A.rarity.." or up") end nothing(838,"4 in 10")
			elseif hy then chance(755,A.rarity,"Always",hy,known(hy) and Cat.ById[hy].name or "New hybrid")
			elseif A then local i=table.find(ORDER,A.rarity) if i==5 then chance(755,"Legendary","Always") else chance(672,A.rarity,"3 in 4") chance(838,ORDER[i+1],"1 in 4") end else for k=0,1 do local q=K.well(stage,{Position=UDim2.fromOffset(672+k*166,78-a*0.18),Size=UDim2.fromOffset(154,220-a*0.72),ZIndex=6}) K.text(q,"?",50,K.SOFT,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,ZIndex=7},K.H) end end
			local ok=A and (B or luck) K.button(stage,"Breed",ok and K.HEAD.pink[1] or K.QUIET,{Name="Go",Position=UDim2.fromOffset(1014,146-a/2),Size=UDim2.fromOffset(166,76),ZIndex=7},function() if not ok or busy then return end busy=true local good,res=Fn:InvokeServer("breed",picked[1],picked[2]) busy=false if good then K.sfx("Buy") picked={} task.wait(0.1) else K.toast(tostring(res),"",RED) end refresh() end,26) K.text(stage,luck and "Uses 1 coral" or "Uses both corals",14,K.SOFT,{Position=UDim2.fromOffset(1006,228-a/2),Size=UDim2.fromOffset(182,24),TextXAlignment=K.MID,ZIndex=7})
		end
		local growing=until_>0 local first=picked[1] and Cat.ById[picked[1] ] title.Text=growing and "Your corals" or "Pick two of the same rarity" note.Text=growing and "Wait for this pair before you start another" or first and (plr:GetAttribute("Page1Done") and "A different "..first.rarity.." coral makes a hybrid" or "Only "..first.rarity.." can go with this one") or plr:GetAttribute("Page1Done") and "Two different corals make a hybrid" or ""
		local list=mine(true) empty.Visible=#list==0
		for i,e in list do local used=0 for _,id in picked do if id==e.sp.id then used+=1 end end local off=growing or (first and first.rarity~=e.sp.rarity) or e.n-used<=0
			list[i]={sp=e.sp,n=e.n-used,on=used>0,off=off,act=function() if off then return end if #picked<2 then picked[#picked+1]=e.sp.id refresh() end end} end
		fill(bag,list,165,206-b2)
	end
	W.onClose=function() picked={} end
	return refresh
end,180)
plr:GetAttributeChangedSignal("S_BreedUntil"):Connect(function() if Breed.isOpen() and (plr:GetAttribute("S_BreedUntil") or 0)>0 then Breed.refresh() end end)

-- ================= TRADE
local trade={open=false,offer={pearls=0,items={}},state=nil}
local function send() Fn:InvokeServer("trade_set",trade.offer) end
local Trade Trade=K.win("Trade","TradeUI","Trade","teal",1240,754,function(W)
	local p,a=W.panel,math.floor(W.cut*0.61) local b2=W.cut-a -- on phones both offers give up a, the bag strip b2
	local lobby=K.new("Frame",p,{Name="Lobby",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)}) local deal=K.new("Frame",p,{Name="Deal",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false})
	local LZ=K.scene(lobby,2,{Position=UDim2.fromOffset(20,98),Size=UDim2.fromOffset(1200,636-W.cut)},{r=12,top=0.45,bottom=0.3,dust=30,seed=2}) K.edge(LZ,K.LINE,1.5,0.3) K.text(LZ,"Who do you want to trade with?",26,nil,{Position=UDim2.fromOffset(24,18),Size=UDim2.fromOffset(700,38),ZIndex=6},K.H)
	local people=K.scroll(LZ,{Position=UDim2.fromOffset(20,70),Size=UDim2.new(1,-36,1,-90),ZIndex=6}) K.new("UIListLayout",people,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder}) K.new("UIPadding",people,{PaddingTop=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,12)}) local none=K.plate(LZ,{Name="Nobody",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.52),Size=UDim2.fromOffset(600,156),Visible=false,ZIndex=7}) K.text(none,"Nobody here to trade with yet",28,nil,{Position=UDim2.fromOffset(0,32),Size=UDim2.new(1,0,0,36),TextXAlignment=K.MID,ZIndex=8},K.H) K.text(none,"Bring a friend here to swap corals and pearls.",18,K.SOFT,{Position=UDim2.fromOffset(20,78),Size=UDim2.new(1,-40,0,48),TextWrapped=true,TextXAlignment=K.MID,ZIndex=8})
	local sides={} for i=1,2 do local Z=K.scene(deal,i,{Position=UDim2.fromOffset(20+(i-1)*605,98),Size=UDim2.fromOffset(595,372-a)},{r=12,top=0.35,bottom=0.2,dust=16,seed=i+2}) K.edge(Z,K.LINE,1.5,0.3) local ok=K.new("Frame",Z,{BackgroundTransparency=1,Position=UDim2.fromOffset(3,3),Size=UDim2.new(1,-6,1,-6),Visible=false,ZIndex=8}) K.corner(ok,10) K.new("UIStroke",ok,{Color=K.GREEN,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local h=K.text(Z,"",24,nil,{Position=UDim2.fromOffset(20,14),Size=UDim2.fromOffset(400,36),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=6},K.H) local tag=K.tag(Z,"",K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-16,0,20),ZIndex=6}) local s=strip(Z,{Position=UDim2.fromOffset(14,58),Size=UDim2.new(1,-28,0,220-a),ZIndex=6})
		local m=K.well(Z,{Position=UDim2.fromOffset(18,284-a),Size=UDim2.fromOffset(559,70),ZIndex=6}) K.pearl(m,40,{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,16,0.5,0),ZIndex=7}) local money
		if i==1 then money=K.new("TextBox",m,{Name="Pearls",BackgroundTransparency=1,FontFace=K.H,TextSize=26,TextColor3=K.WHITE,Text="0",ClearTextOnFocus=true,TextXAlignment=K.LEFT,Position=UDim2.fromOffset(70,0),Size=UDim2.new(0,280,1,0),ZIndex=7}) money.FocusLost:Connect(function() local n=math.clamp(math.floor(tonumber((money.Text:gsub("[^%d]",""))) or 0),0,K.pearls()) trade.offer.pearls=n money.Text=K.fmt(n) send() end) K.button(m,"Change pearls",K.QUIET,{Name="Change",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(180,48),ZIndex=7},function() money:CaptureFocus() end,16)
		else money=K.text(m,"0",26,nil,{Position=UDim2.fromOffset(70,0),Size=UDim2.new(0,300,1,0),ZIndex=7},K.H) end sides[i]={ok=ok,h=h,tag=tag,s=s,money=money} end
	K.text(deal,"Add coral from your bag",22,nil,{Position=UDim2.fromOffset(24,480-a),Size=UDim2.fromOffset(500,34)},K.H) local bag=strip(deal,{Name="Bag",Position=UDim2.fromOffset(16,516-a),Size=UDim2.fromOffset(860,226-b2)})
	K.text(deal,"If either offer changes, you both have to press Ready again.",14,K.SOFT,{Position=UDim2.fromOffset(892,524-a-b2*0.6),Size=UDim2.fromOffset(328,44),TextWrapped=true,TextXAlignment=K.MID})
	local ready=K.button(deal,"Ready",K.SEA_BTN,{Name="Ready",Position=UDim2.fromOffset(892,580-a-b2*0.6),Size=UDim2.fromOffset(328,82-b2*0.2)},function() local ok,err=Fn:InvokeServer("trade_ready") if not ok and err then K.toast("Wait a moment",tostring(err),K.GOLD) end end,28) K.button(deal,"Cancel trade",K.QUIET,{Name="Cancel",Position=UDim2.fromOffset(892,676-a-b2*0.85),Size=UDim2.fromOffset(328,58)},function() W.close() end,18)
	local function setItem(id,n) trade.offer.items[id]=n>0 and n or nil send() end
	W.onClose=function() if trade.open then trade.open=false task.spawn(function() Fn:InvokeServer("trade_cancel") end) end end
	return function()
		lobby.Visible=not trade.open deal.Visible=trade.open
		if not trade.open then K.wipe(people) none.Visible=false local ok,list=Fn:InvokeServer("trade_list") if not ok or #list==0 then none.Visible=true return end
			for i,q in list do local f=K.well(people,{Size=UDim2.new(1,0,0,84),LayoutOrder=i,ZIndex=6}) local im=K.img(f,"rbxthumb://type=AvatarHeadShot&id="..q.uid.."&w=100&h=100",{Position=UDim2.fromOffset(10,8),Size=UDim2.fromOffset(68,68),ZIndex=7}) K.corner(im,8) K.text(f,q.name,22,nil,{Position=UDim2.fromOffset(94,0),Size=UDim2.new(1,-340,1,0),ZIndex=7},K.H)
				if q.busy then K.text(f,"Already trading",16,K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-24,0,0),Size=UDim2.new(0,200,1,0),TextXAlignment=K.RIGHT,ZIndex=7}) else K.button(f,"Ask to trade",K.SEA_BTN,{Name="Ask",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-14,0.5,0),Size=UDim2.fromOffset(200,56),ZIndex=7},function() local ok2,err=Fn:InvokeServer("trade_req",q.uid) K.toast(ok2 and "Asked "..q.name.." to trade" or tostring(err),"",ok2 and K.GREEN or RED) end,18) end end
			return end
		local st=trade.state if not st then return end
		for i,w in {st.me,st.them} do local s=sides[i] s.h.Text=i==1 and "You give" or w.name.." gives" s.ok.Visible=w.ready==true local l=s.tag:FindFirstChildOfClass("TextLabel") l.Text=w.ready and "Ready" or "Still choosing" l.TextColor3=w.ready and K.GREEN or K.SOFT
			if i==2 or not s.money:IsFocused() then s.money.Text=K.fmt(w.pearls) end K.wipe(s.s,"Frame") local n,list=0,{} for id,k in w.items do local sp=Cat.ById[id] if sp then n+=1 list[n]={sp=sp,n=k,order=Cat.Rarities[sp.rarity].order*-1,act=i==1 and function() setItem(id,(trade.offer.items[id] or 1)-1) end or nil} end end fill(s.s,list,131,206-a)
			for k=n+1,4 do K.well(s.s,{Size=UDim2.fromOffset(131,206-a),LayoutOrder=50+k,ZIndex=6}) end end
		K.set(ready,st.me.ready and "Waiting for "..st.them.name or "Ready",st.me.ready and K.QUIET or K.SEA_BTN)
		local have=mine() for i,e in have do local left=e.n-(trade.offer.items[e.sp.id] or 0) have[i]={sp=e.sp,n=left,off=left<=0,act=function() if left>0 then setItem(e.sp.id,(trade.offer.items[e.sp.id] or 0)+1) end end} end fill(bag,have,165,206-b2)
	end
end,180)
Ev.OnClientEvent:Connect(function(kind,data)
	if kind=="open" and data=="breed" then Breed.open() elseif kind=="open" and data=="trade" then Trade.open()
	elseif kind=="trade_open" then trade.open=true trade.offer={pearls=0,items={}} trade.state=nil
	elseif kind=="trade_state" then trade.state=data if trade.open then Trade.open() end
	elseif kind=="trade_end" then local was=trade.open trade.open=false trade.state=nil if was then Trade.close() end K.toast(tostring(data),"",K.GOLD) end
end)
