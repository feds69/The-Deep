-- Gear window (E on the Gear pad): picture tabs, a grid of cards, and one big panel for the item you picked.
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local MPS=game:GetService("MarketplaceService")
local plr=Players.LocalPlayer
local K=require(RS:WaitForChild("ReefKit")) local S=require(RS:WaitForChild("ShopConfig"))
local R=RS:WaitForChild("Remotes") RS:WaitForChild("GearModels") RS:WaitForChild("CoralTemplates")
local KIND={Pickaxes="Picks",Goggles="Goggles",Bags="Bags"} local cur="Pickaxes" local sel
local ORDER={"Common","Uncommon","Rare","Epic","Legendary","Mythic"} local HITS={5,10,15,17,20}
local function items()
	local out={} for i,it in ipairs(S[KIND[cur]]) do
		out[#out+1]={it=it,rar=ORDER[math.min(i,6)],i=i,view=it.id,name=it.name}
		if it.id=="abyssal" then out[#out+1]={it=it,rar=ORDER[math.min(i,6)],i=i,view="abyssal2",name=it.name.." II"} end
	end return out
end
local function state(it,view)
	local o=plr:FindFirstChild("Owned") local has=(it.price==0 and not it.robux) or (o and o:FindFirstChild(it.id)~=nil)
	local use if KIND[cur]=="Picks" then use=(plr:GetAttribute("Pick") or "coral")==it.id elseif KIND[cur]=="Goggles" then use=(plr:GetAttribute("Goggles") or "basic")==it.id and (it.id~="abyssal" or (plr:GetAttribute("S_Helmet")==2)==(view=="abyssal2")) else use=has and it.cap==(plr:GetAttribute("BagCap") or 25)-(plr:GetAttribute("BonusBag") or 0) end
	return has,use
end
local function product(id) for _,p in ipairs(S.Products) do if p.grant and p.grant.gear==id then return p end end end
local E E=K.win("Gear","GearShopUI","Gear","sea",1240,754,function(W)
	local p,cut=W.panel,W.cut K.wallet(W.top)
	local tilt=function() return cur=="Pickaxes" and -35 or 0 end
	local L=K.box(p,K.WHITE,12,{Name="Detail",Position=UDim2.fromOffset(20,200),Size=UDim2.fromOffset(372,534-cut)})
	local Z=K.scene(p,2,{Position=UDim2.fromOffset(410,200),Size=UDim2.fromOffset(810,534-cut)},{r=12,top=0.4,bottom=0.3,dust=30,seed=3}) K.edge(Z,K.LINE,1.5,0.3)
	local head=K.text(Z,"",26,nil,{Position=UDim2.fromOffset(20,12),Size=UDim2.fromOffset(360,36),ZIndex=6},K.H)
	local setOwned=K.meter(Z,K.GOLD,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-20,0,16),Size=UDim2.fromOffset(240,30),ZIndex=6},14)
	local grid=K.new("Frame",Z,{Name="Grid",BackgroundTransparency=1,Position=UDim2.fromOffset(20,60),Size=UDim2.fromOffset(770,460-cut),ZIndex=6})
	local refresh,pick local shown,big,cards=nil,nil,{} -- the tab and the item on show: pictures stay, only labels and buttons are made again
	local function buy(it,view)
		if K.pearls()<it.price then K.toast("Not enough pearls",K.fmt(it.price-K.pearls()).." more to go",K.RAR.Mythic[1]) return end
		local ok,msg=R.Buy:InvokeServer(it.id,view)
		if ok then K.toast(it.name.." is yours",KIND[cur]=="Bags" and ("You can carry "..it.cap.." coral") or "Now in use",K.GREEN) K.sfx("Buy") else K.toast(msg or "Can't buy that yet","Sell coral for more pearls",K.RAR.Mythic[1]) end
		task.wait(0.1) refresh()
	end
	local function buyRobux(it) local q=product(it.id) if q and q.id>0 then MPS:PromptProductPurchase(plr,q.id) else K.toast("Coming soon",it.name.." isn't on sale yet",K.RAR.Mythic[1]) end end
	local function detail(e)
		local it=e.it local has,use=state(it,e.view)
		if big~=e.view then big=e.view L:ClearAllChildren() K.corner(L,12) local c=K.back(L,e.rar,12,true) K.edge(L,c[1],2.5,0.3)
		K.gear(L,e.view,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,22),Size=UDim2.fromOffset(330,280-cut),ZIndex=2},0.94,tilt()) K.shade(L,290)
		K.text(L,e.name,30,nil,{Position=UDim2.fromOffset(20,314-cut),Size=UDim2.new(1,-30,0,36),ZIndex=4},K.H) K.text(L,e.rar,18,c[1],{Position=UDim2.fromOffset(20,350-cut),Size=UDim2.fromOffset(200,22),ZIndex=4},K.H) end
		local old=L:FindFirstChild("Foot") if old then old:Destroy() end local B=K.new("Frame",L,{Name="Foot",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=4})
		local facts=cur=="Pickaxes" and {{"Power",K.fmt(it.power),96},{"Hits",tostring(HITS[e.i] or "Fewer"),96},{"Breaks",e.i==1 and "Common" or e.i>=5 and "Everything" or "Up to "..ORDER[e.i],132}}
			or cur=="Goggles" and {{"Time underwater",(S.BaseAir+it.air).." seconds",340}} or {{"Holds",it.cap.." coral",340}}
		local x=16 for _,f in facts do local q=K.well(B,{Position=UDim2.fromOffset(x,382-cut),Size=UDim2.fromOffset(f[3],56),ZIndex=4}) K.text(q,f[1],12,K.SOFT,{Position=UDim2.fromOffset(12,6),Size=UDim2.new(1,-16,0,18),ZIndex=5}) K.text(q,f[2],#f[2]>9 and #facts>1 and 14 or 17,nil,{Position=UDim2.fromOffset(12,26),Size=UDim2.new(1,-16,0,22),ZIndex=5},K.H) x+=f[3]+8 end
		local full={Name="Main",Position=UDim2.fromOffset(16,450-cut),Size=UDim2.new(1,-32,0,68),ZIndex=4}
		if use then K.button(B,"Equipped",K.QUIET,full,nil,22)
		elseif has then if cur=="Bags" then K.button(B,"Owned",K.QUIET,full,nil,22) else K.button(B,"Equip",K.SEA_BTN,full,function() R.Equip:InvokeServer(it.id,e.view) task.wait(0.05) refresh() end,24) end
		else
			local both=it.robux and it.pearlsOk local rb=it.robux and product(it.id)
			if not it.robux or both then local can=K.pearls()>=it.price if both then full.Size=UDim2.fromOffset(165,68) end
				K.priceButton(B,both and K.fmt(it.price) or can and "Buy for "..K.fmt(it.price) or K.fmt(it.price-K.pearls()).." more to go",can and K.SEA_BTN or K.QUIET,full,function() buy(it,e.view) end,both and 20 or can and 24 or 19) end
			if it.robux then K.button(B,(rb and rb.robux or "?").." Robux",K.BUY,{Name="Robux",Position=UDim2.fromOffset(both and 191 or 16,450-cut),Size=both and UDim2.fromOffset(165,68) or UDim2.new(1,-32,0,68),ZIndex=4},function() buyRobux(it) end,both and 19 or 24) end
		end
	end
	refresh=function()
		if shown~=cur then shown=cur cards={} K.wipe(grid) end local list=items() local chosen=list[1] for _,e in list do if e.view==sel then chosen=e end end if not sel then for _,e in list do local _,u=state(e.it,e.view) if u then chosen=e break end end end sel=chosen.view
		local own=0
		for n,e in list do local has,use=state(e.it,e.view) if has then own+=1 end
			local b=cards[e.view] if b then b.State:Destroy() else b=K.card(grid,e.rar,e.name,function(b,pr) return K.gear(b,e.view,pr,0.94,tilt()) end,{vy=0.4,vh=0.66,ns=18,props={Name=e.view,Position=UDim2.fromOffset(((n-1)%3)*259,math.floor((n-1)/3)*(231-cut/2)),Size=UDim2.fromOffset(252,223-cut/2),ZIndex=6}}) cards[e.view]=b
				b.Activated:Connect(function() sel=e.view for k,x in cards do K.ring(x,k==sel) end detail(e) end) end
			local rb=e.it.robux and product(e.it.id) local at=cut>0 and {AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,10),ZIndex=10} or {AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-14),ZIndex=10} at.Name="State"
			if use then K.tag(b,"Equipped",K.GREEN,at) elseif has then K.tag(b,"Owned",K.SOFT,at) elseif rb then K.tag(b,rb.robux.." Robux",K.WHITE,at) else at.Size=UDim2.fromOffset(110,28) K.money(b,K.fmt(e.it.price),17,at,2) end
			K.ring(b,e.view==sel)
		end
		head.Text=cur setOwned(own/#list,own.." / "..#list.." owned") detail(chosen)
	end
	pick=K.tabs(p,{{"Pickaxes","Pickaxes",3,function(s,pr) K.gear(s,"pearl",pr,0.94,-35) end},{"Goggles","Goggles",2,function(s,pr) K.gear(s,"reef",pr,0.94) end},{"Bags","Bags",5,function(s,pr) K.gear(s,"hauler",pr,0.94) end}},function(n) if n~=cur then cur=n sel=nil refresh() end end)
	return function(tab) if tab then for k,v in KIND do if v==tab or k==tab then if cur~=k then sel=nil end cur=k end end end pick(cur) refresh() end
end,180)
local function open(tab) E.open(tab) task.spawn(function() pcall(function() R:FindFirstChild("Tutorial"):InvokeServer("gearOpened") end) end) end
local ev=RS:FindFirstChild("OpenGearShop") or Instance.new("BindableEvent") ev.Name="OpenGearShop" ev.Parent=RS ev.Event:Connect(open)
for _,a in {"Pick","Goggles","S_Helmet","BagCap"} do plr:GetAttributeChangedSignal(a):Connect(function() if E.isOpen() then E.refresh() end end) end
