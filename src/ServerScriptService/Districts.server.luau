-- Districts: makes every island district actually do something.
-- Trading Plaza (player trades), Breeding Lab, Crafting Workshop (workbench + cauldron potions),
-- Spin Wheel (daily), Shipwreck Cove (Coral Rush battle), Boat Dock (Reef II gate), Leaderboard wall.
-- Everything is server-checked. New progress is saved by CoralMining through the S_ attribute list (Districts.SaveKeys).
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local DSS=game:GetService("DataStoreService")
local HttpService=game:GetService("HttpService")
local Cat=require(RS:WaitForChild("CoralCatalog"))
local Progression=require(game.ServerScriptService:WaitForChild("Progression"))
local R=RS:WaitForChild("Remotes")
local Notify=RS:WaitForChild("Notify")
local isl=workspace:WaitForChild("Island")
local D=isl:WaitForChild("Districts")

local Fn=R:FindFirstChild("District") or Instance.new("RemoteFunction") Fn.Name="District" Fn.Parent=R
local Ev=R:FindFirstChild("DistrictEvt") or Instance.new("RemoteEvent") Ev.Name="DistrictEvt" Ev.Parent=R

local rng=Random.new()
local function now() return os.time() end
local function pearls(plr) return plr.leaderstats.Pearls end
local function inv(plr) return plr:FindFirstChild("Inventory") end
local function count(plr,id) local v=inv(plr) and inv(plr):FindFirstChild(id) return v and v.Value or 0 end
local function refreshBag(plr)
	local n=0 for _,v in ipairs(inv(plr):GetChildren()) do if v:IsA("IntValue") then n+=v.Value end end
	plr:SetAttribute("BagCount",n)
end
local function give(plr,id,n)
	local i=inv(plr) local v=i:FindFirstChild(id) or Instance.new("IntValue") v.Name=id v.Value+=n v.Parent=i refreshBag(plr)
