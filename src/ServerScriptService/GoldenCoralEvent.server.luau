-- GOLDEN CORAL EVENT
-- Every 15 minutes a golden coral appears somewhere random on the reef floor.
-- A 15s countdown starts; everyone inside the ring when it hits 0 is pulled into the
-- Coral Arena for a harpoon battle. Last diver standing wins.
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local CS=game:GetService("CollectionService")
local RS=game.ReplicatedStorage
local R=RS:WaitForChild("Remotes")
local GE=R:WaitForChild("GoldenEvent")
local HF=R:WaitForChild("HarpoonFire")
local AS=R:WaitForChild("ArenaSwing")
local FX=R:WaitForChild("ArenaFX")
local Progression=require(script.Parent:WaitForChild("Progression"))
local K=require(game.ServerStorage:WaitForChild("CoralKit3"))
local GUN=RS:WaitForChild("ArenaAssets"):WaitForChild("HarpoonGun")
local trigger=game.ServerStorage:WaitForChild("GoldenTrigger")
local arena=workspace:WaitForChild("Arena")
local A=arena:GetAttribute("Center")

local CFG={
	Interval=900, Countdown=15, Radius=10,
	StartDelay=3.5, RoundTime=150, SoloRoundTime=60,
	HarpoonDamage=50, HarpoonCooldown=2.5, StartShots=2, MaxShots=5, HarpoonRange=220, HarpoonSpeed=210,
	PickDamage=25, PickCooldown=1.5, PickRange=8,
	WinPearls=500, WinXP=400, KillXP=80, PlayXP=60, SoloPearls=250, SoloXP=150,
	ReefMin=Vector3.new(-66,0,166), ReefMax=Vector3.new(60,0,302),
	KillY=A.Y-45,
}
local function now() return workspace:GetServerTimeNow() end

-- ===== rewards scale with the player's own income (Reef 1 Balance: "minutes of your income") =====
local Eco=require(RS:WaitForChild("Economy"))
local MINUTES={Golden=8,Win=6,Second=3.5,Third=2,Play=1,KO=1}
local function pay(plr,kind)
	local n=Eco.pearls(plr,MINUTES[kind])
	local ls=plr:FindFirstChild("leaderstats") if ls and ls:FindFirstChild("Pearls") then ls.Pearls.Value+=n end
	return n
end

local proj=Instance.new("Folder") proj.Name="ArenaProjectiles" proj.Parent=workspace
local busy=false
local round=nil
local pending=nil -- active countdown message (for players who join mid-countdown)

----------------------------------------------------------------- golden coral
local GOLD={a=Color3.fromRGB(170,112,20),b=Color3.fromRGB(255,198,60),tip=Color3.fromRGB(255,246,196),glow=true}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true

-- depth from, depth to, chance. Most rise in the Shallows, where every player can reach them.
local DEPTHS={{14,39,60},{44,98,25},{104,236,15}}
local function findSpot()
	local ex={proj} for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex,p.Character) end end
	local reef=workspace:FindFirstChild("Ocean") and workspace.Ocean:FindFirstChild("Reef") if reef then table.insert(ex,reef) end
	rp.FilterDescendantsInstances=ex
	local rng=Random.new()
	local found={{},{},{}}
	for try=1,1500 do
		if #found[1]>=3 and #found[2]>=1 and #found[3]>=1 then break end
		if try%250==0 then task.wait() end
		local x=rng:NextNumber(CFG.ReefMin.X,CFG.ReefMax.X) local z=rng:NextNumber(CFG.ReefMin.Z,CFG.ReefMax.Z)
		local r=workspace:Raycast(Vector3.new(x,-2,z),Vector3.new(0,-270,0),rp)
		local k if r and r.Normal.Y>0.55 then for i,d in DEPTHS do if -r.Position.Y>=d[1] and -r.Position.Y<=d[2] and #found[i]<3 then k=i end end end
		if k then
			local p=r.Position
			local c=p+Vector3.new(0,4,0)
			local reg=Region3.new(c-Vector3.new(2,2,2),c+Vector3.new(2,2,2)):ExpandToGrid(4)
			local ok,mats=pcall(function() return workspace.Terrain:ReadVoxels(reg,4) end)
			local water=ok and mats[1] and mats[1][1] and mats[1][1][1]==Enum.Material.Water
			if water and not workspace:Raycast(p+Vector3.new(0,1,0),Vector3.new(0,12,0),rp) then table.insert(found[k],p) end
		end
	end
	local roll=rng:NextNumber(0,100)
	for i,d in DEPTHS do roll-=d[3] if roll<=0 and #found[i]>0 then return found[i][rng:NextInteger(1,#found[i])] end end
	for i=1,3 do if #found[i]>0 then return found[i][1] end end
