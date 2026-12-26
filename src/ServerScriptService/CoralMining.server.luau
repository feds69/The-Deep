-- CoralMining: player data (load, save, bag, gear), mining, selling, the Coral Book and the pearl shop. The server decides everything here.
local Progression=require(game.ServerScriptService:WaitForChild("Progression"))
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local DSS=game:GetService("DataStoreService")
local C=require(RS.CoralConfig)
local S=require(RS.ShopConfig)
local R=RS.Remotes
local reef=workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local store do local ok,s=pcall(function() return DSS:GetDataStore("DeepSong_v1") end) if ok then store=s end end
local Save=require(script.Parent:WaitForChild("SaveStore"))
local STUDIO=game:GetService("RunService"):IsStudio()
local ME=game.JobId~="" and game.JobId or "studio" -- this server's name on the save lock
local function num(v,d) v=tonumber(v) if not v or v~=v or math.abs(v)==math.huge then return d end return v end
local function ready(plr) return plr:GetAttribute("Loaded")==true and plr:FindFirstChild("Inventory")~=nil end
local Cat=require(RS:WaitForChild("CoralCatalog"))
local L=require(RS:WaitForChild("LevelConfig"))

-- ===== Page 1 complete (all 20 Book corals): once per player, saved as Page1Done =====
local PageDone=R:FindFirstChild("PageComplete") or Instance.new("RemoteEvent") PageDone.Name="PageComplete" PageDone.Parent=R
local Notify=RS:WaitForChild("Notify")
local function checkPage1(plr)
	if not plr.Parent or plr:GetAttribute("Page1Done") or not plr:FindFirstChild("Book") then return end
	for _,sp in ipairs(Cat.Book) do if not plr.Book:FindFirstChild(sp.id) then return end end
	plr:SetAttribute("Page1Done",true)
	-- XP that lifts you to at least Level 20 ("Coral Cracker"); a flat bonus if you're already past it
	local lv,xp=plr:GetAttribute("Level") or 1,plr:GetAttribute("XP") or 0
	local need=-xp for l=lv,19 do need+=L.xpFor(l) end
	local reward=math.max(need,2500)
	local mult=plr:GetAttribute("XPMult") or 1
	Progression.Award(plr,math.ceil(reward/mult))
	PageDone:FireClient(plr,{page=1,xp=reward})
	Notify:FireAllClients("The First Reef charted!",plr.DisplayName.." completed Page 1 of the Coral Book.")
end
local Eco=require(RS:WaitForChild("Economy"))
local function countBook(plr) -- stamps of page 1 and of page II (hybrids)
	local a,b=Cat.stamps(plr) plr:SetAttribute("BookCount",a) plr:SetAttribute("BookHybrids",b)
	if b>=#Cat.Hybrids and not plr:GetAttribute("S_Page2") then -- page II is full: once per player
		plr:SetAttribute("S_Page2",1)
		task.delay(1.6,function()
			if not plr.Parent then return end
			local n,xp=Eco.pearls(plr,30),Eco.xp(plr,1000) plr.leaderstats.Pearls.Value+=n Progression.Award(plr,xp)
			PageDone:FireClient(plr,{page=2,xp=xp,pearls=n})
			Notify:FireAllClients("Every hybrid bred!",plr.DisplayName.." completed page II of the Coral Book.")
		end)
	end
end
do local be=game.ServerStorage:FindFirstChild("CheckPage1") or Instance.new("BindableEvent") be.Name="CheckPage1" be.Parent=game.ServerStorage be.Event:Connect(checkPage1) end

-- ===== coral bag helpers =====
-- Inventory = IntValues named by species id (count). Book = BoolValues named by species id.
local function bagCount(plr)
	local n=0 local inv=plr:FindFirstChild("Inventory")
	if inv then for _,v in ipairs(inv:GetChildren()) do if v:IsA("IntValue") then n+=v.Value end end end
	return n