end
local function take(plr,id,n) local v=inv(plr):FindFirstChild(id) if not v or v.Value<n then return false end v.Value-=n refreshBag(plr) return true end
local function near(plr,pos,r)
	local c=plr.Character local h=c and c:FindFirstChild("HumanoidRootPart")
	return h and (Vector3.new(h.Position.X,0,h.Position.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude<=r
end
-- reward scale: same idea as the Golden event (rewards grow with your pick tier)
local function tier(plr) local p=plr:GetAttribute("PickPower") or 1 return ({[1]=1,[2]=2,[3]=4,[5]=8,[8]=15})[p] or math.max(1,p) end
local function bump(plr,key,n) plr:SetAttribute(key,(plr:GetAttribute(key) or 0)+(n or 1)) end

local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local function groundY(x,z) local r=workspace:Raycast(Vector3.new(x,200,z),Vector3.new(0,-400,0),rp) return r and r.Position.Y or 6 end

-- ================= prompts on every district hook =================
local function prompt(part,action,object,kind,hold)
	local old=part:FindFirstChild("DistrictPrompt") if old then old:Destroy() end
	local pp=Instance.new("ProximityPrompt") pp.Name="DistrictPrompt" pp.ActionText=action pp.ObjectText=object
	pp.HoldDuration=hold or 0 pp.MaxActivationDistance=14 pp.RequiresLineOfSight=false pp.KeyboardKeyCode=Enum.KeyCode.E pp.Parent=part
	pp.Triggered:Connect(function(plr) Ev:FireClient(plr,"open",kind) end)
	return pp
end
local function primary(m) return m:IsA("BasePart") and m or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true) end

local desk=D.BreedingLab.BreedingDesk
local bench=D.CraftingWorkshop.Workbench
local brew=D.CraftingWorkshop.Brew
local pad=D.ShipwreckCove.BattlePad
local wheel=D.SpinWheel
local ferry=D.BoatDock.Ferry
prompt(desk,"Breed corals","Breeding Lab","breed")
prompt(bench,"Craft","Workbench","craft")
prompt(brew,"Brew potions","Cauldron","brew")
prompt(primary(wheel),"Spin","Daily Wheel","spin")
prompt(primary(ferry),"Board","Ferry to Reef II","ferry")

-- Reef II: a rowboat by the cay takes you home
task.spawn(function()
	local sp=workspace:WaitForChild("World",10) and workspace.World:WaitForChild("Reef2",10) and workspace.World.Reef2:WaitForChild("Reef2Spawn",10)
	if not sp then return end
	local post=sp.Parent:FindFirstChild("ReturnPost") or Instance.new("Part") post.Name="ReturnPost" post.Anchored=true post.Size=Vector3.new(1,5,1) post.Material=Enum.Material.Wood post.Color=Color3.fromRGB(96,64,38)
	post.CFrame=sp.CFrame*CFrame.new(6,1.5,0) post.Parent=sp.Parent
	local pp=Instance.new("ProximityPrompt") pp.ActionText="Sail home" pp.ObjectText="Ferry to the island" pp.MaxActivationDistance=14 pp.RequiresLineOfSight=false pp.Parent=post
	pp.Triggered:Connect(function(plr) Ev:FireClient(plr,"sail","home") task.delay(1.2,function() local c=plr.Character if c then c:PivotTo(ferry:GetPivot()*CFrame.new(0,8,-14)) end end) end)
end)

-- Trading Plaza has no stall yet: build a small ledger desk with a sign in the middle of the plaza
local hall=workspace.Island.Districts.TradingPlaza:WaitForChild("Villa5")
local TRADE_POS=hall:GetPivot()*Vector3.new(0,0,6) -- inside the Trading Hall (villa 5), ground floor; follows the villa
local stall=D.TradingPlaza:FindFirstChild("TradeLedger")
if not stall then
	stall=Instance.new("Model") stall.Name="TradeLedger"
	local fr=workspace:Raycast(Vector3.new(TRADE_POS.X,TRADE_POS.Y+6,TRADE_POS.Z),Vector3.new(0,-12,0)) -- lands on the hall's floor
	local gy=fr and fr.Position.Y or groundY(TRADE_POS.X,TRADE_POS.Z)
	local function p(name,size,cf,col,mat) local q=Instance.new("Part") q.Name=name q.Anchored=true q.Size=size q.CFrame=cf q.Color=col q.Material=mat or Enum.Material.WoodPlanks q.TopSurface=0 q.BottomSurface=0 q.Parent=stall return q end
	local base=CFrame.new(TRADE_POS.X,gy,TRADE_POS.Z)
	local top=p("Desk",Vector3.new(8,0.6,4),base*CFrame.new(0,3.4,0),Color3.fromRGB(122,84,50))
	p("Front",Vector3.new(8,3.1,0.4),base*CFrame.new(0,1.6,1.8),Color3.fromRGB(96,64,38))
	p("SideL",Vector3.new(0.4,3.1,4),base*CFrame.new(-3.8,1.6,0),Color3.fromRGB(96,64,38))
	p("SideR",Vector3.new(0.4,3.1,4),base*CFrame.new(3.8,1.6,0),Color3.fromRGB(96,64,38))
	p("Book",Vector3.new(2.4,0.3,1.7),base*CFrame.new(-1,3.85,0)*CFrame.Angles(0,0.2,0),Color3.fromRGB(150,40,36),Enum.Material.Fabric)
	p("Scales",Vector3.new(0.3,1.6,0.3),base*CFrame.new(2,4.5,0),Color3.fromRGB(196,150,70),Enum.Material.Metal)
	local sign=p("Sign",Vector3.new(7,1.8,0.3),base*CFrame.new(0,6.4,-1.6),Color3.fromRGB(110,74,44))
	p("PostL",Vector3.new(0.4,6.6,0.4),base*CFrame.new(-3.2,3.3,-1.6),Color3.fromRGB(80,54,32))
	p("PostR",Vector3.new(0.4,6.6,0.4),base*CFrame.new(3.2,3.3,-1.6),Color3.fromRGB(80,54,32))
	for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
		local sg=Instance.new("SurfaceGui",sign) sg.Face=face sg.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud sg.PixelsPerStud=40 sg.LightInfluence=0.6
		local t=Instance.new("TextLabel",sg) t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text="TRADING LEDGER" t.TextScaled=true
		t.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Bold) t.TextColor3=Color3.fromRGB(250,232,190)
	end
	stall.PrimaryPart=top stall.Parent=D.TradingPlaza
end
prompt(stall.PrimaryPart,"Trade","Trading Ledger","trade")