end

local function buildGolden(pos)
	local m=Instance.new("Model") m.Name="GoldenCoral"
	local ok,coral=pcall(K.staghorn,CFrame.new(pos)*CFrame.Angles(0,math.random()*6.28,0),Random.new(),GOLD,1.25)
	if ok and coral then
		coral.Parent=m
		for _,p in ipairs(coral:GetDescendants()) do
			if p:IsA("BasePart") then p.CanQuery=false p.CanTouch=false if p.Material~=Enum.Material.Neon then p.Reflectance=0.22 end end
			if p:IsA("PointLight") then p.Range=26 p.Brightness=2.5 p.Color=Color3.fromRGB(255,214,110) end
		end
	end
	local center=pos+Vector3.new(0,3,0)
	local function P(props) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.TopSurface=0 p.BottomSurface=0 for k,v in pairs(props) do p[k]=v end p.Parent=m return p end
	local sphere=P({Name="Zone",Shape=Enum.PartType.Ball,Size=Vector3.one*CFG.Radius*2,Position=center,Material=Enum.Material.ForceField,Color=Color3.fromRGB(255,196,60),Transparency=0})
	-- bright ring on the floor + at the equator so the edge reads from any angle
	for _,y in ipairs({pos.Y+0.25,center.Y}) do
		local rr=(y==center.Y) and CFG.Radius or math.sqrt(math.max(CFG.Radius^2-(center.Y-y)^2,1))
		for i=1,40 do local a=i/40*math.pi*2 local a2=(i+1)/40*math.pi*2
			local p1=center*Vector3.new(1,0,1)+Vector3.new(math.cos(a)*rr,y,math.sin(a)*rr)
			local p2=center*Vector3.new(1,0,1)+Vector3.new(math.cos(a2)*rr,y,math.sin(a2)*rr)
			P({Name="Ring",Size=Vector3.new(0.35,0.35,(p2-p1).Magnitude+0.05),CFrame=CFrame.lookAt((p1+p2)/2,p2),Material=Enum.Material.Neon,Color=Color3.fromRGB(255,214,90)})
		end
	end
	-- light shaft up to the surface so it can be spotted from the island
	local top=-1 local len=top-center.Y
	P({Name="Beacon",Shape=Enum.PartType.Cylinder,Size=Vector3.new(len,1.2,1.2),CFrame=CFrame.new(center.X,(top+center.Y)/2,center.Z)*CFrame.Angles(0,0,math.rad(90)),Material=Enum.Material.Neon,Color=Color3.fromRGB(255,214,110),Transparency=0.55})
	local buoy=P({Name="SurfaceMark",Shape=Enum.PartType.Cylinder,Size=Vector3.new(0.3,10,10),CFrame=CFrame.new(center.X,0.2,center.Z)*CFrame.Angles(0,0,math.rad(90)),Material=Enum.Material.Neon,Color=Color3.fromRGB(255,214,110),Transparency=0.35})
	local att=Instance.new("Attachment",sphere)
	local pe=Instance.new("ParticleEmitter") pe.Texture="rbxassetid://109857987178165" pe.Rate=18 pe.Lifetime=NumberRange.new(1.5,2.5)
	pe.Speed=NumberRange.new(1.5,3) pe.SpreadAngle=Vector2.new(180,180) pe.Color=ColorSequence.new(Color3.fromRGB(255,224,140)) pe.LightEmission=1
	pe.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(1,0)}) pe.Parent=att
	m.Parent=workspace
	-- slow breathing pulse on the zone
	TS:Create(sphere,TweenInfo.new(0.9,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.45}):Play()
	return m,center