end
local function bagCap(plr)
	local cap=S.Bags[1].cap local owned=plr:FindFirstChild("Owned")
	for _,b in ipairs(S.Bags) do if b.price==0 or (owned and owned:FindFirstChild(b.id)) then cap=math.max(cap,b.cap) end end
	return cap+(plr:GetAttribute("BonusBag") or 0)+(plr:GetAttribute("ExtraBag") or 0)
end
local function refreshBag(plr)
	plr:SetAttribute("BagCount",bagCount(plr)) plr:SetAttribute("BagCap",bagCap(plr))
end
local function addCoral(plr,id,n)
	local inv=plr:FindFirstChild("Inventory") if not inv or not Cat.ById[id] then return end
	local v=inv:FindFirstChild(id) or Instance.new("IntValue") v.Name=id
	v.Value+=n v.Parent=inv
	refreshBag(plr)
end
local function nearFinn(plr) -- near the Sell shop's pad, or the Fishmonger's counter in Harbour Town
	local char=plr.Character if not char then return false end
	for _,p in ipairs(game:GetService("CollectionService"):GetTagged("SellSpot")) do if (char:GetPivot().Position-p.Position).Magnitude<=20 then return true end end
	for _,p in ipairs(game:GetService("CollectionService"):GetTagged("ShopPad")) do
		if p:GetAttribute("Kind")=="sell" and (char:GetPivot().Position-p.Position).Magnitude<=30 then return true end
	end
	return false
end