-- ================= Trading =================
-- sessions[plr]=session; session={a=,b=,offer={[plr]={pearls=,items={}}},ready={}}
local sessions,invites={},{}
local function tradeState(s)
	local function pack(p) local o=s.offer[p] return {name=p.DisplayName,uid=p.UserId,pearls=o.pearls,items=o.items,ready=s.ready[p]==true} end
	Ev:FireClient(s.a,"trade_state",{me=pack(s.a),them=pack(s.b)})
	Ev:FireClient(s.b,"trade_state",{me=pack(s.b),them=pack(s.a)})
end
local function endTrade(s,msg)
	for _,p in ipairs({s.a,s.b}) do sessions[p]=nil if p.Parent then Ev:FireClient(p,"trade_end",msg) end end
end
local function validOffer(p,o)
	if pearls(p).Value<o.pearls then return false end
	for id,n in pairs(o.items) do if count(p,id)<n then return false end end
	return true
end
local function doTrade(s)
	if not (validOffer(s.a,s.offer[s.a]) and validOffer(s.b,s.offer[s.b])) then endTrade(s,"Trade cancelled: someone no longer has their items.") return end
	local function move(from,to)
		local o=s.offer[from]
		pearls(from).Value-=o.pearls pearls(to).Value+=o.pearls
		for id,n in pairs(o.items) do take(from,id,n) give(to,id,n) end
	end
	move(s.a,s.b) move(s.b,s.a)
	bump(s.a,"S_Trades") bump(s.b,"S_Trades")
	endTrade(s,"Trade complete!")
end
Players.PlayerRemoving:Connect(function(p) local s=sessions[p] if s then endTrade(s,"The other player left.") end invites[p]=nil end)

-- ================= Breeding =================
local NEXT={Common="Uncommon",Uncommon="Rare",Rare="Epic",Epic="Legendary",Legendary="Legendary"}
local BREED_TIME={Common=30,Uncommon=60,Rare=120,Epic=240,Legendary=480}
local function bookOfRarity(r) local t={} for _,sp in ipairs(Cat.Book) do if sp.rarity==r then table.insert(t,sp) end end return t end

-- ================= Crafting & potions =================
local CRAFT={
	{id="net",name="Reinforced Net",desc="+10 bag space (forever). Up to 3.",max=3,attr="S_CraftBag",step=10,cost={plain_shallows=25,plain_twilight=10},pearls=500},
	{id="valve",name="Brass Air Valve",desc="+10 air (forever). Up to 3.",max=3,attr="S_CraftAir",step=10,cost={plain_twilight=15,plain_trench=8},pearls=1500},
	{id="lens",name="Book Lens",desc="+15% pearls from selling (forever).",max=1,attr="S_CraftLens",step=1,cost={plain_trench=20,plain_caves=6},pearls=6000},
}
local POTIONS={
	{id="pearl",name="Pearl Tonic",desc="2x pearls from selling for 10 min",attr="S_PotPearl",mins=10,cost={plain_shallows=20},pearls=150},
	{id="xp",name="Sage Draught",desc="2x XP for 10 min",attr="S_PotXP",mins=10,cost={plain_twilight=12},pearls=300},
	{id="air",name="Deep Lung",desc="+30 air for 10 min",attr="S_PotAir",mins=10,cost={plain_trench=8},pearls=600},
}
local function canPay(plr,r) if pearls(plr).Value<(r.pearls or 0) then return false,"Not enough pearls" end
	for id,n in pairs(r.cost) do if count(plr,id)<n then return false,"Need "..n.." "..Cat.ById[id].name end end return true end
local function pay(plr,r) pearls(plr).Value-=(r.pearls or 0) for id,n in pairs(r.cost) do take(plr,id,n) end end
-- live effects: other scripts read PotionPearlMult / PotionXPMult / CraftAirBonus etc.
local function applyEffects(plr)
	local t=now()
	local pm=((plr:GetAttribute("S_PotPearl") or 0)>t and 2 or 1)*((plr:GetAttribute("S_CraftLens") or 0)>0 and 1.15 or 1)
	local xm=(plr:GetAttribute("S_PotXP") or 0)>t and 2 or 1
	local air=((plr:GetAttribute("S_PotAir") or 0)>t and 30 or 0)+(plr:GetAttribute("S_CraftAir") or 0)
	if plr:GetAttribute("PotionPearlMult")~=pm then plr:SetAttribute("PotionPearlMult",pm) end
	if plr:GetAttribute("PotionXPMult")~=xm then plr:SetAttribute("PotionXPMult",xm) end
	if plr:GetAttribute("ExtraAir")~=air then plr:SetAttribute("ExtraAir",air) end
	local bag=plr:GetAttribute("S_CraftBag") or 0
	if plr:GetAttribute("ExtraBag")~=bag then plr:SetAttribute("ExtraBag",bag) end
