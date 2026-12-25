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
local Eco=require(RS:WaitForChild("Economy")) local MIN=Eco.Minutes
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
local function num(v) v=tonumber(v) if not v or v~=v or math.abs(v)==math.huge then return 0 end return v end -- no NaN or infinity from a client
local function saveNow(plr) local f=game.ServerStorage:FindFirstChild("SaveApi") if f and plr.Parent then task.spawn(function() f:Invoke(plr,"save") end) end end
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

local desk=D.BreedingLab:FindFirstChild("BreedingDesk")
local bench=D.CraftingWorkshop.Workbench
local brew=D.CraftingWorkshop.Brew
local pad=D.ShipwreckCove.BattlePad
local wheel=D.SpinWheel
local ferry=D.BoatDock.Ferry
local breedSpot=desk or isl:WaitForChild("Shops"):WaitForChild("Shop_Breed"):WaitForChild("GlowBox"):WaitForChild("Pad") -- the old desk is gone; breeding opens from the Breed shop pad
if desk then prompt(desk,"Breed corals","Breeding Lab","breed") end
prompt(bench,"Craft","Workbench","craft")
prompt(brew,"Brew potions","Cauldron","brew")
prompt(primary(wheel),"Spin","Daily Wheel","spin")
prompt(primary(ferry),"Board","Ferry to Reef II","ferry")

-- Reef II: the ferry at the cay's pier takes you home
task.spawn(function()
	local sp=workspace:WaitForChild("World",10) and workspace.World:WaitForChild("Reef2",10) and workspace.World.Reef2:WaitForChild("Reef2Spawn",10)
	if not sp then return end
	local post=primary(sp.Parent:WaitForChild("Ferry"))
	local pp=Instance.new("ProximityPrompt") pp.ActionText="Sail home" pp.ObjectText="Ferry to the island" pp.MaxActivationDistance=14 pp.RequiresLineOfSight=false pp.Parent=post
	pp.Triggered:Connect(function(plr) Ev:FireClient(plr,"sail","home") task.delay(1.2,function() local c=plr.Character if c then c:PivotTo(ferry:GetPivot()*CFrame.new(9.3,6.8,4)*CFrame.Angles(0,math.pi,0)) end end) end)
end)

-- Trading Plaza has no stall yet: build a small ledger desk with a sign in the middle of the plaza
-- (Dec 4) Trading Ledger removed: trading now opens from the TRADE shop pad (ShopPads script)


-- ================= Trading =================
local TRADE_POS=isl:WaitForChild("Shops"):WaitForChild("Shop_Trade"):WaitForChild("GlowBox"):WaitForChild("Pad").Position -- both players must be near the Trade shop
local TRADE_R=45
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
	saveNow(s.a) saveNow(s.b) -- both sides are stored together, so nothing can be doubled or lost
end
Players.PlayerRemoving:Connect(function(p) local s=sessions[p] if s then endTrade(s,"The other player left.") end invites[p]=nil end)

-- ================= Breeding =================
local NEXT={Common="Uncommon",Uncommon="Rare",Rare="Epic",Epic="Legendary",Legendary="Legendary"}
local BREED_TIME={Common=30,Uncommon=60,Rare=120,Epic=240,Legendary=480}
local function bookOfRarity(r) local t={} for _,sp in ipairs(Cat.Book) do if sp.rarity==r then table.insert(t,sp) end end return t end

-- ================= Crafting & potions =================
local CRAFT={
	{id="net",name="Reinforced Net",desc="+10 bag space",max=3,attr="S_CraftBag",step=10,cost={reef_common=25,reef_uncommon=10},pearls=20000},
	{id="valve",name="Brass Air Valve",desc="+10 seconds of air",max=3,attr="S_CraftAir",step=10,cost={reef_uncommon=15,tidepipe_organ=8},pearls=100000},
	{id="lens",name="Book Lens",desc="+15% pearls from selling",max=1,attr="S_CraftLens",step=1,cost={tidepipe_organ=20,reef_epic=6},pearls=1000000},
}
local POTIONS={
	{id="pearl",name="Pearl Tonic",desc="2x pearls from selling",attr="S_PotPearl",mins=10,cost={reef_common=20},minutes=MIN.Tonic},
	{id="xp",name="Sage Draught",desc="2x XP",attr="S_PotXP",mins=10,cost={reef_uncommon=12},minutes=MIN.Draught},
	{id="air",name="Deep Lung",desc="+30 seconds of air",attr="S_PotAir",mins=10,cost={tidepipe_organ=8},minutes=MIN.DeepLung},
}
local function priceOf(plr,r) return r.minutes and Eco.pearls(plr,r.minutes) or r.pearls or 0 end
local function canPay(plr,r) if pearls(plr).Value<priceOf(plr,r) then return false,"Not enough pearls" end
	for id,n in pairs(r.cost) do if count(plr,id)<n then return false,"Need "..n.." "..Cat.ById[id].name end end return true end
