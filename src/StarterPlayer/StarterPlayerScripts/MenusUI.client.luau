-- MenusUI: the Bag (B) with your corals, gear and pets, the Robux Store (G) and Settings. Opened from the buttons on the left, the keys, or RS.OpenWindow.
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local MPS=game:GetService("MarketplaceService") local UIS=game:GetService("UserInputService")
local plr=Players.LocalPlayer
local K=require(RS:WaitForChild("ReefKit")) local S=require(RS:WaitForChild("ShopConfig")) local Cat=require(RS:WaitForChild("CoralCatalog")) local T=require(RS:WaitForChild("UITheme"))
local R=RS:WaitForChild("Remotes") local CA=R:WaitForChild("CoralAction") RS:WaitForChild("GearModels") RS:WaitForChild("CoralTemplates")
local RED=K.RAR.Mythic[1]
local PC=require(RS:WaitForChild("PetConfig")) RS:WaitForChild("PetModels")
local function owned(id) return plr:FindFirstChild("Owned") and plr.Owned:FindFirstChild(id)~=nil end

-- ================= BAG
local ORDER={"Common","Uncommon","Rare","Epic","Legendary","Mythic"}
local Bag Bag=K.win("Inventory","BagUI","Bag","blue",1240,754,function(W)
	local p,cut=W.panel,W.cut local tab,sel="Coral",{} local refresh
	local setBag=K.meter(W.top,K.GOLD,{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-74,0.5,0),Size=UDim2.fromOffset(300,34),ZIndex=3},15)
	local L=K.box(p,K.WHITE,12,{Name="Detail",Position=UDim2.fromOffset(20,200),Size=UDim2.fromOffset(372,534-cut)})
	local Z=K.scene(p,2,{Position=UDim2.fromOffset(410,200),Size=UDim2.fromOffset(810,534-cut)},{r=12,top=0.4,bottom=0.3,dust=30,seed=3}) K.edge(Z,K.LINE,1.5,0.3)
	local head=K.text(Z,"",26,nil,{Position=UDim2.fromOffset(20,12),Size=UDim2.fromOffset(360,36),ZIndex=6},K.H) local note=K.text(Z,"",15,K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-20,0,14),Size=UDim2.fromOffset(300,32),TextXAlignment=K.RIGHT,ZIndex=6})
	local grid=K.scroll(Z,{Name="Grid",Position=UDim2.fromOffset(16,54),Size=UDim2.new(1,-22,1,-66),ZIndex=6}) local gl=K.new("UIGridLayout",grid,{CellSize=UDim2.fromOffset(147,222),CellPadding=UDim2.fromOffset(8,10),SortOrder=Enum.SortOrder.LayoutOrder}) K.new("UIPadding",grid,{PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingBottom=UDim.new(0,6)})
	local empty=K.text(Z,"",22,nil,{Position=UDim2.fromScale(0.1,0),Size=UDim2.fromScale(0.8,1),TextWrapped=true,TextXAlignment=K.MID,Visible=false,ZIndex=7},K.H)
	local function base(rar,name,view) L:ClearAllChildren() K.corner(L,12) local c=K.back(L,rar,12,true) K.edge(L,c[1],2.5,0.3) view({AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,14),Size=UDim2.fromOffset(330,290-cut),ZIndex=2}) K.shade(L,300)
		K.text(L,name,30,nil,{Position=UDim2.fromOffset(20,302-cut),Size=UDim2.new(1,-30,0,36),ZIndex=4},K.H) K.text(L,rar,18,c[1],{Position=UDim2.fromOffset(20,339-cut),Size=UDim2.fromOffset(150,22),ZIndex=4},K.H) end
	local function blank(a,b) L:ClearAllChildren() K.corner(L,12) K.grad(L,K.PANEL:Lerp(K.WHITE,0.05),K.INK) K.edge(L,K.LINE,1.5,0.3) K.text(L,a,24,nil,{Position=UDim2.fromOffset(24,210-cut/2),Size=UDim2.new(1,-48,0,34),TextXAlignment=K.MID},K.H) K.text(L,b,16,K.SOFT,{Position=UDim2.fromOffset(40,250-cut/2),Size=UDim2.new(1,-80,0,60),TextWrapped=true,TextXAlignment=K.MID,TextYAlignment=Enum.TextYAlignment.Top}) end
	local function act(sp,action,n)
		local ok,a,b=CA:InvokeServer(action,sp.id,n)
		if ok and action=="book" then Bag.close() local bs=RS:FindFirstChild("BookStamp") if bs then task.delay(0.2,function() bs:Fire(sp.id) end) end return
		elseif ok then K.toast("+"..K.fmt(a).." pearls","Sold "..b.." "..sp.name,K.GOLD) K.sfx("Buy") else K.toast("Can't do that",tostring(a),RED) end
		task.wait(0.05) refresh()
	end
	local function coralDetail(sp,n)
		base(sp.rarity,sp.name,function(pr) K.coral(L,sp.id,pr,0.94) end) K.money(L,K.fmt(sp.value).." each",18,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-20,0,336-cut),Size=UDim2.fromOffset(170,28),ZIndex=4},2)
		local new=sp.book and not (plr:FindFirstChild("Book") and plr.Book:FindFirstChild(sp.id))
		if new then K.tag(L,"New for your Book",K.GOLD,{Position=UDim2.fromOffset(14,14),ZIndex=4}) K.button(L,"Add to Coral Book",K.HEAD.coral[1],{Name="Book",Position=UDim2.fromOffset(16,380-cut),Size=UDim2.new(1,-32,0,62),ZIndex=4},function() act(sp,"book") end,21)
		else local q=K.well(L,{Position=UDim2.fromOffset(16,384-cut),Size=UDim2.new(1,-32,0,54),ZIndex=4}) K.text(q,"Already in your Coral Book",15,K.SOFT,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,ZIndex=5}) end
		if n>1 then K.button(L,"Sell 1",K.QUIET,{Name="Sell1",Position=UDim2.fromOffset(16,454-cut),Size=UDim2.fromOffset(120,62),ZIndex=4},function() act(sp,"sell",1) end,19) K.button(L,"Sell all "..n,K.SEA_BTN,{Name="SellAll",Position=UDim2.fromOffset(146,454-cut),Size=UDim2.new(1,-162,0,62),ZIndex=4},function() act(sp,"sell",n) end,21)
		else K.button(L,"Sell 1",K.SEA_BTN,{Name="Sell1",Position=UDim2.fromOffset(16,454-cut),Size=UDim2.new(1,-32,0,62),ZIndex=4},function() act(sp,"sell",1) end,21) end
	end
	local function gearDetail(e)
		base(e.rar,e.it.name,function(pr) K.gear(L,e.it.id,pr,0.94,e.attr=="Pick" and -35 or 0) end) local q=K.well(L,{Position=UDim2.fromOffset(16,380-cut),Size=UDim2.new(1,-32,0,60),ZIndex=4}) K.text(q,e.stat,18,nil,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,ZIndex=5},K.H)
		local on=plr:GetAttribute(e.attr)==e.it.id K.button(L,on and "Equipped" or "Equip",on and K.QUIET or K.SEA_BTN,{Name="Equip",Position=UDim2.fromOffset(16,454-cut),Size=UDim2.new(1,-32,0,62),ZIndex=4},function() if not on then R.Equip:InvokeServer(e.it.id) task.wait(0.05) refresh() end end,22)
	end
	-- a pet: with you (1), at home (2), its coral is in your bag (3), not found yet (4)
	local function petDo(e,what) local ok,why=R.Pets:InvokeServer(what,e.id) if not ok then K.toast("Can't do that",tostring(why),RED) return end
		if what=="wake" then K.sfx("success") local c=K.RAR[e.rarity][1] K.burst(L,UDim2.fromScale(0.5,0.32),{c,K.WHITE,K.GOLD},40,260) K.toast(e.name.." is awake",e.text,c) else K.sfx("press") end task.wait(0.05) refresh() end
	local function petDetail(e,state,life)
		base(e.rarity,state==4 and "Not found yet" or e.name,function(pr) local v=K.pet(L,e.id,pr,0.96) if state>=3 then v.ImageColor3=Color3.new() end end)
		local q=K.well(L,{Position=UDim2.fromOffset(16,372-cut),Size=UDim2.new(1,-32,0,44),ZIndex=4}) K.text(q,e.text,18,nil,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,ZIndex=5},K.H)
		local coral=e.rarity.." "..e.species.name
		K.text(L,state==1 and "It swims with you wherever you go." or state==2 and "It's at home. Take it along to get its bonus." or state==3 and "A Life Potion wakes your "..coral.." up." or "Look for "..coral..", then wake it up with a Life Potion.",15,K.SOFT,{Position=UDim2.fromOffset(20,420-cut),Size=UDim2.new(1,-40,0,38),TextWrapped=true,TextXAlignment=K.MID,ZIndex=4})
		local pr={Name="Pet",Position=UDim2.fromOffset(16,462-cut),Size=UDim2.new(1,-32,0,58),ZIndex=4}
		if state==1 then K.button(L,"Send home",K.QUIET,pr,function() petDo(e,"off") end,21) elseif state==2 then K.button(L,"Take along",K.SEA_BTN,pr,function() petDo(e,"on") end,21)
		elseif state==3 and life>0 then K.button(L,"Bring to life",K.HEAD.coral[1],pr,function() petDo(e,"wake") end,21)
		else K.button(L,life>0 and "You have "..life..(life==1 and " Life Potion" or " Life Potions") or "Brew a Life Potion",life>0 and K.QUIET or K.HEAD.green[1],pr,function() if life>0 then return end Bag.close() K.guide(workspace.Island.Districts.CraftingWorkshop.Brew,"Cauldron") end,life>0 and 17 or 20) end
	end
	local cards,acts,shown={},{},nil -- cards stay while the tab stays, so their pictures don't blink
	local function add(id,order,rar,name,view,cb,wide,lock) acts[id]=cb local b=cards[id] if b then b.LayoutOrder=order local t=b:FindFirstChild("State") if t then t:Destroy() end return b end
		b=K.card(grid,rar,name,view,{locked=lock,vy=0.38,vh=0.64,ns=wide and 18 or 15,props={Name=id,LayoutOrder=order,ZIndex=6}}) cards[id]=b b.Activated:Connect(function() sel[tab]=id for k,x in cards do K.ring(x,k==id) end acts[id]() end) return b end
	refresh=function()
		local n,c=plr:GetAttribute("BagCount") or 0,plr:GetAttribute("BagCap") or 25 setBag(n/c,n.." / "..c.." coral",n>=c and K.HEAD.coral[1] or K.GOLD)
		if shown~=tab then shown=tab K.wipe(grid) cards={} end acts={} empty.Visible=false note.Text="" local pickd={}
		if tab=="Coral" then head.Text="Your coral" gl.CellSize=UDim2.fromOffset(147,222)
			local list={} local inv=plr:FindFirstChild("Inventory") if inv then for _,v in inv:GetChildren() do local sp=Cat.ById[v.Name] if sp and v.Value>0 then list[#list+1]={sp=sp,n=v.Value} end end end
			table.sort(list,function(a,b) local x,y=Cat.Rarities[a.sp.rarity].order,Cat.Rarities[b.sp.rarity].order if x~=y then return x>y end return a.sp.id<b.sp.id end)
			for i,e in list do local cb=function() coralDetail(e.sp,e.n) end local b=add(e.sp.id,i,e.sp.rarity,e.sp.name,function(b,pr) return K.coral(b,e.sp.id,pr,0.94) end,cb) K.count(b,e.n) pickd[e.sp.id]=cb if i==1 then pickd[1]=e.sp.id end end
			if #list==0 then empty.Text="Your bag is empty. Dive and mine some coral!" empty.Visible=true blank("No coral yet","What you mine shows up here.") else note.Text="Rarest first" end
		elseif tab=="Gear" then head.Text="Your gear" gl.CellSize=UDim2.fromOffset(180,222) local i=0
			for _,s in {{S.Picks,"Pick",function(it) return "Power "..K.fmt(it.power) end},{S.Goggles,"Goggles",function(it) return (S.BaseAir+it.air).." seconds of air" end}} do for k,it in ipairs(s[1]) do if owned(it.id) or (it.price==0 and not it.robux) then i+=1
				local e={it=it,attr=s[2],rar=ORDER[math.min(k,6)],stat=s[3](it)} local cb=function() gearDetail(e) end local b=add(it.id,i,e.rar,it.name,function(b,pr) return K.gear(b,it.id,pr,0.94,s[2]=="Pick" and -35 or 0) end,cb,true) if plr:GetAttribute(s[2])==it.id then K.tag(b,"Equipped",K.GREEN,{Name="State",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),ZIndex=10}) if s[2]=="Pick" then pickd[1]=it.id end end pickd[it.id]=cb if not pickd[1] then pickd[1]=it.id end end end end
		end
		if tab=="Pets" then
			local have,on,life,lv=PC.split(plr:GetAttribute("S_Pets")),PC.split(plr:GetAttribute("S_PetsOn")),plr:GetAttribute("S_Life") or 0,plr:GetAttribute("Level") or 1 local slots,inv=PC.slots(lv),plr:FindFirstChild("Inventory")
			head.Text=#have==0 and "Pets" or #on.." of "..slots.." with you" note.Text=life..(life==1 and " Life Potion" or " Life Potions")..(PC.Slots[slots+1] and "   Next place at level "..PC.Slots[slots+1] or "") gl.CellSize=UDim2.fromOffset(147,222)
			local first for i,e in PC.List do local v=inv and inv:FindFirstChild(e.id)
				local state=table.find(on,e.id) and 1 or table.find(have,e.id) and 2 or v and v.Value>0 and 3 or 4 local id=e.id..(state==4 and "_" or state==3 and "+" or "") local cb=function() petDetail(e,state,life) end
				local b=add(id,state*1000+(state==4 and e.order or 6-e.order)*30+i%30,e.rarity,e.name,function(b,pr) local v=K.pet(b,e.id,pr,0.94) if state==3 then v.ImageColor3=Color3.fromRGB(70,80,110) end return v end,cb,false,state==4)
				if state==1 then K.tag(b,"With you",K.GREEN,{Name="State",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),ZIndex=b.ZIndex+4}) elseif state==3 then K.tag(b,"Wake it up",K.GOLD,{Name="State",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),ZIndex=b.ZIndex+4}) end
				pickd[id]=cb if not first or b.LayoutOrder<first then first=b.LayoutOrder pickd[1]=id end
				if sel.Pets and sel.Pets:gsub("[_+]$","")==e.id then sel.Pets=id end end
		end
		for id,b in cards do if not acts[id] then b:Destroy() cards[id]=nil end end
		local id=sel[tab] if not pickd[id or ""] then id=pickd[1] end if id then sel[tab]=id for k,x in cards do K.ring(x,k==id) end pickd[id]() end
	end
	local pick,set=K.tabs(p,{{"Coral","Coral",1,function(s,pr) K.coral(s,"reef_rare",pr,0.94) end},{"Gear","Gear",3,function(s,pr) K.gear(s,"pearl",pr,0.94,-35) end},{"Pets","Pets",4,function(s,pr) K.pet(s,"glowvein_lattice",pr,0.94) end}},function(id) tab=id refresh() end)
	pick(tab)
	return function(to) if to and set[to] then tab=to pick(to) end refresh() end -- K.open("Inventory","Pets") opens the pets
