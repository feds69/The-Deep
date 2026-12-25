-- CoralSpawner: keeps every zone of Reef 1 stocked with coral at random spots.
-- (Dec 4) every coral is a Book species (no Plain coral). A mined coral grows back
-- later at a DIFFERENT random spot. Some species need a special spot or time:
--   cave  -> only on cave spots      shark -> only where the shark patrols
--   night -> only during the Night Tide (4 min every 15 min)
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local RS=game.ReplicatedStorage
local Cat=require(RS:WaitForChild("CoralCatalog"))
local Templates=RS:WaitForChild("CoralTemplates")
local R=RS:WaitForChild("Remotes")
local Notify=RS:WaitForChild("Notify")
local reef=workspace:WaitForChild("Ocean"):WaitForChild("Reef")

local S={}
S.Caps={Shallows=70,Twilight=50,Trench=40,GlowCaves=36,Bottom=12,Reef2=60,PitCaves=14} -- PitCaves: 1-2 corals in each of the new pit caves (always stocked)
local WEIGHT={Common=10,Uncommon=5,Rare=3,Epic=2,Legendary=1}
local NIGHT_EVERY,NIGHT_LENGTH=15*60,4*60
local rng=Random.new()

local spots={} -- zone -> list of {cf,cave,shark,used}
for _,v in ipairs(game.ServerStorage:WaitForChild("CoralSpots"):GetChildren()) do
	-- the first coral a new player sees must be the only one in view: no other coral grows near the tutorial ledge
	local TL=workspace.Ocean:FindFirstChild("TutorialLedge") if TL and (v.Value.Position-TL.Position).Magnitude<34 then continue end
	if v:GetAttribute("Blocked") then continue end -- a rock of the new reef stands in front of it
	local z=v:GetAttribute("Zone")
	spots[z]=spots[z] or {}
	table.insert(spots[z],{cf=v.Value,cave=v:GetAttribute("Cave")==true,shark=v:GetAttribute("Shark")==true,used=false})
end
local active={}
local variants={}
for _,t in ipairs(Templates:GetChildren()) do
	local id=t:GetAttribute("Species") variants[id]=variants[id] or {} table.insert(variants[id],t)
end

local function nightTide() return workspace:GetAttribute("NightTide")==true end

local function allowed(s,spot)
	if s.condition=="cave" then return spot.cave end
	if s.condition=="shark" then return spot.shark end
	if s.condition=="night" then return nightTide() end
	return true
end

-- Reef II (the Lagoon): Reef Coral of every colour, richer than Reef I. It is the prize for page 1 and level 25.
local LAGOON={{"reef_common",3},{"reef_uncommon",4},{"reef_rare",6},{"reef_epic",5},{"reef_legendary",2}}
local function pickSpecies(zid,spot,forceId)
	if forceId then return Cat.ById[forceId] end
	if zid=="Reef2" then local r=rng:NextNumber()*20 for _,e in LAGOON do r-=e[2] if r<=0 then return Cat.ById[e[1] ] end end return Cat.ById.reef_rare end
	local czid=(zid=="PitCaves") and "GlowCaves" or zid -- pit caves use the Glow Caves species
	local plain,special=Cat.forZone(czid)
	local chance=1 -- (Dec 4) no Plain coral: every coral that spawns is a Book species
	if spot.cave then chance=math.max(chance,0.35) end -- caves are worth exploring
	if rng:NextNumber()<chance then
		local list,tot={},0
		for _,s in ipairs(special) do
			if allowed(s,spot) then
				local w=(WEIGHT[s.rarity] or 1)*(s.condition and 3 or 1)
				table.insert(list,{s,w}) tot+=w
			end
		end
		local r=rng:NextNumber()*tot
		for _,e in ipairs(list) do r-=e[2] if r<=0 then return e[1] end end
	end
	return plain[1]
end