-- ===== player data =====
local receipts={} -- [player]={purchase ids already granted}
local MSG_LOAD="The Deep couldn't load your save just now. Nothing is lost. Please rejoin in a minute."
local MSG_LOST="Your save is open on another server. Please rejoin."
local function setup(plr)
	local ls=Instance.new("Folder") ls.Name="leaderstats" ls.Parent=plr
	local pearls=Instance.new("IntValue",ls) pearls.Name="Pearls"
	local inv=Instance.new("Folder") inv.Name="Inventory" inv.Parent=plr
	local book=Instance.new("Folder") book.Name="Book" book.Parent=plr
	local owned=Instance.new("Folder") owned.Name="Owned" owned.Parent=plr
	local function own(id) if not owned:FindFirstChild(id) then local b=Instance.new("BoolValue",owned) b.Name=id b.Value=true end end
	own("coral") own("basic")
	plr:SetAttribute("Pick","coral") plr:SetAttribute("Goggles","basic")
	local lvl,xp=1,0
	do
		local state,data="failed","no data store"
		if store then state,data=Save.load(store,"p"..plr.UserId,ME,STUDIO and 1 or 6,task.wait) end
		if not plr.Parent then if state~="failed" then Save.save(store,"p"..plr.UserId,ME,{},{},true,3,task.wait) end return end -- left while loading: only let go of the lock
		if state=="failed" then
			-- never carry on with an empty save: it would overwrite the real one
			if not STUDIO then warn("[Save] could not load "..plr.Name..": "..tostring(data)) plr:Kick(MSG_LOAD) return end
			plr:SetAttribute("NoSave",true)
		end
		receipts[plr]=state=="ok" and type(data.receipts)=="table" and data.receipts or {}
		if state=="ok" then
			lvl=num(data.level,1) xp=num(data.xp,0)
			pearls.Value=math.max(0,math.floor(num(data.pearls,0)))
			for _,id in ipairs(data.owned or {}) do if S.ById[id] and not owned:FindFirstChild(id) then local b=Instance.new("BoolValue",owned) b.Name=id b.Value=true end end
			if data.pick and owned:FindFirstChild(data.pick) then plr:SetAttribute("Pick",data.pick) end
			if data.goggles and owned:FindFirstChild(data.goggles) then plr:SetAttribute("Goggles",data.goggles) end
			for k,v in pairs(data.inv or {}) do
				if Cat.ById[k] and type(v)=="number" and v>0 then
					local iv=Instance.new("IntValue") iv.Name=k iv.Value=math.floor(v) iv.Parent=inv
				elseif C.ByName[k] and type(v)=="number" and v>0 then
					-- old save: shards are gone, pay them out at their old value
					pearls.Value+=math.floor(v)*C.ByName[k].value
				end
			end
			for _,id in ipairs(data.book or {}) do if Cat.ById[id] and Cat.ById[id].book and not book:FindFirstChild(id) then local b=Instance.new("BoolValue") b.Name=id b.Value=true b.Parent=book end end
			if data.page1 then plr:SetAttribute("Page1Done",true) end
			if data.tut then plr:SetAttribute("TutorialDone",true) end
			-- district progress (Districts.server): any S_ attribute
			for k,v in pairs(type(data.ext)=="table" and data.ext or {}) do if type(k)=="string" and k:sub(1,2)=="S_" and (type(v)=="number" or type(v)=="string") then plr:SetAttribute(k,v) end end
		end
	end
	local function applyGear()
		local p=S.ById[plr:GetAttribute("Pick")] local g=S.ById[plr:GetAttribute("Goggles")]
		plr:SetAttribute("PickPower",p and p.power or 1)
		plr:SetAttribute("MaxBreath",S.BaseAir+(g and g.air or 0)+(plr:GetAttribute("BonusAir") or 0)+(plr:GetAttribute("ExtraAir") or 0))
	end
	applyGear()
	refreshBag(plr)
	countBook(plr)
	owned.ChildAdded:Connect(function() refreshBag(plr) end)
	plr:GetAttributeChangedSignal("BonusBag"):Connect(function() refreshBag(plr) end)
	plr:GetAttributeChangedSignal("ExtraBag"):Connect(function() refreshBag(plr) end) plr:GetAttributeChangedSignal("ExtraAir"):Connect(applyGear)
	plr:GetAttributeChangedSignal("Pick"):Connect(applyGear) plr:GetAttributeChangedSignal("Goggles"):Connect(applyGear) plr:GetAttributeChangedSignal("BonusAir"):Connect(applyGear)
	-- anything that adds or takes coral (mining, trades, prizes, breeding) keeps the bag count right by itself
	for _,v in ipairs(inv:GetChildren()) do v.Changed:Connect(function() refreshBag(plr) end) end
	inv.ChildAdded:Connect(function(v) if v:IsA("IntValue") then v.Changed:Connect(function() refreshBag(plr) end) refreshBag(plr) end end)
	Progression.Init(plr,lvl,xp)
	plr:SetAttribute("Loaded",true)
	task.delay(6,checkPage1,plr) -- old saves that already hold all 20
end
local KNOWN={} for _,k in {"pearls","inv","owned","pick","goggles","level","xp","book","page1","tut","ext","receipts"} do KNOWN[k]=true end
local function snapshot(plr)
	local data={pearls=plr.leaderstats.Pearls.Value,inv={},owned={},pick=plr:GetAttribute("Pick"),goggles=plr:GetAttribute("Goggles"),level=plr:GetAttribute("Level"),xp=plr:GetAttribute("XP")}
	for _,b in ipairs(plr.Owned:GetChildren()) do table.insert(data.owned,b.Name) end
	for _,v in ipairs(plr.Inventory:GetChildren()) do if v.Value>0 then data.inv[v.Name]=v.Value end end
	data.book={} for _,b in ipairs(plr.Book:GetChildren()) do table.insert(data.book,b.Name) end
	data.page1=plr:GetAttribute("Page1Done") or nil
	data.tut=plr:GetAttribute("TutorialDone") or nil
	data.ext={} for k,v in pairs(plr:GetAttributes()) do if k:sub(1,2)=="S_" then data.ext[k]=v end end
	local rc=receipts[plr] or {} while #rc>50 do table.remove(rc,1) end if #rc>0 then data.receipts=rc end
	return data