local function pay(plr,r) pearls(plr).Value-=priceOf(plr,r) for id,n in pairs(r.cost) do take(plr,id,n) end end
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
-- w = chance out of the total. show = what the wheel says for this player, give = hands it over and returns what was won
local function giveReef(p) local up=rng:NextNumber()<0.3 local id=Eco.coral(p,up) local n=up and 1 or 3 give(p,id,n) return {kind="coral",id=id,n=n} end
local function givePearls(m) return function(p) local n=Eco.pearls(p,m) pearls(p).Value+=n return {kind="pearls",n=n} end end
local PRIZES={
	{label="Pearls",kind="pearls",w=30,show=function(p) return Eco.pearls(p,MIN.WheelPearls) end,give=givePearls(MIN.WheelPearls)},
	{label="Big Pearls",kind="pearls",w=8,show=function(p) return Eco.pearls(p,MIN.WheelBig) end,give=givePearls(MIN.WheelBig)},
	{label="XP",kind="xp",w=22,show=function(p) return Eco.xp(p,150) end,give=function(p) local n=Eco.xp(p,150) Progression.Award(p,n) return {kind="xp",n=n} end},
	{label="Pearl Tonic",kind="tonic",w=12,give=function(p) p:SetAttribute("S_PotPearl",math.max(now(),p:GetAttribute("S_PotPearl") or 0)+600) return {kind="tonic",n=10} end},
	{label="Sage Draught",kind="draught",w=12,give=function(p) p:SetAttribute("S_PotXP",math.max(now(),p:GetAttribute("S_PotXP") or 0)+600) return {kind="draught",n=10} end},
	{label="Reef Coral",kind="coral",w=12,show=function(p) return Eco.coral(p) end,give=giveReef},
	{label="Jackpot",kind="jackpot",w=4,show=function(p) return Eco.pearls(p,MIN.WheelJackpot) end,give=function(p) local n=Eco.pearls(p,MIN.WheelJackpot) pearls(p).Value+=n local id=Eco.coral(p,true) give(p,id,1) return {kind="jackpot",n=n,id=id} end},
}
local SPIN_COOLDOWN=24*3600

-- ================= Coral Rush (Shipwreck Cove) =================
local rush={state="idle",queue={},score={}}
local RUSH_LEN,RUSH_MIN=60,(game:GetService("RunService"):IsStudio() and 1 or 2)
local rushTag -- the words over the pad
local function rushLabel() if rushTag then rushTag.Text="Coral Rush\n"..(rush.state=="idle" and "Stand here to join" or rush.state=="countdown" and "Starting! Stand here" or "Grab the corals!") end end
local function rushBroadcast() rushLabel() local names={} for p in pairs(rush.queue) do table.insert(names,p.DisplayName) end
	for _,p in ipairs(Players:GetPlayers()) do Ev:FireClient(p,"rush_lobby",{state=rush.state,players=names,need=RUSH_MIN}) end end
local orbFolder=Instance.new("Folder") orbFolder.Name="RushOrbs" orbFolder.Parent=workspace
-- the corals to grab: small copies of the real ones, inside an unseen ball that is easy to touch
local RUSH_CORALS={"mint_bubble","sand_finger","ember_fan","glowvein_lattice","starlit_crown","pebble_brain","plum_feather"}
local rushKit={}
for _,id in ipairs(RUSH_CORALS) do
	local t=game.ReplicatedStorage:WaitForChild("CoralTemplates"):FindFirstChild(id)
	if t then
		local m=t:Clone() local s=m:GetExtentsSize() m:ScaleTo(m:GetScale()*2.9/math.max(s.X,s.Y,s.Z))
		for _,d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false
			elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("LuaSourceContainer") then d:Destroy() end
		end
		table.insert(rushKit,m)
	end