end,180)
local pend=false local function bump() if Bag.isOpen() and not pend then pend=true task.delay(0.15,function() pend=false if Bag.isOpen() then Bag.refresh() end end) end end
for _,a in {"BagCount","BagCap","Pick","Goggles","S_Pets","S_PetsOn","S_Life"} do plr:GetAttributeChangedSignal(a):Connect(bump) end

-- ================= STORE (Robux only)
local HEADS={DoublePearls="teal",VIP="gold",MegaTank="blue",SharkRepel="violet"} local SUB={DoublePearls="Every coral pays double",VIP="Swim 25% faster, gold name tag",MegaTank="+60 seconds of air",SharkRepel="The shark leaves you alone"}
local Store Store=K.win("Store","StoreUI","Store","gold",1240,754,function(W)
	local p,oy=W.panel,0 if W.cut>0 then p=K.scroll(p,{Name="Page",Position=UDim2.fromOffset(0,84),Size=UDim2.new(1,0,1,-84)}) K.new("UIPadding",p,{PaddingBottom=UDim.new(0,16)}) oy=84 end -- phones scroll
	local function buyProduct(pr) if pr.id>0 then MPS:PromptProductPurchase(plr,pr.id) else K.toast("Coming soon",pr.name.." isn't on sale yet",RED) end end
	local gearP,packs={},{} for _,pr in ipairs(S.Products) do if pr.grant and pr.grant.gear then gearP[#gearP+1]=pr else packs[#packs+1]=pr end end
	local LOOK={trident={"Mythic",3,-32,"Double the power of the Song Pick"},abyssal={"Legendary",5,0,"+120 seconds of air on every dive"}} local gb={}
	for i,pr in gearP do if i>2 then break end local g=pr.grant.gear local k=LOOK[g] or {"Legendary",2,0,pr.desc} local c=K.RAR[k[1] ]
		local f=K.scene(p,k[2],{Name=g,Position=UDim2.fromOffset(20+(i-1)*605,98-oy),Size=UDim2.fromOffset(595,310)},{r=12,top=0.55,bottom=0.15,dust=26,seed=i}) K.edge(f,c[1],2.5,0.4)
		K.sprite(f,"glow",c[1],0.2,{Position=UDim2.fromScale(0.74,0.48),Size=UDim2.fromScale(0.85,1.3),ZIndex=5}) K.gear(f,g,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.75,0.5),Size=UDim2.fromOffset(280,290),ZIndex=6},0.96,k[3])
		K.text(f,pr.name,32,nil,{Position=UDim2.fromOffset(24,24),Size=UDim2.fromOffset(330,42),ZIndex=7},K.H) K.text(f,k[1],17,c[1],{Position=UDim2.fromOffset(24,66),Size=UDim2.fromOffset(200,24),ZIndex=7},K.H) K.text(f,k[4],17,nil,{Position=UDim2.fromOffset(24,104),Size=UDim2.fromOffset(280,56),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=7})
		gb[g]={K.button(f,"",K.BUY,{Name="Buy",Position=UDim2.fromOffset(24,226),Size=UDim2.fromOffset(230,64),ZIndex=7},function() if not owned(g) then buyProduct(pr) end end,23),pr} end
	local pb={} local cells={} for _,q in ipairs(S.Passes) do cells[#cells+1]={q,HEADS[q.key] or "teal",true} end for i,q in packs do cells[#cells+1]={q,i%2==1 and "pink" or "coral",false} end
	local n=#cells local w=(1200-(n-1)*9.6)/n
	for i,q in cells do local pr=q[1] local h=K.HEAD[q[2] ] local f=K.box(p,K.WHITE,12,{Name=pr.key or pr.name,Position=UDim2.fromOffset(20+(i-1)*(w+9.6),424-oy),Size=UDim2.fromOffset(w,310)}) f.ClipsDescendants=true K.grad(f,h[2]:Lerp(h[1],0.35),h[2]:Lerp(K.INK,0.6)) K.edge(f,h[1]:Lerp(K.WHITE,0.25),2,0.4)
		K.sprite(f,"glow",h[1]:Lerp(K.WHITE,0.45),0.3,{Position=UDim2.fromScale(0.5,0.3),Size=UDim2.fromScale(1.5,0.8)})
		if q[3] then K.img(f,T.Images[pr.icon],{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,18),Size=UDim2.fromOffset(130,124),ZIndex=3})
		else for _,d in (pr.icon=="op_chest" and {{0,-8,84},{-48,8,62},{48,10,64},{-22,40,56},{26,42,54}} or {{0,0,78},{-40,22,54},{40,24,58}}) do K.pearl(f,d[3],{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,d[1],0,74+d[2]),ZIndex=3}) end end
		K.text(f,pr.name,18,nil,{Position=UDim2.fromOffset(8,150),Size=UDim2.new(1,-16,0,26),TextXAlignment=K.MID,ZIndex=4},K.H) K.text(f,q[3] and SUB[pr.key] or (pr.desc:gsub("%.$","")),14,K.WHITE:Lerp(h[1],0.25),{Position=UDim2.fromOffset(14,178),Size=UDim2.new(1,-28,0,40),TextWrapped=true,TextXAlignment=K.MID,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=4})
		local b=K.button(f,pr.robux.." Robux",K.BUY,{Name="Buy",Position=UDim2.new(0,12,1,-68),Size=UDim2.new(1,-24,0,54),ZIndex=4},function() if not q[3] then buyProduct(pr) elseif not plr:GetAttribute("Pass_"..pr.key) then if pr.id>0 then MPS:PromptGamePassPurchase(plr,pr.id) else K.toast("Coming soon",pr.name.." isn't on sale yet",RED) end end end,18) if q[3] then pb[pr.key]={b,pr} end end
	return function() for k,b in pb do local has=plr:GetAttribute("Pass_"..k) K.set(b[1],has and "Owned" or b[2].robux.." Robux",has and K.QUIET or K.BUY) end for g,b in gb do local has=owned(g) K.set(b[1],has and "Owned" or b[2].robux.." Robux",has and K.QUIET or K.BUY) end end