end

local function fadeOut(m,fast)
	if not m then return end
	for _,p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then TS:Create(p,TweenInfo.new(fast and 0.4 or 1.6),{Transparency=1}):Play()
		elseif p:IsA("ParticleEmitter") then p.Enabled=false
		elseif p:IsA("PointLight") then TS:Create(p,TweenInfo.new(1),{Brightness=0}):Play() end
	end
	Debris:AddItem(m,2)
end

----------------------------------------------------------------- arena helpers
local function parts(plr)
	local ch=plr.Character
	return ch,ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid")
end
local function aliveList()
	local t={} if not round then return t end
	for plr,st in pairs(round.players) do if st.alive then table.insert(t,plr) end end
	return t
end
local function tell(msg) if not round then return end for plr in pairs(round.players) do if plr.Parent then GE:FireClient(plr,msg) end end end
local function setSpear(plr,visible)
	local ch=plr.Character local g=(ch and ch:FindFirstChild("HarpoonGun")) or (plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("HarpoonGun"))
	local sp=g and g:FindFirstChild("Spear") if not sp then return end
	for _,p in ipairs(sp:GetChildren()) do if p:IsA("BasePart") then p.Transparency=visible and 0 or 1 end end
end
local function setAmmo(plr,st)
	plr:SetAttribute("Harpoons",st.ammo)
	if st.ammo>0 and now()>=st.lastFire+CFG.HarpoonCooldown-0.05 then setSpear(plr,true) end
end

local function damage(attacker,hum,amount,weapon,at)
	if not round or round.over or not hum or hum.Health<=0 then return end
	local vm=hum.Parent local vp=Players:GetPlayerFromCharacter(vm)
	local vst
	if vp then vst=round.players[vp] if not vst or not vst.alive then return end
	elseif not CS:HasTag(vm,"ArenaDummy") then return end
	if vm:FindFirstChildOfClass("ForceField") then return end
	if vst then vst.lastHit={by=attacker,weapon=weapon,t=now()} end
	hum:TakeDamage(amount)
	local killed=hum.Health<=0
	if attacker.Parent then GE:FireClient(attacker,{t="hit",dmg=amount,kill=killed}) end
	if vp then GE:FireClient(vp,{t="hurt",by=attacker.DisplayName,weapon=weapon}) end
	local vh=vm:FindFirstChild("HumanoidRootPart")
	FX:FireAllClients({t="impact",pos=at or (vh and vh.Position),weapon=weapon})
	-- dummies (admin test only) still pay out the pickaxe bonus so it can be tested solo
	if killed and not vp and weapon=="pick" then local ast=round.players[attacker] if ast and ast.alive then ast.ammo=math.min(CFG.MaxShots,ast.ammo+1) setAmmo(attacker,ast) GE:FireClient(attacker,{t="bonus",ammo=ast.ammo}) end end
end