end
task.spawn(function() while true do for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute("Loaded") then applyEffects(p) end end task.wait(1) end end)

-- ================= Daily spin =================
local PRIZES={ -- weights; label shown on the wheel
	{label="Pearls",w=30,give=function(p) local n=60*tier(p) pearls(p).Value+=n return n.." pearls" end},
	{label="Big Pearls",w=8,give=function(p) local n=300*tier(p) pearls(p).Value+=n return n.." pearls!" end},
	{label="XP",w=22,give=function(p) local n=150*tier(p) Progression.Award(p,n) return n.." XP" end},
	{label="Pearl Tonic",w=12,give=function(p) p:SetAttribute("S_PotPearl",math.max(now(),p:GetAttribute("S_PotPearl") or 0)+600) return "Pearl Tonic (10 min)" end},
	{label="Sage Draught",w=12,give=function(p) p:SetAttribute("S_PotXP",math.max(now(),p:GetAttribute("S_PotXP") or 0)+600) return "Sage Draught (10 min)" end},
	{label="Reef Coral",w=12,give=function(p) local r=({"reef_common","reef_uncommon","reef_rare"})[rng:NextInteger(1,3)] give(p,r,1) return "a "..Cat.ById[r].rarity.." Reef Coral" end},
	{label="Jackpot",w=4,give=function(p) local n=1500*tier(p) pearls(p).Value+=n give(p,"reef_epic",1) return "JACKPOT! "..n.." pearls + Epic Reef Coral" end},
}
local SPIN_COOLDOWN=24*3600

-- ================= Coral Rush (Shipwreck Cove) =================
local rush={state="idle",queue={},score={}}
local RUSH_LEN,RUSH_MIN=60,(game:GetService("RunService"):IsStudio() and 1 or 2)
local function rushBroadcast() local names={} for p in pairs(rush.queue) do table.insert(names,p.DisplayName) end
	for _,p in ipairs(Players:GetPlayers()) do Ev:FireClient(p,"rush_lobby",{state=rush.state,players=names,need=RUSH_MIN}) end end
local orbFolder=Instance.new("Folder") orbFolder.Name="RushOrbs" orbFolder.Parent=workspace
local function spawnOrb()
	local c=pad.Position local a=rng:NextNumber(0,math.pi*2) local r=rng:NextNumber(8,48)
	local x,z=c.X+math.cos(a)*r,c.Z+math.sin(a)*r
	local o=Instance.new("Part") o.Name="RushCoral" o.Shape=Enum.PartType.Ball o.Size=Vector3.new(2.4,2.4,2.4) o.Anchored=true o.CanCollide=false
	o.Material=Enum.Material.Neon o.Color=Color3.fromRGB(255,120,90) o.Position=Vector3.new(x,groundY(x,z)+2.4,z)
	local l=Instance.new("PointLight",o) l.Color=o.Color l.Range=10 l.Brightness=1.5 l.Shadows=false
	o.Parent=orbFolder
	local taken=false
	o.Touched:Connect(function(hit)
		if taken or rush.state~="live" then return end
		local plr=Players:GetPlayerFromCharacter(hit.Parent) if not plr or not rush.queue[plr] then return end
		taken=true rush.score[plr]=(rush.score[plr] or 0)+1 o:Destroy()
		Ev:FireClient(plr,"rush_score",rush.score[plr])
		task.delay(1.5,function() if rush.state=="live" then spawnOrb() end end)
	end)