local function freeSpot(zid,need)
	local list=spots[zid] if not list or #list==0 then return end
	for _=1,40 do
		local sp=list[rng:NextInteger(1,#list)]
		if not sp.used and (need==nil or need(sp)) then return sp end
	end
end

local function alertNearby(m,sp)
	local pos=m:GetPivot().Position
	for _,p in ipairs(Players:GetPlayers()) do
		local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if h and (h.Position-pos).Magnitude<140 then R.MineFX:FireClient(p,m,"rare") end
	end
end

function S.Spawn(zid,forceId,need)
	local spot=freeSpot(zid,need) if not spot then return end
	local sp=pickSpecies(zid,spot,forceId) if not sp then return end
	local vs=variants[sp.id] if not vs then return end
	local m=vs[rng:NextInteger(1,#vs)]:Clone()
	m.Name=sp.name
	m:PivotTo(spot.cf*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0))
	m:SetAttribute("Species",sp.id) m:SetAttribute("Rarity",sp.rarity)
	m:SetAttribute("Mineable",true) m:SetAttribute("MinPower",sp.minPower)
	m:SetAttribute("HP",sp.hp) m:SetAttribute("MaxHP",sp.hp)
	m:SetAttribute("Zone",zid) m:SetAttribute("Tier",math.min(Cat.zoneIndex(sp.zone),4))
	local dim=spot.cf.Position.Y<-236 and 0.3 or zid=="Reef2" and 0.22 -- they stand close together at the Bottom, and the lagoon has pale sand in full sun: at full strength they wash everything out
	if dim then for _,l in ipairs(m:GetDescendants()) do if l:IsA("Light") then l.Brightness*=dim end end end
	spot.used=true
	active[m]={zone=zid,spot=spot}
	m.Parent=reef
	m.AncestryChanged:Connect(function(_,parent) if not parent and active[m] then active[m].spot.used=false active[m]=nil end end)
	if Cat.Rarities[sp.rarity].order>=4 and zid~="Reef2" then alertNearby(m,sp) end
	return m
end

local function count(zid) local n=0 for _,a in pairs(active) do if a.zone==zid then n+=1 end end return n end

local function grew(m) -- the little growth burst, only for players close enough to see it
	local pos=m:GetPivot().Position
	for _,p in ipairs(Players:GetPlayers()) do local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if h and (h.Position-pos).Magnitude<150 then R.MineFX:FireClient(p,m,"regrow") end end
end
-- called by CoralMining when a coral breaks
function S.Broken(m)
	local a=active[m] if not a then return end
	local sp=Cat.ById[m:GetAttribute("Species") or ""]
	local wait=(sp and Cat.Rarities[sp.rarity].respawn or 45)*rng:NextNumber(0.7,1.3)
	task.delay(1.5,function() if m.Parent then m:Destroy() end end)
	task.delay(S.FastRespawn and 3 or wait,function()
		-- one in, one out (the start-up guarantee can leave a zone a few over its cap)
		if count(a.zone)<(S.Caps[a.zone] or 30)+4 then
			local nm=S.Spawn(a.zone)
			if nm then grew(nm) end
		end
	end)
end

-- Night Tide: Ember Fans bloom in the Trench for a few minutes
local function fadeAway(m)
	for _,p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then TS:Create(p,TweenInfo.new(1.5),{Transparency=1}):Play()
		elseif p:IsA("Light") or p:IsA("ParticleEmitter") then p.Enabled=false end
	end
	m:SetAttribute("Mineable",false)
	task.delay(1.6,function() if m.Parent then m:Destroy() end end)
end
local function doTide()
		if workspace:GetAttribute("NightTide") then return end
		workspace:SetAttribute("NightTide",true)
		Notify:FireAllClients("Night Tide","Blue Sand Bubbles are glowing in the Deep Trench.")
		-- swap a few Trench Tidepipe Organs for Ember Fans
		local swapped=0
		for m,a in pairs(active) do
			if swapped>=3 then break end
			if a.zone=="Trench" and m:GetAttribute("Species")=="tidepipe_organ" and not m:GetAttribute("Broken") then
				local spot=a.spot
				active[m]=nil spot.used=false fadeAway(m)
				local nm=S.Spawn("Trench","ember_fan",function(s) return s==spot end) or S.Spawn("Trench","ember_fan")
				if nm then grew(nm) swapped+=1 end
			end
		end
		task.wait(NIGHT_LENGTH)
		workspace:SetAttribute("NightTide",false) workspace:SetAttribute("NightEndedAt",workspace:GetServerTimeNow())
		Notify:FireAllClients("Night Tide over","The blue Sand Bubbles have gone dark.")
		for m in pairs(active) do
			if m:GetAttribute("Species")=="ember_fan" and not m:GetAttribute("Broken") then
				active[m]=nil fadeAway(m)
				task.delay(2,function() S.Spawn("Trench") end)
			end
		end
end
local function runNightTides()
	while true do
		workspace:SetAttribute("NightNextAt",workspace:GetServerTimeNow()+NIGHT_EVERY-NIGHT_LENGTH)
		task.wait(NIGHT_EVERY-NIGHT_LENGTH)
		-- keep 5 min clear of the Golden Coral event (it moves itself out of our way too)
		local function clash()
			local t=workspace:GetServerTimeNow()
			if workspace:GetAttribute("GoldenActive") then return true end
			local g=workspace:GetAttribute("GoldenNextAt") if g and g-t>0 and g-t<300 then return true end
			local e=workspace:GetAttribute("GoldenEndedAt") if e and t-e<300 then return true end
			return false
		end
		if clash() then workspace:SetAttribute("NightNextAt",nil) repeat task.wait(5) until not clash() end
		doTide()
	end
end
-- admin/testing: start a Night Tide right now
workspace:GetAttributeChangedSignal("ForceNightTide"):Connect(function()
	if workspace:GetAttribute("ForceNightTide") then workspace:SetAttribute("ForceNightTide",nil) task.spawn(doTide) end
end)

function S.Start()
	workspace:SetAttribute("NightTide",false)
	for zid,cap in pairs(S.Caps) do
		for i=1,cap do S.Spawn(zid) if i%10==0 then task.wait() end end
	end
	-- make sure every Book species of a zone can be found from the start (not night-only)
	local present={}
	for m in pairs(active) do present[m:GetAttribute("Species")]=true end
	for _,s in ipairs(Cat.Book) do
		if not present[s.id] and s.condition~="night" then
			S.Spawn(s.zone=="Any" and Cat.SpawnZones[math.random(1,4)] or s.zone,s.id,function(sp) return allowed(s,sp) end)
		end
	end
	task.spawn(runNightTides)
end

-- testing: workspace:SetAttribute("CoralFastRespawn",true) makes mined coral regrow after 3 s
workspace:GetAttributeChangedSignal("CoralFastRespawn"):Connect(function() S.FastRespawn=workspace:GetAttribute("CoralFastRespawn")==true end)

return S