end
-- one save at a time per player. leaving=true also lets go of the lock. Returns true once the save is really stored.
local busy,gone,inflight={},{},0
local function save(plr,leaving)
	if not store or not plr:GetAttribute("Loaded") or plr:GetAttribute("NoSave") then return false end
	inflight+=1
	while busy[plr] do task.wait(0.1) end
	if gone[plr] then inflight-=1 return true end
	busy[plr]=true
	local ok,why=Save.save(store,"p"..plr.UserId,ME,snapshot(plr),KNOWN,leaving,leaving and 6 or 3,task.wait)
	busy[plr]=nil inflight-=1
	if ok and leaving then gone[plr]=true end
	if not ok then
		warn("[Save] "..plr.Name..": "..tostring(why))
		if why=="another server has this save" and plr.Parent then plr:SetAttribute("NoSave",true) plr:Kick(MSG_LOST) end
	end
	return ok
end
Players.PlayerAdded:Connect(setup)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
Players.PlayerRemoving:Connect(function(p) save(p,true) receipts[p]=nil task.delay(30,function() gone[p]=nil end) end)
game:BindToClose(function()
	if STUDIO then return end
	for _,p in ipairs(Players:GetPlayers()) do task.spawn(save,p,true) end
	local t0=os.clock() task.wait(0.5) while inflight>0 and os.clock()-t0<26 do task.wait(0.1) end
end)
task.spawn(function() while true do task.wait(120) for _,p in ipairs(Players:GetPlayers()) do task.spawn(save,p) task.wait(0.15) end end end)
-- other server scripts: SaveApi:Invoke(player,"save") saves now, ("has",id) and ("add",id) remember Robux purchases
do local f=game.ServerStorage:FindFirstChild("SaveApi") or Instance.new("BindableFunction") f.Name="SaveApi" f.Parent=game.ServerStorage
	f.OnInvoke=function(plr,what,id)
		if what=="save" then return STUDIO or save(plr) end
		local rc=receipts[plr] if not rc then return false end
		if what=="has" then return table.find(rc,id)~=nil elseif what=="add" then table.insert(rc,id) return true end
	end
end

-- ===== coral state =====
local Spawner=require(script.Parent:WaitForChild("CoralSpawner"))
local function maxHP(m)
	local sp=Cat.ById[m:GetAttribute("Species") or ""]
	if sp then return sp.hp end
	return C.Tiers[m:GetAttribute("Tier") or 1].hp
end
for _,m in ipairs(reef:GetChildren()) do
	if m:GetAttribute("Mineable") then
		local sp=Cat.ById[m:GetAttribute("Species") or ""]
		m:SetAttribute("HP",maxHP(m)) m:SetAttribute("MaxHP",maxHP(m))
		if sp then m:SetAttribute("Rarity",sp.rarity) m:SetAttribute("MinPower",sp.minPower) end
	end
end
local function setVisible(m,on)
	for _,p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Name~="Root" then
			if p:GetAttribute("T0")==nil then p:SetAttribute("T0",p.Transparency) end
			p.Transparency=on and p:GetAttribute("T0") or 1
			p.CanQuery=on
		elseif p:IsA("Light") or p:IsA("ParticleEmitter") then p.Enabled=on end
	end
end
local last={}
Players.PlayerRemoving:Connect(function(p) last[p]=nil end)
-- effects go only to players close enough to see them
local function fxNear(m,kind,who)
	local at=m:GetPivot().Position
	for _,p in ipairs(Players:GetPlayers()) do local c=p.Character local h=c and c:FindFirstChild("HumanoidRootPart") if p==who or h and (h.Position-at).Magnitude<150 then R.MineFX:FireClient(p,m,kind,who) end end