end
local function runRush()
	rush.state="countdown" rushBroadcast()
	for i=10,1,-1 do for p in pairs(rush.queue) do Ev:FireClient(p,"rush_count",i) end task.wait(1) end
	local n=0 for p in pairs(rush.queue) do if p.Parent then n+=1 end end
	if n<(rush.force and 1 or RUSH_MIN) then rush.state="idle" rush.force=nil rushBroadcast() return end
	rush.force=nil
	rush.state="live" rush.score={} for p in pairs(rush.queue) do rush.score[p]=0 end
	for i=1,24 do spawnOrb() end
	for p in pairs(rush.queue) do Ev:FireClient(p,"rush_start",RUSH_LEN) end
	Notify:FireAllClients("Coral Rush!","A Coral Rush started at Shipwreck Cove.")
	task.wait(RUSH_LEN)
	rush.state="ending" orbFolder:ClearAllChildren()
	local list={} for p,s in pairs(rush.score) do if p.Parent then table.insert(list,{p=p,s=s}) end end
	table.sort(list,function(a,b) return a.s>b.s end)
	local results={}
	for i,e in ipairs(list) do
		local prize=(i==1 and e.s>0) and 250*tier(e.p) or 40*tier(e.p)+e.s*5*tier(e.p)
		pearls(e.p).Value+=prize Progression.Award(e.p,40+e.s*6)
		if i==1 and e.s>0 then bump(e.p,"S_RushWins") end
		table.insert(results,{name=e.p.DisplayName,score=e.s,prize=prize})
	end
	for _,e in ipairs(list) do Ev:FireClient(e.p,"rush_end",results) end
	if list[1] and list[1].s>0 then Notify:FireAllClients("Coral Rush won",list[1].p.DisplayName.." won with "..list[1].s.." corals!") end
	rush.queue={} rush.score={} rush.state="idle" rushBroadcast()
end
pad.Touched:Connect(function(hit)
	local plr=Players:GetPlayerFromCharacter(hit.Parent)
	if not plr or rush.queue[plr] or (rush.state~="idle" and rush.state~="countdown") then return end
	rush.queue[plr]=true rushBroadcast()
	local n=0 for _ in pairs(rush.queue) do n+=1 end
	if rush.state=="idle" and n>=RUSH_MIN then task.spawn(runRush) end
end)
Players.PlayerRemoving:Connect(function(p) rush.queue[p]=nil rush.score[p]=nil end)
do -- pad label
	local bb=pad:FindFirstChild("RushTag") or Instance.new("BillboardGui") bb.Name="RushTag" bb.Size=UDim2.fromOffset(240,60) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=90 bb.Parent=pad
	local t=bb:FindFirstChild("T") or Instance.new("TextLabel",bb) t.Name="T" t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
	t.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Bold) t.TextColor3=Color3.fromRGB(255,214,150)
	t.Text="CORAL RUSH\nStand here to join" local s=t:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",t) s.Thickness=2 s.Color=Color3.fromRGB(40,20,10)
end

