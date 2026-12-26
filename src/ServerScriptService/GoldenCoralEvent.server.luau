-- GOLDEN CORAL EVENT
-- A golden coral rises somewhere random on the reef floor (EventCalendar decides when).
-- A 15s countdown starts; everyone inside the ring when it hits 0 is pulled into the
-- Coral Arena for a harpoon battle. Last diver standing wins. The rules of the arena are in ArenaKit.
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local RS=game.ReplicatedStorage
local R=RS:WaitForChild("Remotes")
local GE=R:WaitForChild("GoldenEvent")
local Progression=require(script.Parent:WaitForChild("Progression"))
local Arena=require(script.Parent:WaitForChild("ArenaKit"))
local K=require(game.ServerStorage:WaitForChild("CoralKit3"))
local trigger=game.ServerStorage:WaitForChild("GoldenTrigger")
local parts,now=Arena.parts,Arena.now

local CFG={
	Countdown=15, Radius=10, RoundTime=150, SoloRoundTime=60,
	WinXP=400, KillXP=80, PlayXP=60, SoloXP=150,
	ReefMin=Vector3.new(-66,0,166), ReefMax=Vector3.new(60,0,302),
}

-- ===== rewards scale with the player's own income (Reef 1 Balance: "minutes of your income") =====
local Eco=require(RS:WaitForChild("Economy"))
local MINUTES={Golden=8,Win=6,Second=3.5,Third=2,Play=1,KO=1}
local function pay(plr,kind)
	local n=Eco.pearls(plr,MINUTES[kind])
	local ls=plr:FindFirstChild("leaderstats") if ls and ls:FindFirstChild("Pearls") then ls.Pearls.Value+=n end
	return n
end

local busy=false
local pending=nil -- active countdown message (for players who join mid-countdown)

----------------------------------------------------------------- golden coral
local GOLD={a=Color3.fromRGB(170,112,20),b=Color3.fromRGB(255,198,60),tip=Color3.fromRGB(255,246,196),glow=true}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true

-- depth from, depth to, chance. Most rise in the Shallows, where every player can reach them.
local DEPTHS={{14,39,60},{44,98,25},{104,236,15}}
local function findSpot()
	local ex={} for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ex,p.Character) end end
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

----------------------------------------------------------------- the battle for it
local function battle(list,solo)
	local r=Arena.play(list,{mode="last",time=solo and CFG.SoloRoundTime or CFG.RoundTime,solo=solo,onKO=function(by) Progression.Award(by,CFG.KillXP) pay(by,"KO") end})
	local order=Arena.order(r)
	local winner=order[1] and order[1].up and order[1].plr or nil
	local got,kills={},0
	for i,e in order do
		local first=i==1 and winner~=nil
		if first then kills=e.st.kills end
		got[e.plr]=pay(e.plr,first and "Win" or i<=2 and "Second" or i==3 and "Third" or "Play") -- nobody left standing is a draw: two second prizes
		Progression.Award(e.plr,first and CFG.WinXP or CFG.PlayXP)
	end
	if winner and not solo then winner:SetAttribute("S_ArenaWins",(winner:GetAttribute("S_ArenaWins") or 0)+1) end
	for _,p in ipairs(Players:GetPlayers()) do
		if p:GetAttribute("InArena")~=true or r.players[p] then GE:FireClient(p,{t="result",winner=winner and winner.DisplayName or nil,winnerId=winner and winner.UserId or 0,pearls=winner and got[winner] or 0,xp=CFG.WinXP,kills=kills,you=got[p]}) end
	end
	task.wait(4.5)
	Arena.clear(r)
	for plr,st in r.players do if st.alive then st.alive=false Arena.home(plr) end end
end

----------------------------------------------------------------- the event
local function runEvent(mode)
	if busy or not Arena.take("golden",mode and 0 or 200) then return end
	busy=true
	workspace:SetAttribute("GoldenActive",true)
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
			battle(inside,#inside==1)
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
		for _,p in Players:GetPlayers() do if p:GetAttribute("InArena") then Arena.home(p) end end
		GE:FireAllClients({t="fade"})
	end
	busy=false
	Arena.free("golden")
	workspace:SetAttribute("GoldenActive",false)
end

Players.PlayerAdded:Connect(function(plr) if pending then task.delay(4,function() if pending and plr.Parent then GE:FireClient(plr,pending) end end) end end)
trigger.Event:Connect(function(mode) task.spawn(runEvent,mode) end)
workspace:SetAttribute("GoldenActive",false)