end
local function count(plr,key,n) plr:SetAttribute(key,(plr:GetAttribute(key) or 0)+n) end -- lifetime totals for Goals; S_ attributes are saved
R.Mine.OnServerEvent:Connect(function(plr,m)
	if not ready(plr) then return end
	if typeof(m)~="Instance" or m.Parent~=reef or not m:GetAttribute("Mineable") or m:GetAttribute("Broken") then return end
	local char=plr.Character local hrp=char and char:FindFirstChild("HumanoidRootPart")
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health<=0 then return end
	if not char:FindFirstChild("Coral Pick") then return end
	if (m:GetPivot().Position-hrp.Position).Magnitude>C.PickRange+6 then return end
	local now=os.clock() if last[plr] and now-last[plr]<C.SwingCooldown-0.08 then return end last[plr]=now
	local sp=Cat.ById[m:GetAttribute("Species") or ""]
	local power=plr:GetAttribute("PickPower") or 1
	-- every coral needs a minimum pick power: weaker picks just bounce off
	if sp and power<sp.minPower then R.MineFX:FireClient(plr,m,"locked",plr) return end
	-- full bag: the pick won't bite until you sell or add corals to the Book
	if bagCount(plr)>=bagCap(plr) then R.MineFX:FireClient(plr,m,"bagfull",plr) return end
	local hp=(m:GetAttribute("HP") or 1)-power
	m:SetAttribute("HP",math.max(0,hp))
	local LC=require(game.ReplicatedStorage.LevelConfig) local tierN=m:GetAttribute("Tier") or 1
	local rar=sp and Cat.Rarities[sp.rarity]
	if hp>0 then fxNear(m,"hit",plr) Progression.Award(plr,sp and sp.xpHit or LC.HitXP[tierN] or 1) return end
	Progression.Award(plr,sp and sp.xpBreak or LC.BreakXP[tierN] or 10)
	-- break
	local tier=C.Tiers[m:GetAttribute("Tier") or 1]
	m:SetAttribute("Broken",true)
	fxNear(m,"break",plr)
	if sp then
		addCoral(plr,sp.id,1) count(plr,"S_Mined",1) if rar and rar.order>(plr:GetAttribute("S_BestRarity") or 0) then plr:SetAttribute("S_BestRarity",rar.order) end
		R.ShardGain:FireClient(plr,sp.id,1,m:GetPivot().Position)
	end
	setVisible(m,false)
	if m:GetAttribute("Zone") then
		Spawner.Broken(m) -- spawner grows a new coral later at a different random spot
	else
		task.delay(rar and rar.respawn or tier.respawn,function()
			if not m.Parent then return end
			m:SetAttribute("HP",maxHP(m)) m:SetAttribute("Broken",false)
			setVisible(m,true) fxNear(m,"regrow")
		end)
	end
end)
Spawner.Start()

-- ===== selling at the Sell shop pad =====
local function sellOf(plr,id,n)
	local sp=Cat.ById[id] local v=plr.Inventory:FindFirstChild(id)
	if not sp or not v or v.Value<=0 then return 0,0 end
	n=math.clamp(math.floor(num(n,v.Value)),1,v.Value)
	v.Value-=n
	local total=math.floor(n*sp.value*(plr:GetAttribute("PearlMult") or 1)*(plr:GetAttribute("PotionPearlMult") or 1)*(plr:GetAttribute("FriendMult") or 1))
	plr.leaderstats.Pearls.Value+=total
	count(plr,"S_Sold",n) count(plr,"S_Earned",total)
	return total,n
end
R.Sell.OnServerInvoke=function(plr)
	if not ready(plr) or not nearFinn(plr) then return 0,0 end
	local total,count=0,0
	for _,v in ipairs(plr.Inventory:GetChildren()) do
		local sp=Cat.ById[v.Name]
		if sp and v.Value>0 then local t,n=sellOf(plr,v.Name) total+=t count+=n end
	end
	refreshBag(plr)
	return total,count