end
local function spawnOrb()
	local c=pad.Position local a=rng:NextNumber(0,math.pi*2) local r=rng:NextNumber(8,48)
	local x,z=c.X+math.cos(a)*r,c.Z+math.sin(a)*r
	local o=Instance.new("Part") o.Name="RushCoral" o.Shape=Enum.PartType.Ball o.Size=Vector3.new(3.6,3.6,3.6) o.Anchored=true o.CanCollide=false o.CanQuery=false o.CastShadow=false
	o.Transparency=1 o.Color=Color3.fromRGB(255,150,110) o.Position=Vector3.new(x,groundY(x,z)+1.7,z)
	local m=rushKit[rng:NextInteger(1,#rushKit)]:Clone() m.Parent=o
	local cf,s=m:GetBoundingBox() m:PivotTo(CFrame.new(x,o.Position.Y-1.7+s.Y/2,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),0)*cf:ToObjectSpace(m:GetPivot()))
	local glint=Instance.new("ParticleEmitter",o) glint.Texture="rbxassetid://109857987178165" glint.Rate=9 glint.Lifetime=NumberRange.new(0.7,1.3) glint.Speed=NumberRange.new(0.6,1.6) glint.SpreadAngle=Vector2.new(180,180) glint.LightEmission=1 glint.Color=ColorSequence.new(Color3.fromRGB(255,232,170)) glint.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.3,0.42),NumberSequenceKeypoint.new(1,0)})
	local l=Instance.new("PointLight",o) l.Color=o.Color l.Range=10 l.Brightness=1.2 l.Shadows=false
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
	rush.state="live" rushLabel() rush.score={} for p in pairs(rush.queue) do rush.score[p]=0 end
	for i=1,24 do spawnOrb() end
	for p in pairs(rush.queue) do Ev:FireClient(p,"rush_start",RUSH_LEN) end
	Notify:FireAllClients("Coral Rush!","A Coral Rush started at Shipwreck Cove.")
	task.wait(RUSH_LEN)
	rush.state="ending" orbFolder:ClearAllChildren()
	local list={} for p,s in pairs(rush.score) do if p.Parent then table.insert(list,{p=p,s=s}) end end
	table.sort(list,function(a,b) return a.s>b.s end)
	local results={}
	for i,e in ipairs(list) do
		local prize=e.s==0 and 0 or Eco.pearls(e.p,i==1 and MIN.RushWin or math.min(MIN.RushPlay+e.s*MIN.RushEach,MIN.RushWin*0.8)) -- standing on the pad without playing pays nothing
		pearls(e.p).Value+=prize if e.s>0 then Progression.Award(e.p,40+e.s*6) end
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
task.spawn(function() while true do task.wait(1) if rush.state=="idle" and not rush.force then local left=false -- walked off the pad: leave the queue
	for p in pairs(rush.queue) do if not near(p,pad.Position,math.max(pad.Size.X,pad.Size.Z)/2+8) then rush.queue[p]=nil left=true end end if left then rushBroadcast() end end end end)
do -- pad label
	local bb=pad:FindFirstChild("RushTag") or Instance.new("BillboardGui") bb.Name="RushTag" bb.Size=UDim2.fromOffset(240,60) bb.StudsOffset=Vector3.new(0,6,0) bb.MaxDistance=90 bb.Parent=pad
	local t=bb:FindFirstChild("T") or Instance.new("TextLabel",bb) t.Name="T" t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
	t.FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy) t.TextColor3=Color3.new(1,1,1)
	rushTag=t rushLabel() local s=t:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",t) s.Thickness=2.5 s.Color=Color3.fromRGB(8,10,20)
end