local function onDeath(plr)
	local st=round and round.players[plr]
	if not st or not st.alive then return end
	st.alive=false
	plr:SetAttribute("InArena",false) plr:SetAttribute("Harpoons",nil)
	local by,weapon
	if st.lastHit and now()-st.lastHit.t<8 and st.lastHit.by~=plr then by,weapon=st.lastHit.by,st.lastHit.weapon end
	local ks=by and round.players[by]
	if ks then
		ks.kills+=1
		if weapon=="pick" and ks.alive then
			ks.ammo=math.min(CFG.MaxShots,ks.ammo+1) setAmmo(by,ks)
			GE:FireClient(by,{t="bonus",ammo=ks.ammo})
		end
		Progression.Award(by,CFG.KillXP)
		pay(by,"KO")
	end
	local fell=not by
	tell({t="feed",killer=ks and by.DisplayName or nil,victim=plr.DisplayName,weapon=fell and "fall" or weapon,alive=#aliveList()})
end

local function finish()
	if not round or round.over then return end
	round.over=true
	local alive={}
	for plr,st in pairs(round.players) do
		local _,_,hum=parts(plr)
		if st.alive and plr.Parent and hum and hum.Health>0 then table.insert(alive,plr) end
	end
	table.sort(alive,function(a,b)
		local ka,kb=round.players[a].kills,round.players[b].kills
		if ka~=kb then return ka>kb end
		local _,_,ha=parts(a) local _,_,hb=parts(b)
		return (ha and ha.Health or 0)>(hb and hb.Health or 0)
	end)
	local winner=alive[1]
	if winner and not round.solo then winner:SetAttribute("S_ArenaWins",(winner:GetAttribute("S_ArenaWins") or 0)+1) end
	-- full ranking: survivors first (as sorted above), then knocked-out players by KOs
	local ranked={} for _,p in ipairs(alive) do table.insert(ranked,p) end
	local out={} for plr,st in pairs(round.players) do if not table.find(alive,plr) and plr.Parent then table.insert(out,plr) end end
	table.sort(out,function(a,b) return round.players[a].kills>round.players[b].kills end)
	for _,p in ipairs(out) do table.insert(ranked,p) end
	local got={}
	for i,plr in ipairs(ranked) do
		if plr.Parent then
			got[plr]=pay(plr,(i==1 and winner==plr) and "Win" or (i<=2 and "Second") or (i==3 and "Third") or "Play") -- nobody left standing is a draw: two second prizes
			Progression.Award(plr,(i==1 and winner==plr) and CFG.WinXP or CFG.PlayXP)
		end
	end
	for _,p in ipairs(Players:GetPlayers()) do
		GE:FireClient(p,{t="result",winner=winner and winner.DisplayName or nil,winnerId=winner and winner.UserId or 0,pearls=winner and got[winner] or 0,xp=CFG.WinXP,kills=winner and round.players[winner].kills or 0,you=got[p]})
	end
	task.wait(4.5)
	for plr,st in pairs(round.players) do
		if st.conn then st.conn:Disconnect() end
		if plr.Parent then
			plr:SetAttribute("Harpoons",nil)
			if st.alive then st.alive=false GE:FireClient(plr,{t="home"}) task.delay(0.45,function() plr:SetAttribute("InArena",false) pcall(function() plr:LoadCharacter() end) end) end
		end
	end
	proj:ClearAllChildren()
	round=nil
end

local function startArena(list,solo)
	local spawns=arena.Spawns:GetChildren()
	for i=#spawns,2,-1 do local j=math.random(i) spawns[i],spawns[j]=spawns[j],spawns[i] end
	round={players={},over=false,solo=solo}
	round.startAt=now()+CFG.StartDelay+1
	round.endsAt=round.startAt+(solo and CFG.SoloRoundTime or CFG.RoundTime)
	local names={}
	for i,plr in ipairs(list) do
		local ch,hrp,hum=parts(plr)
		if ch and hrp and hum and hum.Health>0 then
			local st={alive=true,kills=0,ammo=CFG.StartShots,lastFire=-99,lastSwing=-99}
			round.players[plr]=st
			table.insert(names,plr.DisplayName)
			plr:SetAttribute("InArena",true)
			-- no regen in the arena: two harpoon hits must always kill
			local hs=ch:FindFirstChild("Health") if hs and hs:IsA("BaseScript") then hs:Destroy() end
			hum.MaxHealth=100 hum.Health=100
			hum:UnequipTools()
			local g=GUN:Clone() g.Parent=plr:FindFirstChild("Backpack") or ch
			setAmmo(plr,st)
			local ff=Instance.new("ForceField") ff.Visible=false ff.Parent=ch Debris:AddItem(ff,CFG.StartDelay+2.5)
			ch:PivotTo(spawns[(i-1)%#spawns+1].CFrame)
			hrp.AssemblyLinearVelocity=Vector3.zero
			st.conn=hum.Died:Connect(function() onDeath(plr) end)
		end
	end
	tell({t="arena",startAt=round.startAt,endsAt=round.endsAt,names=names,alive=#aliveList(),maxShots=CFG.MaxShots,hCd=CFG.HarpoonCooldown,pCd=CFG.PickCooldown})
	while round and not round.over do
		task.wait(0.2)
		for plr,st in pairs(round.players) do
			if st.alive then
				local ch,hrp,hum=parts(plr)
				if not plr.Parent or not ch then
					st.alive=false tell({t="feed",victim=plr.DisplayName,weapon="left",alive=#aliveList()})
				elseif hrp and hum and hum.Health>0 then
					local off=hrp.Position-A
					if hrp.Position.Y<CFG.KillY or math.abs(off.X)>220 or math.abs(off.Z)>220 then hum.Health=0 end
				end
			end
		end
		local n=#aliveList()
		if n==0 or (n<=1 and not round.solo) or now()>=round.endsAt then finish() end
	end
end

----------------------------------------------------------------- weapons
HF.OnServerEvent:Connect(function(plr,aim)
	if typeof(aim)~="Vector3" or aim~=aim then return end
	local st=round and not round.over and round.players[plr]
	if not st or not st.alive then return end
	local t=now()
	if t<round.startAt or t-st.lastFire<CFG.HarpoonCooldown-0.2 or st.ammo<=0 then return end
	local ch,hrp,hum=parts(plr)
	local tool=ch and ch:FindFirstChild("HarpoonGun")
	if not tool or not hrp or not hum or hum.Health<=0 then return end
	st.lastFire=t st.ammo-=1
	plr:SetAttribute("Harpoons",st.ammo) plr:SetAttribute("HarpoonReadyAt",t+CFG.HarpoonCooldown)
	setSpear(plr,false)
	task.delay(CFG.HarpoonCooldown,function() if round and round.players[plr]==st and st.alive and st.ammo>0 then setSpear(plr,true) end end)
	local origin=hrp.Position+Vector3.new(0,1.3,0)
	local dir=aim-origin
	if dir.Magnitude<1 then dir=hrp.CFrame.LookVector end
	dir=dir.Unit
	local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances={ch,proj,arena:FindFirstChild("Decor"),arena:FindFirstChild("Ambience")}
	local r=workspace:Spherecast(origin,0.75,dir*CFG.HarpoonRange,params)
	local hitPos=r and r.Position or origin+dir*CFG.HarpoonRange
	local vh=r and r.Instance -- climb to the diver: goggles, tanks and held tools are models of their own inside the character
	local vhum repeat vh=vh and vh.Parent vhum=vh and vh:FindFirstChildOfClass("Humanoid") until vhum or not vh or vh==workspace
	local muzzle=tool:FindFirstChild("Handle") and tool.Handle:FindFirstChild("MuzzleAtt")
	local from=muzzle and muzzle.WorldPosition or origin
	local travel=(hitPos-from).Magnitude/CFG.HarpoonSpeed
	FX:FireAllClients({t="harpoon",from=from,to=hitPos,travel=travel,stick=vhum==nil and r~=nil,shooter=plr})
	if vhum then task.delay(travel,function() damage(plr,vhum,CFG.HarpoonDamage,"harpoon",hitPos) end) end
end)

AS.OnServerEvent:Connect(function(plr)
	local st=round and not round.over and round.players[plr]
	if not st or not st.alive then return end
	local t=now()
	if t<round.startAt or t-st.lastSwing<CFG.PickCooldown-0.2 then return end
	local ch,hrp,hum=parts(plr)
	local tool=ch and ch:FindFirstChildOfClass("Tool")
	if not tool or tool.Name=="HarpoonGun" or not hrp or not hum or hum.Health<=0 then return end
	st.lastSwing=t
	local best,bd=nil,CFG.PickRange
	local function consider(model)
		local h2=model:FindFirstChild("HumanoidRootPart") local hu=model:FindFirstChildOfClass("Humanoid")
		if not h2 or not hu or hu.Health<=0 then return end
		local d=h2.Position-hrp.Position local flat=d*Vector3.new(1,0,1)
		local facing=flat.Magnitude<1 or flat.Unit:Dot(hrp.CFrame.LookVector)>0.1
		if d.Magnitude<=bd and facing then best,bd=hu,d.Magnitude end
	end
	for p2,s2 in pairs(round.players) do if p2~=plr and s2.alive and p2.Character then consider(p2.Character) end end
	for _,d in ipairs(CS:GetTagged("ArenaDummy")) do consider(d) end
	if best then task.delay(0.15,function() damage(plr,best,CFG.PickDamage,"pick") end) end
end)

----------------------------------------------------------------- event loop
local function runEvent(mode)
	if busy then return false,"An event is already running" end
	busy=true
	local model
	local ok,err=pcall(function()
		local pos=findSpot()
		if not pos then error("no spot found") end
		local center
		model,center=buildGolden(pos)
		local endsAt=now()+CFG.Countdown
		pending={t="spawn",pos=center,radius=CFG.Radius,endsAt=endsAt,depth=math.floor(-pos.Y+0.5)}
		GE:FireAllClients(pending)
		while now()<endsAt do task.wait(0.05) end
		pending=nil
		local inside={}
		for _,plr in ipairs(Players:GetPlayers()) do
			local _,hrp,hum=parts(plr)
			local ts=plr:GetAttribute("TutorialStep")
			local learning=ts~=nil and ts~="done" -- never pull somebody out of their tutorial into a battle
			if hrp and hum and hum.Health>0 and not learning and (hrp.Position-center).Magnitude<=CFG.Radius+1 then table.insert(inside,plr) end
		end
		if #inside>=2 or (mode=="solo" and #inside==1) then
			GE:FireAllClients({t="claimed",n=#inside})
			for _,plr in ipairs(inside) do GE:FireClient(plr,{t="pulled"}) end
			task.wait(0.6)
			fadeOut(model,true) model=nil
			startArena(inside,#inside==1)
		elseif #inside==1 then
			local plr=inside[1]
			local paid=pay(plr,"Golden")
			Progression.Award(plr,CFG.SoloXP)
			GE:FireAllClients({t="solo",name=plr.DisplayName,pearls=paid,xp=CFG.SoloXP,userId=plr.UserId})
		else
			GE:FireAllClients({t="fade"})
		end
	end)
	pending=nil
	if model then fadeOut(model) end
	if not ok then
		warn("[GoldenCoral] "..tostring(err))
		if round and not round.over then pcall(finish) end
		GE:FireAllClients({t="fade"})
	end
	busy=false
	return ok,err
end

Players.PlayerAdded:Connect(function(plr) if pending then task.delay(4,function() if pending and plr.Parent then GE:FireClient(plr,pending) end end) end end)
Players.PlayerRemoving:Connect(function(plr) if round and round.players[plr] then round.players[plr].alive=false end end)

trigger.Event:Connect(function(mode) if not busy then task.spawn(runEvent,mode) end end)
script:SetAttribute("Busy",false)

task.spawn(function()
	while true do
		local nextAt=now()+CFG.Interval
		workspace:SetAttribute("GoldenNextAt",nextAt)
		local told=false
		while now()<nextAt do task.wait(1) if not told and nextAt-now()<=45 and not workspace:GetAttribute("NightTide") then told=true RS.Notify:FireAllClients("Golden coral soon","One rises from the reef in 45 seconds. Get in the water!") end end
		if busy then repeat task.wait(1) until not busy end
		-- keep at least 5 min between this and Night Tide (event takes ~4 min)
		local function clash()
			local t=now()
			if workspace:GetAttribute("NightTide") then return true end
			local n=workspace:GetAttribute("NightNextAt") if n and n-t>0 and n-t<300+240 then return true end
			local e=workspace:GetAttribute("NightEndedAt") if e and t-e<300 then return true end
			return false
		end
		if clash() then workspace:SetAttribute("GoldenNextAt",nil) repeat task.wait(5) until not clash() end
		workspace:SetAttribute("GoldenActive",true)
		runEvent()
		workspace:SetAttribute("GoldenActive",false) workspace:SetAttribute("GoldenEndedAt",now())
	end
end)
