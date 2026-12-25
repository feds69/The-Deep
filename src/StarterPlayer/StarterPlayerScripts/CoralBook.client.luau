-- CoralBook (K, or the Book button): the 20 corals of the First Reef. Undiscovered ones are black shapes.
-- Rows are the four corals, columns are the five rarities. RS.BookStamp:Fire(id) opens the Book and reveals that coral.
local Players=game:GetService("Players") local UIS=game:GetService("UserInputService") local RS=game.ReplicatedStorage local player=Players.LocalPlayer
local K=require(RS:WaitForChild("ReefKit")) local Cat=require(RS:WaitForChild("CoralCatalog")) local R=RS:WaitForChild("Remotes") local CA=R:WaitForChild("CoralAction") local SFX=RS:WaitForChild("SFX") RS:WaitForChild("CoralTemplates")
local function ev(name) local e=RS:FindFirstChild(name) or Instance.new("BindableEvent") e.Name=name e.Parent=RS return e end
local OpenBook,BookStamp=ev("OpenBook"),ev("BookStamp") local tw=K.D.tw
local RORDER={"Common","Uncommon","Rare","Epic","Legendary"}
local ZONENAME={Any="Any depth",Shallows="The Shallows",Twilight="Twilight Walls",Trench="Deep Trench",GlowCaves="Glow Caves",Bottom="The Bottom"}
local PICKNAME={[1]="Coral Pick",[10]="Shell Pick",[100]="Pearl Pick",[250]="Abyss Pick",[500]="Song Pick"}
local function inBook(id) return player:FindFirstChild("Book") and player.Book:FindFirstChild(id)~=nil end
local function inBag(id) local v=player:FindFirstChild("Inventory") and player.Inventory:FindFirstChild(id) return v~=nil and v.Value>0 end
local function sound(name,pitch,vol,delay) task.delay(delay or 0,function() local s=SFX:FindFirstChild(name) local c if s then c=s:Clone() else c=Instance.new("Sound") c.SoundId=name end c.PlaybackSpeed=pitch or 1 c.Volume=player:GetAttribute("SetSFX")==false and 0 or vol or 0.5 c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,3) end) end
-- rows by coral name, in the order they first appear
local names,row={},{} for _,sp in ipairs(Cat.Book) do if not row[sp.name] then names[#names+1]=sp.name row[sp.name]=#names end end
local grid2={} for _,sp in ipairs(Cat.Book) do grid2[row[sp.name].."_"..table.find(RORDER,sp.rarity)]=sp end
local selected=Cat.Book[1].id local api={}
local Book Book=K.win("Book","CoralBook","Coral Book","coral",1240,754,function(W)
	local p,cut=W.panel,W.cut local cy,vh=160-cut/2,290-cut -- middle and height of the big coral
	local setTop=K.meter(W.top,K.GREEN,{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-74,0.5,0),Size=UDim2.fromOffset(340,34),ZIndex=3},15)
	local tabs={} for i=1,5 do tabs[i]={i,i==1 and "The First Reef" or "Reef "..i,i} end
	local pick,set=K.tabs(p,tabs,function(i) if i~=1 then K.toast("Reef "..i.." is locked",player:GetAttribute("Page1Done") and "More of the ocean is coming soon" or "Find all 20 corals of the First Reef first",K.GOLD) return false end end) for i=2,5 do K.tag(set[i].s,"Locked",K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,10),ZIndex=7}) end pick(1)
	local L=K.box(p,K.WHITE,12,{Name="Detail",Position=UDim2.fromOffset(20,200),Size=UDim2.fromOffset(372,534-cut)})
	local Z=K.scene(p,1,{Position=UDim2.fromOffset(410,200),Size=UDim2.fromOffset(810,534-cut)},{r=12,top=0.4,bottom=0.3,dust=30,seed=3}) K.edge(Z,K.LINE,1.5,0.3)
	K.text(Z,"The First Reef",26,nil,{Position=UDim2.fromOffset(20,12),Size=UDim2.fromOffset(360,36),ZIndex=6},K.H)
	local grid=K.scroll(Z,{Name="Grid",Position=UDim2.fromOffset(16,56),Size=UDim2.new(1,-22,1,-66),ZIndex=6}) K.new("UIGridLayout",grid,{CellSize=UDim2.fromOffset(148,206),CellPadding=UDim2.fromOffset(6,8),SortOrder=Enum.SortOrder.LayoutOrder}) K.new("UIPadding",grid,{PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingBottom=UDim.new(0,6)})
	local cards,keys={},{} local detail,add
	local function select(id) selected=id for k,b in cards do K.ring(b,k==id) end detail() end
	detail=function()
		local sp=Cat.ById[selected] local found,bag=inBook(sp.id),inBag(sp.id) local ri=row[sp.name]
		L:ClearAllChildren() K.corner(L,12) local c=K.back(L,sp.rarity,12,found) K.edge(L,c[1],2.5,0.3)
		local v=K.coral(L,sp.id,{Name="Art",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(186,cy),Size=UDim2.fromOffset(330,vh),ZIndex=2},0.94) if not found then v.ImageColor3=Color3.new() end K.shade(L,300)
		K.tag(L,ZONENAME[sp.zone] or sp.zone,K.WHITE,{Position=UDim2.fromOffset(14,14),ZIndex=4})
		K.text(L,(found or bag) and sp.name or "???",30,nil,{Position=UDim2.fromOffset(20,302-cut),Size=UDim2.new(1,-30,0,36),ZIndex=4},K.H) K.text(L,sp.rarity,18,c[1],{Position=UDim2.fromOffset(20,339-cut),Size=UDim2.fromOffset(150,22),ZIndex=4},K.H)
		K.money(L,K.fmt(sp.value),18,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-20,0,336-cut),Size=UDim2.fromOffset(160,28),ZIndex=4},2)
		if bag and not found then
			local q=K.well(L,{Position=UDim2.fromOffset(16,382-cut),Size=UDim2.new(1,-32,0,54),ZIndex=4}) K.text(q,"You have one in your bag",15,K.GOLD,{Size=UDim2.fromScale(1,1),TextXAlignment=K.MID,ZIndex=5}) K.button(L,"Add to Coral Book",K.HEAD.coral[1],{Name="Add",Position=UDim2.fromOffset(16,450-cut),Size=UDim2.new(1,-32,0,68),ZIndex=4},function() add(sp.id) end,22)
		elseif not found then
			local q=K.well(L,{Position=UDim2.fromOffset(16,380-cut),Size=UDim2.new(1,-32,0,138),ZIndex=4}) K.text(q,"How to find it",16,nil,{Position=UDim2.fromOffset(14,10),Size=UDim2.new(1,-28,0,22),ZIndex=5},K.H) K.text(q,"Needs the "..(PICKNAME[sp.minPower] or "a stronger pick"),14,K.GOLD,{Position=UDim2.fromOffset(14,34),Size=UDim2.new(1,-28,0,20),ZIndex=5}) K.text(q,sp.hint or "",14,K.SOFT,{Position=UDim2.fromOffset(14,58),Size=UDim2.new(1,-28,0,72),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=5})
		else
			local q=K.well(L,{Position=UDim2.fromOffset(16,380-cut),Size=UDim2.new(1,-32,0,138),ZIndex=4}) K.text(q,"Variants",15,nil,{Position=UDim2.fromOffset(14,8),Size=UDim2.fromOffset(150,24),ZIndex=5},K.H) local n=0
			for i,rar in RORDER do local s=grid2[ri.."_"..i] if s then local f=inBook(s.id) if f then n+=1 end local cc=K.RAR[rar] local b=K.new("TextButton",q,{Name=rar,Text="",AutoButtonColor=false,BorderSizePixel=0,Position=UDim2.fromOffset(11+(i-1)*64,36),Size=UDim2.fromOffset(60,68),ZIndex=5}) K.corner(b,7) K.back(b,rar,7,f) K.edge(b,s.id==sp.id and K.WHITE or cc[1],s.id==sp.id and 2.5 or 1.3,0.4)
				local vv=K.coral(b,s.id,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.94,0.94),ZIndex=6},0.94) if not f then vv.ImageColor3=Color3.new() end K.text(q,({Uncommon="Uncom.",Legendary="Legend."})[rar] or rar,11,cc[1],{Position=UDim2.fromOffset(9+(i-1)*64,108),Size=UDim2.fromOffset(64,18),TextXAlignment=K.MID,ZIndex=5}) b.Activated:Connect(function() select(s.id) end) end end
			K.text(q,n.." / 5",15,K.SOFT,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-14,0,8),Size=UDim2.fromOffset(80,24),TextXAlignment=K.RIGHT,ZIndex=5},K.H)
		end
	end
	local setBar=K.meter(Z,K.GOLD,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-20,0,16),Size=UDim2.fromOffset(240,30),ZIndex=6},14)
	local function refresh()
		local n=0 for r=1,#names do for i=1,5 do local sp=grid2[r.."_"..i] if sp then local f,b=inBook(sp.id),inBag(sp.id) if f then n+=1 end local key=(f and "f" or "")..(b and not f and "b" or "")
			if keys[sp.id]~=key then keys[sp.id]=key if cards[sp.id] then cards[sp.id]:Destroy() end
				local c=K.card(grid,sp.rarity,sp.name,function(b2,pr) return K.coral(b2,sp.id,pr,0.94) end,{locked=not f,ns=15,vy=0.38,vh=0.62,cb=function() select(sp.id) end,props={Name=sp.id,LayoutOrder=(r-1)*5+i,ZIndex=6}})
				if b and not f then K.tag(c,"In your bag",K.GOLD,{Position=UDim2.fromOffset(8,8),ZIndex=10}) end cards[sp.id]=c end end end end
		for k,b in cards do K.ring(b,k==selected) end setTop(n/20,"Found "..n.." / 20  ("..math.floor(n/20*100).."%)",nil,0.4) setBar(n/20,n.." / 20 found",nil,0.4) detail()
	end
	-- the black shape lights up
	function api.stamp(id)
		selected=id refresh() local sp=Cat.ById[id] local c=K.RAR[sp.rarity][1] local o=table.find(RORDER,sp.rarity) local r=row[sp.name]
		grid.CanvasPosition=Vector2.new(0,math.max(0,(r-2)*214+60))
		local art=L:FindFirstChild("Art") if art then art.ImageColor3=Color3.new() tw(art,1.1,{ImageColor3=K.WHITE},Enum.EasingStyle.Sine) art.Size=UDim2.fromOffset(250,vh*0.76) tw(art,0.7,{Size=UDim2.fromOffset(330,vh)},Enum.EasingStyle.Back) end
		for k=0,1 do task.delay(k*0.22,function() local s=K.sprite(L,"ring",c,0.1,{Position=UDim2.fromOffset(186,cy),Size=UDim2.fromOffset(140,140),ZIndex=6}) tw(s,0.9,{Size=UDim2.fromOffset(640,640),ImageTransparency=1},Enum.EasingStyle.Quint) game.Debris:AddItem(s,1) end) end
		for _=1,10+o*4 do local s=K.sprite(L,"glow",c:Lerp(K.WHITE,0.4),0,{Position=UDim2.fromOffset(186,cy),Size=UDim2.fromOffset(12,12),ZIndex=7}) local a,d=math.random()*math.pi*2,110+math.random()*110 tw(s,0.9+math.random()*0.5,{Position=UDim2.fromOffset(186+math.cos(a)*d,cy+math.sin(a)*d),ImageTransparency=1},Enum.EasingStyle.Quint) game.Debris:AddItem(s,1.5) end
		local card=cards[id] if card then local g=K.box(card,K.WHITE,10,{Size=UDim2.fromScale(1,1),ZIndex=19}) tw(g,0.8,{BackgroundTransparency=1}) game.Debris:AddItem(g,0.9) end
		sound("rbxasset://sounds/electronicpingshort.wav",0.8+o*0.08,0.4) sound("Buy",0.9+o*0.06,0.45,0.1) if o>=4 then sound("rbxasset://sounds/electronicpingshort.wav",1.5,0.35,0.3) end
	end
	add=function(id) local ok,msg=CA:InvokeServer("book",id) if ok then api.stamp(id) else K.toast("Can't add that",tostring(msg),K.RAR.Mythic[1]) end end
	function api.party(info)
		local f=K.box(p,K.INK,14,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=50}) tw(f,0.3,{BackgroundTransparency=0.25})
		local g=K.sprite(f,"glow",K.GOLD,0.2,{Position=UDim2.fromScale(0.5,0.45),Size=UDim2.fromOffset(200,200),ZIndex=51}) tw(g,1.4,{Size=UDim2.fromOffset(1200,1200),ImageTransparency=0.55},Enum.EasingStyle.Quint)
		for i,rar in RORDER do local v=K.coral(f,"reef_"..rar:lower(),{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,(i-3)*170,0.36,0),Size=UDim2.fromOffset(10,10),ZIndex=52},0.94) task.delay(i*0.12,function() tw(v,0.5,{Size=UDim2.fromOffset(190,220)},Enum.EasingStyle.Back) end) end
		K.text(f,"The First Reef is complete!",46,nil,{Position=UDim2.fromScale(0,0.58),Size=UDim2.new(1,0,0,60),TextXAlignment=K.MID,ZIndex=52},K.H) K.text(f,"All 20 corals found.  +"..K.fmt(info and info.xp or 0).." XP",22,K.GOLD,{Position=UDim2.fromScale(0,0.68),Size=UDim2.new(1,0,0,34),TextXAlignment=K.MID,ZIndex=52})
		for i,q in {0.7,0.94,1.25} do sound("rbxasset://sounds/electronicpingshort.wav",q,0.4,0.2+i*0.3) end task.delay(5,function() f:Destroy() end)
	end
	return refresh
end,180)
local function intro() return player.PlayerGui:FindFirstChild("IntroGui")~=nil end
OpenBook.Event:Connect(function() if not intro() then Book.toggle() end end)
BookStamp.Event:Connect(function(id) if not Cat.ById[id] then return end if not Book.isOpen() then selected=id Book.open() task.wait(0.35) end api.stamp(id) end)
UIS.InputBegan:Connect(function(i,gp) if not gp and i.KeyCode==Enum.KeyCode.K and not intro() then Book.toggle() end end)
local pend=false local function bump() if Book.isOpen() and not pend then pend=true task.delay(0.2,function() pend=false if Book.isOpen() then Book.refresh() end end) end end
player:GetAttributeChangedSignal("BagCount"):Connect(bump) player:GetAttributeChangedSignal("Page1Done"):Connect(bump)
task.spawn(function() local PC=R:WaitForChild("PageComplete",10) if PC then PC.OnClientEvent:Connect(function(info) task.wait(1.4) if not Book.isOpen() then Book.open() task.wait(0.5) end api.party(info) end) end end)