-- ================= Remote handler =================
local calls={} Players.PlayerRemoving:Connect(function(p) calls[p]=nil end)
Fn.OnServerInvoke=function(plr,action,a,b)
	if not plr:GetAttribute("Loaded") then return false,"Still loading" end
	local c=calls[plr] local t=os.clock() if not c or t-c.t>1 then c={t=t,n=0} calls[plr]=c end c.n+=1 if c.n>20 then return false,"Slow down" end
	-- ---- breeding
	if action=="breed" then
		if not near(plr,breedSpot.Position,24) then return false,"Go to the Breed shop" end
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
			table.insert(out,{id=r.id,name=r.name,desc=r.desc,pearls=priceOf(plr,r),cost=c,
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
		wheel:SetAttribute("SpinAt",workspace:GetServerTimeNow()) -- the big wheel on the beach whirls for everyone
		local won=PRIZES[i].give(plr) won.index=i
		return true,won
	elseif action=="spin_info" then
		local list={} for _,p in ipairs(PRIZES) do table.insert(list,{label=p.label,kind=p.kind,w=p.w,show=p.show and p.show(plr) or nil}) end
		return true,{prizes=list,wait=math.max(0,(plr:GetAttribute("S_SpinAt") or 0)-now())}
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
		local out={} for _,p in ipairs(Players:GetPlayers()) do if p~=plr and near(p,TRADE_POS,TRADE_R) then table.insert(out,{uid=p.UserId,name=p.DisplayName,busy=sessions[p]~=nil}) end end
		return true,out
	elseif action=="trade_req" then
		local t=Players:GetPlayerByUserId(num(a))
		if not t or t==plr or not t:GetAttribute("Loaded") then return false,"Player not found" end
		if not near(plr,TRADE_POS,TRADE_R) or not near(t,TRADE_POS,TRADE_R) then return false,"Both players must be at the Trade shop" end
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
		local o={pearls=math.clamp(math.floor(num(a.pearls)),0,pearls(plr).Value),items={}}
		if type(a.items)=="table" then for id,n in pairs(a.items) do
			if type(id)=="string" and Cat.ById[id] then n=math.clamp(math.floor(num(n)),0,count(plr,id)) if n>0 then o.items[id]=n end end end end
		s.offer[plr]=o s.ready={} s.changed=os.clock() tradeState(s)
		return true
	elseif action=="trade_ready" then
		local s=sessions[plr] if not s then return false end
		if os.clock()-(s.changed or 0)<1.5 then return false,"The offer just changed. Check it first." end -- no last-second swaps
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
	["Arena Champions"]={sub="Battles won",stat=function(p) return (p:GetAttribute("S_RushWins") or 0)+(p:GetAttribute("S_ArenaWins") or 0) end},
	["Rarest Finds"]={sub="Rarity score of your Book",stat=function(p) local s=0 for _,b in ipairs(p.Book:GetChildren()) do local sp=Cat.ById[b.Name] if sp then s+=(Cat.Rarities[sp.rarity] and Cat.Rarities[sp.rarity].order or 0)^2 end end return s end},
}
local ods={} for name in pairs(BOARDS) do local ok,s=pcall(function() return DSS:GetOrderedDataStore("Board_"..name:gsub(" ","")) end) if ok then ods[name]=s end end
-- same look as the menus: near-black board, one colour per list, the leader in gold
local HEAVY=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy) local BOLD=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Bold)
local INK,ROW,SOFT,GOLD=Color3.fromRGB(8,10,20),Color3.fromRGB(28,33,56),Color3.fromRGB(168,178,204),Color3.fromRGB(255,200,72)
local HEAD={["Top Collectors"]=Color3.fromRGB(222,150,36),["Book Masters"]=Color3.fromRGB(222,84,92),["Deepest Divers"]=Color3.fromRGB(48,112,206),["Arena Champions"]=Color3.fromRGB(214,58,122),["Rarest Finds"]=Color3.fromRGB(112,78,228)}
local fmt=require(RS:WaitForChild("PearlIcon")).fmt local drawn={}
local function paintBoard(sg,title,sub,rows)
	sg:ClearAllChildren()
	local function make(class,parent,props) local o=Instance.new(class) if o:IsA("GuiObject") then o.BorderSizePixel=0 end for k,v in props do o[k]=v end o.Parent=parent return o end
	local function text(parent,s,font,color,x,y,w,h,align) return make("TextLabel",parent,{BackgroundTransparency=1,Text=s,FontFace=font,TextColor3=color,TextScaled=true,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),TextXAlignment=align or Enum.TextXAlignment.Left}) end
	local bg=make("Frame",sg,{Size=UDim2.fromScale(1,1),BackgroundColor3=INK})
	local top=make("Frame",bg,{Size=UDim2.fromScale(1,0.2),BackgroundColor3=HEAD[title] or ROW}) make("UIGradient",top,{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(150,150,170))})
	text(top,title,HEAVY,Color3.new(1,1,1),0.06,0.14,0.88,0.44) text(top,sub,BOLD,Color3.fromRGB(236,240,250),0.06,0.62,0.88,0.22)
	for i=1,8 do
		local r=rows[i] local first=i==1 and r~=nil
		local f=make("Frame",bg,{Position=UDim2.fromScale(0.04,0.222+(i-1)*0.0955),Size=UDim2.fromScale(0.92,0.0855),BackgroundColor3=ROW,BackgroundTransparency=first and 0 or i%2==0 and 0.55 or 0.25}) make("UICorner",f,{CornerRadius=UDim.new(0.18,0)})
		text(f,tostring(i),HEAVY,first and GOLD or SOFT,0.03,0.22,0.08,0.56,Enum.TextXAlignment.Center)
		if r then text(f,r.name,BOLD,first and GOLD or Color3.new(1,1,1),0.14,0.22,0.52,0.56).TextTruncate=Enum.TextTruncate.AtEnd text(f,fmt(r.value),HEAVY,first and GOLD or Color3.new(1,1,1),0.68,0.22,0.28,0.56,Enum.TextXAlignment.Right) else text(f,"Nobody yet",BOLD,Color3.fromRGB(92,102,136),0.14,0.26,0.52,0.48) end
	end