-- ================= Remote handler =================
Fn.OnServerInvoke=function(plr,action,a,b)
	if not plr:GetAttribute("Loaded") then return false,"Still loading" end
	-- ---- breeding
	if action=="breed" then
		if not near(plr,desk.Position,20) then return false,"Go to the Breeding Lab" end
		if (plr:GetAttribute("S_BreedUntil") or 0)>0 then return false,"A tank is already busy" end
		local A,B=Cat.ById[a],Cat.ById[b]
		if type(a)~="string" or type(b)~="string" or not A or not B or A.book==false or B.book==false then return false,"Pick two Book corals" end
		if A.rarity~=B.rarity then return false,"Both corals must be the same rarity" end
		if a==b then if count(plr,a)<2 then return false,"You need two of that coral" end elseif count(plr,a)<1 or count(plr,b)<1 then return false,"You don't have those corals" end
		take(plr,a,1) take(plr,b,1)
		plr:SetAttribute("S_BreedUntil",now()+BREED_TIME[A.rarity]) plr:SetAttribute("S_BreedRarity",A.rarity)
		return true,BREED_TIME[A.rarity]
	elseif action=="breed_collect" then
		local t=plr:GetAttribute("S_BreedUntil") or 0
		if t==0 then return false,"Nothing in the tank" end
		if now()<t then return false,"Not ready yet" end
		local r=plr:GetAttribute("S_BreedRarity") or "Common"
		local up=rng:NextNumber()<0.25 and NEXT[r] or r
		local pool=bookOfRarity(up) local missing={}
		for _,sp in ipairs(pool) do if not plr.Book:FindFirstChild(sp.id) then table.insert(missing,sp) end end
		local pick=(#missing>0 and rng:NextNumber()<0.6) and missing[rng:NextInteger(1,#missing)] or pool[rng:NextInteger(1,#pool)]
		give(plr,pick.id,1)
		plr:SetAttribute("S_BreedUntil",0) bump(plr,"S_Bred")
		Progression.Award(plr,({Common=30,Uncommon=60,Rare=120,Epic=240,Legendary=480})[r])
		return true,{id=pick.id,name=pick.name,rarity=pick.rarity,upgraded=up~=r}
	-- ---- crafting / potions
	elseif action=="craft" or action=="brew" then
		local list=action=="craft" and CRAFT or POTIONS
		local where=action=="craft" and bench or brew
		if not near(plr,where.Position,20) then return false,"Go to the Crafting Workshop" end
		local r for _,x in ipairs(list) do if x.id==a then r=x end end if not r then return false,"Unknown recipe" end
		if action=="craft" and (plr:GetAttribute(r.attr) or 0)>=r.max*r.step then return false,"Already maxed" end
		local ok,err=canPay(plr,r) if not ok then return false,err end
		pay(plr,r)
		if action=="craft" then bump(plr,r.attr,r.step) else plr:SetAttribute(r.attr,math.max(now(),plr:GetAttribute(r.attr) or 0)+r.mins*60) end
		applyEffects(plr)
		return true,r.name
	elseif action=="recipes" then
		local function pack(list,craft) local out={} for _,r in ipairs(list) do
			local c={} for id,n in pairs(r.cost) do table.insert(c,{id=id,name=Cat.ById[id].name,n=n,have=count(plr,id)}) end
			table.insert(out,{id=r.id,name=r.name,desc=r.desc,pearls=r.pearls,cost=c,
				level=craft and math.floor((plr:GetAttribute(r.attr) or 0)/r.step) or nil,max=r.max,
				left=not craft and math.max(0,(plr:GetAttribute(r.attr) or 0)-now()) or nil}) end return out end
		return true,{craft=pack(CRAFT,true),brew=pack(POTIONS,false)}
	-- ---- spin
	elseif action=="spin" then
		if not near(plr,wheel:GetPivot().Position,22) then return false,"Go to the Spin Wheel" end
		local at=plr:GetAttribute("S_SpinAt") or 0
		if now()<at then return false,at-now() end
		local tot=0 for _,p in ipairs(PRIZES) do tot+=p.w end
		local roll,i=rng:NextNumber(0,tot),1
		for k,p in ipairs(PRIZES) do roll-=p.w if roll<=0 then i=k break end end
		plr:SetAttribute("S_SpinAt",now()+SPIN_COOLDOWN)
		local text=PRIZES[i].give(plr)
		return true,{index=i,text=text}
	elseif action=="spin_info" then
		local labels={} for _,p in ipairs(PRIZES) do table.insert(labels,p.label) end
		return true,{labels=labels,wait=math.max(0,(plr:GetAttribute("S_SpinAt") or 0)-now())}
	-- ---- ferry
	elseif action=="ferry" then
		return true,{level=plr:GetAttribute("Level") or 1,page1=plr:GetAttribute("Page1Done")==true}
	elseif action=="ferry_go" then
		if not near(plr,ferry:GetPivot().Position,40) then return false,"Board at the Boat Dock" end
		if not (plr:GetAttribute("Page1Done") and (plr:GetAttribute("Level") or 1)>=25) then return false,"The captain won't sail yet" end
		local sp=workspace:FindFirstChild("Reef2Spawn",true) if not sp then return false,"Reef II isn't charted yet" end
		task.delay(1.2,function() local c=plr.Character if c then c:PivotTo(sp.CFrame*CFrame.new(0,4,0)) end end)
		plr:SetAttribute("S_Reef2Visits",(plr:GetAttribute("S_Reef2Visits") or 0)+1)
		return true
	-- ---- trading
	elseif action=="trade_list" then
		local out={} for _,p in ipairs(Players:GetPlayers()) do if p~=plr and near(p,TRADE_POS,70) then table.insert(out,{uid=p.UserId,name=p.DisplayName,busy=sessions[p]~=nil}) end end
		return true,out
	elseif action=="trade_req" then
		local t=Players:GetPlayerByUserId(tonumber(a) or 0)
		if not t or t==plr then return false,"Player not found" end
		if not near(plr,TRADE_POS,70) or not near(t,TRADE_POS,70) then return false,"Both players must be in the Trading Plaza" end
		if sessions[plr] or sessions[t] then return false,"Already trading" end
		invites[t]=plr Ev:FireClient(t,"trade_invite",{uid=plr.UserId,name=plr.DisplayName})
		return true
	elseif action=="trade_accept" then
		local from=invites[plr] invites[plr]=nil
		if not from or not from.Parent or from.UserId~=tonumber(a) or sessions[from] or sessions[plr] then return false,"Invite expired" end
		local s={a=from,b=plr,offer={[from]={pearls=0,items={}},[plr]={pearls=0,items={}}},ready={}}
		sessions[from]=s sessions[plr]=s
		Ev:FireClient(from,"trade_open") Ev:FireClient(plr,"trade_open") tradeState(s)
		return true
	elseif action=="trade_set" then
		local s=sessions[plr] if not s or type(a)~="table" then return false end
		local o={pearls=math.clamp(math.floor(tonumber(a.pearls) or 0),0,pearls(plr).Value),items={}}
		if type(a.items)=="table" then for id,n in pairs(a.items) do
			if type(id)=="string" and Cat.ById[id] and type(n)=="number" then n=math.clamp(math.floor(n),0,count(plr,id)) if n>0 then o.items[id]=n end end end end
		s.offer[plr]=o s.ready={} tradeState(s)
		return true
	elseif action=="trade_ready" then
		local s=sessions[plr] if not s then return false end
		s.ready[plr]=true tradeState(s)
		if s.ready[s.a] and s.ready[s.b] then doTrade(s) end
		return true
	elseif action=="trade_cancel" then
		local s=sessions[plr] if s then endTrade(s,plr.DisplayName.." cancelled the trade.") end
		invites[plr]=nil
		return true
	end
	return false,"Unknown action"
end

-- ================= Deepest dive tracking (for the leaderboard) =================
task.spawn(function()
	while true do task.wait(2)
		for _,p in ipairs(Players:GetPlayers()) do
			local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if h then local d=math.floor(math.max(0,-h.Position.Y)) if d>(p:GetAttribute("S_Deepest") or 0) then p:SetAttribute("S_Deepest",d) end end
		end
	end
end)

-- ================= Leaderboard wall =================
local BOARDS={
	["Top Collectors"]={sub="Pearls",stat=function(p) return p.leaderstats.Pearls.Value end},
	["Book Masters"]={sub="Corals charted",stat=function(p) return p:GetAttribute("BookCount") or 0 end},
	["Deepest Divers"]={sub="Metres reached",stat=function(p) return p:GetAttribute("S_Deepest") or 0 end},
	["Arena Champions"]={sub="Coral Rush wins",stat=function(p) return p:GetAttribute("S_RushWins") or 0 end},
	["Rarest Finds"]={sub="Rarity score of your Book",stat=function(p) local s=0 for _,b in ipairs(p.Book:GetChildren()) do local sp=Cat.ById[b.Name] if sp then s+=(Cat.Rarities[sp.rarity] and Cat.Rarities[sp.rarity].order or 0)^2 end end return s end},
}
local ods={} for name in pairs(BOARDS) do local ok,s=pcall(function() return DSS:GetOrderedDataStore("Board_"..name:gsub(" ","")) end) if ok then ods[name]=s end end
local function drawBoard(face,title,sub,rows)
	local sg=face:FindFirstChildOfClass("SurfaceGui") if not sg then return end
	sg:ClearAllChildren()
	local bg=Instance.new("Frame",sg) bg.Size=UDim2.fromScale(1,1) bg.BackgroundColor3=Color3.fromRGB(236,214,170) bg.BorderSizePixel=0
	local st=Instance.new("UIStroke",bg) st.Color=Color3.fromRGB(96,62,30) st.Thickness=10
	local t=Instance.new("TextLabel",bg) t.BackgroundTransparency=1 t.Size=UDim2.new(1,0,0.16,0) t.Position=UDim2.fromScale(0,0.03) t.TextScaled=true t.Text=title
	t.FontFace=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Bold) t.TextColor3=Color3.fromRGB(60,34,16)
	local s=t:Clone() s.Parent=bg s.Text=sub s.Size=UDim2.new(1,0,0.07,0) s.Position=UDim2.fromScale(0,0.19) s.FontFace=Font.new("rbxasset://fonts/families/Merriweather.json") s.TextColor3=Color3.fromRGB(120,84,50)
	for i=1,8 do
		local r=rows[i]
		local l=Instance.new("TextLabel",bg) l.BackgroundTransparency=1 l.Size=UDim2.new(0.84,0,0.075,0) l.Position=UDim2.new(0.08,0,0.28+(i-1)*0.085,0)
		l.TextScaled=true l.TextXAlignment=Enum.TextXAlignment.Left l.FontFace=Font.new("rbxasset://fonts/families/SpecialElite.json")
		l.TextColor3=i==1 and Color3.fromRGB(168,42,40) or Color3.fromRGB(52,32,16)
		l.Text=r and (i..".  "..r.name) or (i..".  —")
		if r then local v=l:Clone() v.Parent=bg v.TextXAlignment=Enum.TextXAlignment.Right v.Text=tostring(r.value) end
	end