end
-- Bag window actions: ("sell", id, n) needs the Sell shop nearby; ("book", id) works anywhere
local CA=R:FindFirstChild("CoralAction") or Instance.new("RemoteFunction") CA.Name="CoralAction" CA.Parent=R
CA.OnServerInvoke=function(plr,action,id,n)
	if not ready(plr) then return false,"Still loading" end
	-- Sell window: ("sellcount", n) sells n coral, cheapest first so rarer coral is kept
	if action=="sellcount" then
		if not nearFinn(plr) then return false,"Stand on the Sell pad" end
		local want=tonumber(id) if not want or want~=want then return false,"Pick an amount" end
		want=math.floor(want) if want<1 then return false,"Pick an amount" end
		local list={}
		for _,v in ipairs(plr.Inventory:GetChildren()) do local sp=Cat.ById[v.Name] if sp and v.Value>0 then list[#list+1]={v.Name,sp.value,v.Value} end end
		table.sort(list,function(a,b) return a[2]<b[2] end)
		local total,count=0,0
		for _,e in ipairs(list) do if want<=0 then break end local k=math.min(want,e[3]) local t,c=sellOf(plr,e[1],k) total+=t count+=c want-=c end
		refreshBag(plr)
		if count==0 then return false,"No coral to sell" end
		return true,total,count
	end
	if type(id)~="string" or not Cat.ById[id] then return false,"Unknown coral" end
	local v=plr.Inventory:FindFirstChild(id)
	if not v or v.Value<=0 then return false,"You don't have that coral" end
	if action=="sell" then
		if not nearFinn(plr) then return false,"Stand on the pad at the Sell shop" end
		local t,c=sellOf(plr,id,n) refreshBag(plr)
		return true,t,c
	elseif action=="book" then
		local sp=Cat.ById[id]
		if not sp.book then return false,"Plain coral doesn't go in the Book" end
		if plr.Book:FindFirstChild(id) then return false,"Already in your Book" end
		if sp.page==2 and not plr:GetAttribute("Page1Done") then return false,"Fill the First Reef page first" end
		v.Value-=1
		local b=Instance.new("BoolValue") b.Name=id b.Value=true b.Parent=plr.Book
		refreshBag(plr)
		countBook(plr)
		task.delay(1.6,checkPage1,plr) -- after the stamp-in animation
		if Cat.Rarities[sp.rarity].order>=5 then Notify:FireAllClients("New discovery",plr.DisplayName.." added a Legendary "..sp.name.." to their Book.") end
		return true,sp.name
	end
	return false,"Unknown action"
end

-- ===== shop: buy & equip =====
local function helmet(plr,id,look) if id=="abyssal" and look then plr:SetAttribute("S_Helmet",look=="abyssal2" and 2 or 1) end end -- the Abyssal Helmet comes in two shapes
R.Buy.OnServerInvoke=function(plr,id,look)
	if not ready(plr) then return false,"Still loading" end
	local it=type(id)=="string" and S.ById[id] if not it then return false,"Unknown item" end
	if it.robux and not it.pearlsOk then return false,"Only in the Store" end
	if plr.Owned:FindFirstChild(id) then return false,"Already owned" end
	local pv=plr.leaderstats.Pearls
	if pv.Value<it.price then return false,"Not enough pearls" end
	pv.Value-=it.price
	local b=Instance.new("BoolValue",plr.Owned) b.Name=id b.Value=true
	if it.category=="Bags" then refreshBag(plr) return true,"Purchased" end
	helmet(plr,id,look) plr:SetAttribute(it.category=="Picks" and "Pick" or "Goggles",id)
	return true,"Purchased"
end
R.Equip.OnServerInvoke=function(plr,id,look)
	if not ready(plr) then return false end
	local it=type(id)=="string" and S.ById[id] if not it or not plr.Owned:FindFirstChild(id) or it.category=="Bags" then return false end
	helmet(plr,id,look) plr:SetAttribute(it.category=="Picks" and "Pick" or "Goggles",id) return true
end