end
local function drawBoard(face,title,sub,rows) -- every side that has a screen
	local key=HttpService:JSONEncode(rows) if drawn[face]==key then return end drawn[face]=key -- nothing changed: leave the board alone
	for _,sg in ipairs(face:GetChildren()) do if sg:IsA("SurfaceGui") then paintBoard(sg,title,sub,rows) end end
end
local wall=D.TradingPlaza.LeaderboardWall
local BY_SPAWN={["Top Collectors"]=isl:FindFirstChild("Leaderboard_TOPCOLLECTORS"),["Deepest Divers"]=isl:FindFirstChild("Leaderboard_DEEPESTDIVES")} -- the two you see when you arrive
local sent,names={},{} -- what was last written for each player, and names already looked up
Players.PlayerRemoving:Connect(function(p) sent[p.UserId]=nil end)
local function push(st,name,p,v) local s=sent[p.UserId] or {} sent[p.UserId]=s if v<=0 or s[name]==v then return end if pcall(function() st:SetAsync(tostring(p.UserId),v) end) then s[name]=v end end
local function nameOf(id) if not names[id] then local ok,n=pcall(function() return Players:GetNameFromUserIdAsync(id) end) if ok then names[id]=n end end return names[id] or "Diver" end
local function refreshBoards()
	for _,board in ipairs(wall:GetChildren()) do
		local face=board:FindFirstChild("Face") local name=face and face:GetAttribute("Leaderboard") local cfg=name and BOARDS[name]
		if cfg then
			local rows={}
			-- push live players, then read the global top list; fall back to this server only
			local st=ods[name]
			if st then for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute("Loaded") and not p:GetAttribute("NoSave") then push(st,name,p,math.floor(cfg.stat(p))) end end end
			local ok=false
			if st then ok=pcall(function()
				local page=st:GetSortedAsync(false,8):GetCurrentPage()
				for _,e in ipairs(page) do table.insert(rows,{name=nameOf(tonumber(e.key)),value=e.value}) end
			end) end
			if not ok or #rows==0 then rows={}
				for _,p in ipairs(Players:GetPlayers()) do if p:GetAttribute("Loaded") then table.insert(rows,{name=p.DisplayName,value=math.floor(cfg.stat(p))}) end end
				table.sort(rows,function(x,y) return x.value>y.value end)
			end
			drawBoard(face,name,cfg.sub,rows)
			local near=BY_SPAWN[name] if near and near:FindFirstChild("Board") then drawBoard(near.Board,name,cfg.sub,rows) end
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