end
local wall=D.TradingPlaza.LeaderboardWall
local function refreshBoards()
	for _,board in ipairs(wall:GetChildren()) do
		local face=board:FindFirstChild("Face") local name=face and face:GetAttribute("Leaderboard") local cfg=name and BOARDS[name]
		if cfg then
			local rows={}
			-- push live players, then read the global top list; fall back to this server only
			local st=ods[name]
			if st then for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute("Loaded") then pcall(function() st:SetAsync(tostring(p.UserId),math.floor(cfg.stat(p))) end) end end end
			local ok=false
			if st then ok=pcall(function()
				local page=st:GetSortedAsync(false,8):GetCurrentPage()
				for _,e in ipairs(page) do local nm="Diver" pcall(function() nm=Players:GetNameFromUserIdAsync(tonumber(e.key)) end) table.insert(rows,{name=nm,value=e.value}) end
			end) end
			if not ok or #rows==0 then rows={}
				for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute("Loaded") then table.insert(rows,{name=p.DisplayName,value=math.floor(cfg.stat(p))}) end end
				table.sort(rows,function(x,y) return x.value>y.value end)
			end
			drawBoard(face,name,cfg.sub,rows)
		end
	end
end
task.spawn(function() task.wait(5) while true do pcall(refreshBoards) task.wait(60) end end)