end,194)
for _,q in ipairs(S.Passes) do plr:GetAttributeChangedSignal("Pass_"..q.key):Connect(function() if Store.isOpen() then Store.refresh() end end) end

-- ================= SETTINGS
local OPTS={{"Music","Island and deep-sea music","SetMusic",true},{"Sound effects","Coral, splashes and buttons","SetSFX",true},{"Camera shake","Shakes when you mine or get bitten","SetShake",true},{"Low graphics","Turns off haze, glow and particles","SetLowGfx",false}}
for _,o in OPTS do if plr:GetAttribute(o[3])==nil then plr:SetAttribute(o[3],o[4]) end end
task.spawn(function() -- your own choices come back with your save, and every change is remembered
	while not plr:GetAttribute("Loaded") do task.wait(0.2) end local ev=R:WaitForChild("SaveSetting")
	for _,o in OPTS do local v=plr:GetAttribute("S_Opt_"..o[3]) if v~=nil then plr:SetAttribute(o[3],v==1) end plr:GetAttributeChangedSignal(o[3]):Connect(function() ev:FireServer(o[3],plr:GetAttribute(o[3])==true) end) end
end)
K.win("Settings","SettingsUI","Settings","slate",820,640,function(W)
	local p=W.panel local OFF=Color3.fromRGB(40,45,68)
	for i,o in OPTS do local f=K.well(p,{Name=o[3],Position=UDim2.fromOffset(20,98+(i-1)*98),Size=UDim2.new(1,-40,0,88)}) K.text(f,o[1],22,nil,{Position=UDim2.fromOffset(22,16),Size=UDim2.fromOffset(500,30)},K.H) K.text(f,o[2],15,K.SOFT,{Position=UDim2.fromOffset(22,48),Size=UDim2.fromOffset(500,22)})
		local t=K.new("TextButton",f,{Name="Switch",Text="",AutoButtonColor=false,BorderSizePixel=0,BackgroundColor3=OFF,AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-22,0.5,0),Size=UDim2.fromOffset(112,K.isPhone() and 66 or 46)}) K.corner(t,10) K.edge(t,K.LINE,1.5,0.1) local l=K.text(t,"",17,nil,{Size=UDim2.new(0,64,1,0),TextXAlignment=K.MID},K.H)
		local k=K.box(t,K.WHITE,8,{AnchorPoint=Vector2.new(0,0.5),Size=UDim2.new(0,41,1,-10),ZIndex=3}) K.grad(k,Color3.fromRGB(250,250,255),Color3.fromRGB(176,184,208))
		local function paint(now) local on=plr:GetAttribute(o[3])==true local tm=now and 0 or 0.15 K.D.tw(t,tm,{BackgroundColor3=on and K.SEA_BTN:Lerp(K.INK,0.15) or OFF}) K.D.tw(k,tm,{Position=UDim2.new(0,on and 66 or 5,0.5,0)}) l.Text=on and "On" or "Off" l.TextColor3=on and K.WHITE or K.SOFT l.Position=UDim2.fromOffset(on and 0 or 48,0) end paint(true)
		t.Activated:Connect(function() plr:SetAttribute(o[3],not plr:GetAttribute(o[3])) end) plr:GetAttributeChangedSignal(o[3]):Connect(paint) end
	local f=K.well(p,{Name="Song",Position=UDim2.fromOffset(20,490),Size=UDim2.new(1,-40,0,130)}) K.text(f,"Change the song",22,nil,{Position=UDim2.fromOffset(22,34),Size=UDim2.fromOffset(300,30)},K.H) K.text(f,"Skips to the next track",15,K.SOFT,{Position=UDim2.fromOffset(22,66),Size=UDim2.fromOffset(300,22)})
	K.button(f,"Next track",K.SEA_BTN,{Name="Next",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-22,0.5,0),Size=UDim2.fromOffset(200,64)},function() local e=RS:FindFirstChild("NextTrack") if e then e:Fire() end end,20)
	local ab=K.button(f,"Admin",K.QUIET,{Name="Admin",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-234,0.5,0),Size=UDim2.fromOffset(140,64)},function() K.windows.Settings.close() local e=RS:FindFirstChild("OpenWindow") if e then e:Fire("Admin") end end,18)
	return function() ab.Visible=plr:GetAttribute("IsAdmin")==true end
end)
UIS.InputBegan:Connect(function(i,gp) if gp or plr.PlayerGui:FindFirstChild("IntroGui") then return end if i.KeyCode==Enum.KeyCode.B then K.toggle("Inventory") elseif i.KeyCode==Enum.KeyCode.G then K.toggle("Store") end end)