-- ================= Admin hooks (AdminTools calls these; it checks the admin list) =================
local AB=game.ServerStorage:FindFirstChild("AdminDistrict") or Instance.new("BindableFunction") AB.Name="AdminDistrict" AB.Parent=game.ServerStorage
AB.OnInvoke=function(plr,action)
	if action=="rush" then
		if rush.state~="idle" then return false,"A Coral Rush is already running" end
		rush.queue[plr]=true rush.force=true
		local c=plr.Character if c then c:PivotTo(pad.CFrame*CFrame.new(0,4,0)) end
		task.spawn(runRush) return true,"Coral Rush starting at Shipwreck Cove"
	elseif action=="materials" then
		for _,sp in ipairs(Cat.Species) do give(plr,sp.id,sp.book==false and 60 or 4) end
		return true,"Gave 60 of every plain coral + 4 of every Book coral"
	elseif action=="craftall" then
		for _,r in ipairs(CRAFT) do plr:SetAttribute(r.attr,r.max*r.step) end applyEffects(plr)
		return true,"Every workbench upgrade crafted"
	elseif action=="brewall" then
		for _,r in ipairs(POTIONS) do plr:SetAttribute(r.attr,math.max(now(),plr:GetAttribute(r.attr) or 0)+r.mins*60) end applyEffects(plr)
		return true,"Every potion active for 10 min"
	elseif action=="spinreset" then plr:SetAttribute("S_SpinAt",0) return true,"Daily spin is ready again"
	elseif action=="breedready" then if (plr:GetAttribute("S_BreedUntil") or 0)>0 then plr:SetAttribute("S_BreedUntil",now()-1) return true,"Breeding tank ready" end return false,"Nothing in the tank"
	elseif action=="resetcraft" then for _,r in ipairs(CRAFT) do plr:SetAttribute(r.attr,0) end for _,r in ipairs(POTIONS) do plr:SetAttribute(r.attr,0) end applyEffects(plr) return true,"Crafts and potions reset"
	end
	return false,"Unknown"
end
