-- ArenaKit: the rules of the Coral Arena, shared by the Golden Coral, the Battle and Ranked. One round at a time.
-- opt.mode: "last"  last diver standing, no second chances (Golden Coral)
--           "kos"   knocked-out divers come back after 3 seconds, the most knock-outs win (Battle, Ranked)
--           "rush"  no weapons: grab the glowing corals (Battle)
--           "teams" two teams, each smashes the other's coral (Battle)
-- The server decides every hit. EventUI shows the weapons, the timer and the knock-outs.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local CS = game:GetService("CollectionService")
local RS = game.ReplicatedStorage
local R = RS:WaitForChild("Remotes")
local GE, HF, AS, FX = R:WaitForChild("GoldenEvent"), R:WaitForChild("HarpoonFire"), R:WaitForChild("ArenaSwing"), R:WaitForChild("ArenaFX")
local GUN = RS:WaitForChild("ArenaAssets"):WaitForChild("HarpoonGun")
local Rush = require(script.Parent:WaitForChild("RushCorals"))
local arena = workspace:WaitForChild("Arena")
local A = arena:GetAttribute("Center")

local M = {}
local CFG = {
	StartDelay = 4.5, Back = 3, Shield = 2, Reload = 6, ReloadTo = 3, -- where divers come back, a harpoon grows back every 6 seconds, up to 3
	HarpoonDamage = 50, HarpoonCooldown = 2.5, StartShots = 2, MaxShots = 5, HarpoonRange = 220, HarpoonSpeed = 210,
	PickDamage = 25, PickCooldown = 1.5, PickRange = 8,
	CoralHP = 400, CoralPerDiver = 150, -- a team's coral: 400, and 150 more for every attacker after the first
	KillY = A.Y - 45,
}
M.CFG = CFG
M.TeamColor = {Color3.fromRGB(255, 104, 96), Color3.fromRGB(60, 200, 206)}
local rng = Random.new()
local round = nil

local function folder(name) local f = Instance.new("Folder") f.Name = name f.Parent = workspace return f end
local proj = folder("ArenaProjectiles")
local live = folder("ArenaLive") -- corals, team corals and fish of the round

local function now() return workspace:GetServerTimeNow() end
M.now = now
local function parts(plr)
	local ch = plr.Character
	return ch, ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
end
M.parts = parts

-- ================= who has the arena
M.Busy = nil
function M.take(who, patience)
	local t = os.clock()
	while M.Busy and os.clock() - t < (patience or 0) do task.wait(0.5) end
	if M.Busy then return false end
	M.Busy = who
	return true
end
function M.free(who) if M.Busy == who then M.Busy = nil end end

-- ================= messages
local function alive()
	local n = 0
	for _, st in round and round.players or {} do if st.alive then n += 1 end end
	return n
end
local function tell(msg) for plr in round and round.players or {} do if plr.Parent then GE:FireClient(plr, msg) end end end
local function tally()
	if not round then return end
	local n, hp = {}, nil
	for plr, st in round.players do n[tostring(plr.UserId)] = round.mode == "kos" and st.kills or st.score end
	for _, t in round.targets do if t.team then hp = hp or {} hp[t.team == 1 and "a" or "b"] = t.hp / t.max end end
	tell({t = "tally", n = n, hp = hp})
end

-- ================= getting divers ready
local function setSpear(plr, on)
	local ch, bp = plr.Character, plr:FindFirstChildOfClass("Backpack")
	local g = ch and ch:FindFirstChild("HarpoonGun") or bp and bp:FindFirstChild("HarpoonGun")
	for _, p in g and g:FindFirstChild("Spear") and g.Spear:GetChildren() or {} do if p:IsA("BasePart") then p.Transparency = on and 0 or 1 end end
end
local function setAmmo(plr, st)
	plr:SetAttribute("Harpoons", st.ammo)
	if st.ammo > 0 and now() >= st.lastFire + CFG.HarpoonCooldown - 0.05 then setSpear(plr, true) end
end
local function dropGun(plr)
	for _, c in {plr.Character, plr:FindFirstChildOfClass("Backpack")} do local g = c:FindFirstChild("HarpoonGun") if g then g:Destroy() end end
	plr:SetAttribute("Harpoons", nil)
end
local function prepare(plr, st)
	local ch, _, hum = parts(plr)
	local heal = ch:FindFirstChild("Health") -- no healing in the arena: two harpoons must always be enough
	if heal and heal:IsA("BaseScript") then heal:Destroy() end
	hum.MaxHealth = 100
	hum.Health = 100
	hum:UnequipTools()
	dropGun(plr)
	if round.mode ~= "rush" then
		GUN:Clone().Parent = plr:FindFirstChildOfClass("Backpack") or ch
		setAmmo(plr, st)
	end
	local old = ch:FindFirstChild("TeamGlow")
	if old then old:Destroy() end
	if st.team and not round.solo then
		local h = Instance.new("Highlight")
		h.Name = "TeamGlow" h.FillTransparency = 1 h.OutlineColor = M.TeamColor[st.team] h.DepthMode = Enum.HighlightDepthMode.Occluded h.Parent = ch
	end
end
local function shield(ch, t, shown) -- shown: a soft white glow, so the others see that you can't be hit yet
	local ff = Instance.new("ForceField")
	ff.Visible = false
	ff.Parent = ch
	Debris:AddItem(ff, t)
	if not shown then return end
	local h = Instance.new("Highlight")
	h.Name = "ShieldGlow" h.FillColor = Color3.new(1, 1, 1) h.FillTransparency = 0.55 h.OutlineColor = Color3.new(1, 1, 1) h.OutlineTransparency = 0.2 h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = ch
	Debris:AddItem(h, t)
end
local function put(plr, cf)
	local ch, hrp = parts(plr)
	ch:PivotTo(cf)
	hrp.AssemblyLinearVelocity = Vector3.zero
end
-- teams start on their own deck, everybody else as far from the others as possible
local SIDE = {{"Spawn3", "Spawn4"}, {"Spawn7", "Spawn8"}}
local function spotFor(plr, st)
	local list = {}
	for _, s in arena.Spawns:GetChildren() do if not st.team or table.find(SIDE[st.team], s.Name) then list[#list + 1] = s end end
	local best, far = list[1], -1
	for _, s in list do
		local d = 1e4 + rng:NextNumber(0, 8)
		for other, o in round.players do
			local _, h = parts(other)
			if other ~= plr and o.alive and h then d = math.min(d, (h.Position - s.Position).Magnitude + rng:NextNumber(0, 8)) end
		end
		if d > far then best, far = s, d end
	end
	return best.CFrame
end

-- ================= knock-outs
local function by(st) -- who gets the point: whoever hit them in the last 8 seconds
	local h = st.lastHit
	if h and now() - h.t < 8 then return h.by, h.weapon end
end
local function credit(plr, who, weapon)
	local ks = who and round.players[who]
	if ks then
		ks.kills += 1
		if weapon == "pick" and ks.alive then
			ks.ammo = math.min(CFG.MaxShots, ks.ammo + 1)
			setAmmo(who, ks)
			GE:FireClient(who, {t = "bonus", ammo = ks.ammo})
		end
		if round.onKO then round.onKO(who, plr, weapon) end
	end
	tell({t = "feed", killer = ks and who.DisplayName or nil, victim = plr.DisplayName, id = plr.UserId, weapon = who and weapon or "fall", alive = alive()})
	if round.mode ~= "last" then tally() end
end
-- down for three seconds, then back in with a short shield
local function knock(plr, weaponIfNobody)
	local r, st = round, round.players[plr]
	if st.down or r.over then return end
	st.down = true
	st.deaths += 1
	local who, weapon = by(st)
	st.lastHit = nil
	credit(plr, who, weapon or weaponIfNobody)
	GE:FireClient(plr, {t = "down", back = CFG.Back})
	local ch, hrp, hum = parts(plr)
	hum.Health = hum.MaxHealth
	shield(ch, CFG.Back + CFG.Shield, true)
	hrp.Anchored = true
	put(plr, spotFor(plr, st))
	task.delay(CFG.Back, function()
		if hrp.Parent then hrp.Anchored = false end
		st.down = false
		if round == r and not r.over and st.alive then
			st.ammo = math.max(st.ammo, CFG.StartShots)
			setAmmo(plr, st)
		end
	end)
end
local function damage(who, hum, amount, weapon, at)
	local r = round
	if not r or r.over or hum.Health <= 0 then return end
	local model = hum.Parent
	local vp = Players:GetPlayerFromCharacter(model)
	local vst, ast = vp and r.players[vp], r.players[who]
	if vp then
		if not vst or not vst.alive or vst.down or vst.team and ast and vst.team == ast.team then return end
	elseif not CS:HasTag(model, "ArenaDummy") then return end
	if model:FindFirstChildOfClass("ForceField") then return end
	if vst then vst.lastHit = {by = who, weapon = weapon, t = now()} end
	local kill = hum.Health - amount <= 0
	if kill and vp and r.mode ~= "last" then knock(vp) else hum:TakeDamage(amount) end
	if who.Parent then GE:FireClient(who, {t = "hit", dmg = amount, kill = kill}) end
	if vp then GE:FireClient(vp, {t = "hurt", by = who.DisplayName, weapon = weapon}) end
	local h = model:FindFirstChild("HumanoidRootPart")
	FX:FireAllClients({t = "impact", pos = at or h and h.Position, weapon = weapon})
	if kill and not vp and weapon == "pick" and ast and ast.alive then -- dummies (admin test) still give the pickaxe bonus
		ast.ammo = math.min(CFG.MaxShots, ast.ammo + 1)
		setAmmo(who, ast)
		GE:FireClient(who, {t = "bonus", ammo = ast.ammo})
	end
end

-- ================= weapons
HF.OnServerEvent:Connect(function(plr, aim)
	if typeof(aim) ~= "Vector3" or aim ~= aim then return end
	local r = round
	local st = r and not r.over and r.players[plr]
	if not st or not st.alive or st.down then return end
	local t = now()
	if t < r.startAt or t - st.lastFire < CFG.HarpoonCooldown - 0.2 or st.ammo <= 0 then return end
	local ch, hrp, hum = parts(plr)
	local tool = ch and ch:FindFirstChild("HarpoonGun")
	if not tool or not hrp or not hum or hum.Health <= 0 then return end
	st.lastFire = t
	st.ammo -= 1
	plr:SetAttribute("Harpoons", st.ammo)
	plr:SetAttribute("HarpoonReadyAt", t + CFG.HarpoonCooldown)
	setSpear(plr, false)
	task.delay(CFG.HarpoonCooldown, function() if round == r and st.alive and st.ammo > 0 then setSpear(plr, true) end end)
	local origin = hrp.Position + Vector3.new(0, 1.3, 0)
	local dir = aim - origin
	dir = dir.Magnitude < 1 and hrp.CFrame.LookVector or dir.Unit
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {ch, proj, arena:FindFirstChild("Decor"), arena:FindFirstChild("Ambience")}
	local hit = workspace:Spherecast(origin, 0.75, dir * CFG.HarpoonRange, params)
	local pos = hit and hit.Position or origin + dir * CFG.HarpoonRange
	local vhum, target
	if hit then
		for _, e in r.targets do if hit.Instance == e.model or hit.Instance:IsDescendantOf(e.model) then target = e end end
		local p = hit.Instance -- climb to the diver: goggles, tanks and held tools are models of their own inside the character
		while p and p ~= workspace and not vhum do p = p.Parent vhum = p and p:FindFirstChildOfClass("Humanoid") end
	end
	local muzzle = tool:FindFirstChild("Handle") and tool.Handle:FindFirstChild("MuzzleAtt")
	local from = muzzle and muzzle.WorldPosition or origin
	local travel = (pos - from).Magnitude / CFG.HarpoonSpeed
	FX:FireAllClients({t = "harpoon", from = from, to = pos, travel = travel, stick = hit ~= nil and not vhum and not target, shooter = plr})
	task.delay(travel, function()
		if round ~= r then return end
		if target then target.hit(plr, CFG.HarpoonDamage, "harpoon", pos) elseif vhum then damage(plr, vhum, CFG.HarpoonDamage, "harpoon", pos) end
	end)
end)
AS.OnServerEvent:Connect(function(plr)
	local r = round
	local st = r and not r.over and r.players[plr]
	if not st or not st.alive or st.down or r.mode == "rush" then return end
	local t = now()
	if t < r.startAt or t - st.lastSwing < CFG.PickCooldown - 0.2 then return end
	local ch, hrp, hum = parts(plr)
	local tool = ch and ch:FindFirstChildOfClass("Tool")
	if not tool or tool.Name == "HarpoonGun" or not hrp or not hum or hum.Health <= 0 then return end
	st.lastSwing = t
	local best, near = nil, CFG.PickRange
	local function reach(pos, radius, hit)
		local d = pos - hrp.Position
		local flat = d * Vector3.new(1, 0, 1)
		local far = d.Magnitude - radius
		if far <= near and (flat.Magnitude < 1 + radius or flat.Unit:Dot(hrp.CFrame.LookVector) > 0.1) then best, near = hit, far end
	end
	local function body(model)
		local h, hu = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
		if h and hu and hu.Health > 0 then reach(h.Position, 0, function() damage(plr, hu, CFG.PickDamage, "pick") end) end
	end
	for _, e in r.targets do if e.pick and e.team ~= st.team then reach(e.pos, e.radius, function() e.hit(plr, CFG.PickDamage, "pick", e.pos) end) end end
	for other, o in r.players do if other ~= plr and o.alive and not o.down and other.Character and not (st.team and o.team == st.team) then body(other.Character) end end
	for _, d in CS:GetTagged("ArenaDummy") do body(d) end
	if best then task.delay(0.15, best) end
end)

-- ================= what the games need
local function struck(plr, amount, kill, at, weapon)
	if plr.Parent then GE:FireClient(plr, {t = "hit", dmg = amount, kill = kill}) end
	FX:FireAllClients({t = "impact", pos = at, weapon = weapon})
end
-- corals to grab: on the plaza and the four islands
local floor = RaycastParams.new()
floor.FilterType = Enum.RaycastFilterType.Include
floor.FilterDescendantsInstances = {arena:WaitForChild("Geometry")}
local function rushSpot()
	for _ = 1, 20 do
		local plaza = rng:NextNumber() < 0.42
		local a, k = rng:NextNumber(0, math.pi * 2), rng:NextInteger(1, 4)
		local d = plaza and rng:NextNumber(7, 20) or rng:NextNumber(2, 11)
		local c = plaza and Vector3.zero or ({Vector3.new(58, 0, 0), Vector3.new(-58, 0, 0), Vector3.new(0, 0, 58), Vector3.new(0, 0, -58)})[k]
		local hit = workspace:Raycast(A + c + Vector3.new(math.cos(a) * d, 40, math.sin(a) * d), Vector3.new(0, -60, 0), floor)
		if hit then return hit.Position end
	end
	return A
end
local function rushCoral(r)
	Rush.new(live, rushSpot(), function(plr)
		local st = r.players[plr]
		if r.over or not st or st.down or now() < r.startAt then return false end
		st.score += 1
		tally()
		task.delay(1.2, function() if round == r and not r.over then rushCoral(r) end end)
		return true
	end)
end
-- a team's coral: a big Reef Coral in the team's colour
local function teamCoral(r, team, hp)
	local m = RS.CoralTemplates:FindFirstChild("reef_common"):Clone()
	m.Name = "TeamCoral" .. team
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local _, sa, va = d.Color:ToHSV()
			d.Color = va > 0.9 and sa < 0.25 and Color3.new(1, 1, 1) or M.TeamColor[team]
			d.Anchored = true d.CanCollide = true d.CanQuery = true d.CanTouch = false d.Transparency = d.Name == "Root" and 1 or d.Transparency
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("BillboardGui") then d:Destroy() end
	end
	m:ScaleTo(m:GetScale() * 9 / m:GetExtentsSize().Y)
	m.Parent = live
	local x = team == 1 and 64 or -64
	local hit = workspace:Raycast(A + Vector3.new(x, 40, 0), Vector3.new(0, -60, 0), floor)
	local base = hit and hit.Position or A + Vector3.new(x, 8, 0)
	local cf, size = m:GetBoundingBox()
	m:PivotTo(CFrame.new(base + Vector3.new(0, size.Y / 2 - 0.2, 0)) * cf:ToObjectSpace(m:GetPivot()))
	local l = Instance.new("PointLight", m:FindFirstChildWhichIsA("BasePart", true))
	l.Color = M.TeamColor[team] l.Range = 22 l.Brightness = 1.6 l.Shadows = false
	local e = {model = m, team = team, hp = hp, max = hp, pos = base + Vector3.new(0, 3, 0), radius = 3.5, pick = true}
	function e.hit(plr, amount, weapon, at)
		local st = r.players[plr]
		if r.over or not st or st.team == team or e.hp <= 0 then return end
		st.score += math.min(amount, e.hp)
		e.hp = math.max(0, e.hp - amount)
		struck(plr, amount, e.hp <= 0, at, weapon)
		tally()
		if e.hp <= 0 then r.lost = team end
	end
	table.insert(r.targets, e)
end
-- flying fish for a diver who plays alone
local function flyingFish(r)
	local kit = RS:WaitForChild("ReefFish"):GetChildren()
	for i = 1, 6 do
		local f = kit[(i - 1) % #kit + 1]:Clone()
		f.Name = "FlyingFish" f.Size *= 2.1
		f.Anchored = true f.CanCollide = false f.CanTouch = false f.CanQuery = true f.Parent = live
		local a, way, high, wide, away = i / 6 * math.pi * 2, i % 2 == 0 and 1 or -1, rng:NextNumber(9, 15), rng:NextNumber(26, 44), 0
		local e = {model = f, radius = 2}
		function e.hit(plr, amount, weapon, at)
			local st = r.players[plr]
			if r.over or not st or away > os.clock() then return end
			st.kills += 1
			away = os.clock() + 2.5
			f.CanQuery, f.Transparency = false, 1
			struck(plr, amount, true, at, weapon)
			tally()
		end
		table.insert(r.targets, e)
		task.spawn(function()
			local speed = rng:NextNumber(0.35, 0.5)
			while round == r and f.Parent do
				local dt = task.wait(1 / 20)
				a += dt * speed * way
				if f.Transparency == 1 and os.clock() > away then f.CanQuery, f.Transparency = true, 0 end
				local p = A + Vector3.new(math.cos(a) * wide, high + math.sin(a * 5 + i) * 3, math.sin(a) * wide)
				local q = A + Vector3.new(math.cos(a + 0.05 * way) * wide, high + math.sin((a + 0.05 * way) * 5 + i) * 3, math.sin(a + 0.05 * way) * wide)
				f.CFrame = CFrame.lookAt(p, q)
			end
		end)
	end
end

-- ================= one round
-- opt: mode, time, solo, target (knock-outs that end it early), teams = {[player] = 1 or 2}, onKO(by, victim, weapon). Returns the round when it is over; call clear() when you are done with it.
function M.play(list, opt)
	local r = {players = {}, targets = {}, mode = opt.mode, solo = opt.solo, onKO = opt.onKO, over = false}
	round = r
	r.startAt = now() + CFG.StartDelay
	r.endsAt = r.startAt + opt.time
	local names = {}
	for _, plr in list do
		local ch, hrp, hum = parts(plr)
		if ch and hrp and hum and hum.Health > 0 then
			local st = {alive = true, kills = 0, deaths = 0, score = 0, ammo = CFG.StartShots, lastFire = -99, lastSwing = -99, team = opt.teams and opt.teams[plr]}
			r.players[plr] = st
			names[#names + 1] = plr.DisplayName
		end
	end
	for plr, st in r.players do
		local ch, hrp, hum = parts(plr)
		plr:SetAttribute("ArenaTeam", st.team)
		plr:SetAttribute("InArena", true)
		hrp.Anchored = false
		prepare(plr, st)
		shield(ch, CFG.StartDelay + (r.mode == "last" and 1 or 0.5))
		put(plr, spotFor(plr, st))
		local function died()
			if r.over or not st.alive then return end
			if r.mode == "last" then
				st.alive = false
				plr:SetAttribute("InArena", false)
				plr:SetAttribute("Harpoons", nil)
				local who, weapon = by(st)
				credit(plr, who, weapon)
				return
			end
			-- pressed Reset: a new body, back into the round
			st.down = true
			st.deaths += 1
			credit(plr, by(st))
			task.wait(1.2)
			if not plr.Parent or round ~= r then return end
			pcall(function() plr:LoadCharacter() end)
			local c = plr.Character
			local h = c and c:WaitForChild("Humanoid", 5)
			task.wait(0.4)
			if not h or not c:FindFirstChild("HumanoidRootPart") or round ~= r then return end
			prepare(plr, st)
			put(plr, spotFor(plr, st))
			shield(c, CFG.Shield, true)
			st.down = false
			st.conn = h.Died:Connect(r.died[plr])
		end
		r.died = r.died or {}
		r.died[plr] = died
		st.conn = hum.Died:Connect(died)
	end
	if r.mode == "rush" then for i = 1, 14 + #names * 2 do rushCoral(r) if i % 4 == 0 then task.wait() end end
	elseif r.mode == "teams" then
		local n = {0, 0}
		for _, st in r.players do n[st.team] += 1 end
		for t = 1, 2 do if not (r.solo and t == 1) then teamCoral(r, t, CFG.CoralHP + CFG.CoralPerDiver * math.max(0, n[3 - t] - 1)) end end
	elseif r.mode == "kos" and r.solo then flyingFish(r) end
	tell({t = "arena", mode = r.mode, solo = r.solo, startAt = r.startAt, endsAt = r.endsAt, names = names, alive = alive(), maxShots = CFG.MaxShots, hCd = CFG.HarpoonCooldown, pCd = CFG.PickCooldown})
	tally()
	local reload = r.startAt
	while not r.over do
		task.wait(0.2)
		if now() >= reload and (r.mode == "kos" or r.mode == "teams") then
			reload = now() + (r.solo and CFG.HarpoonCooldown or CFG.Reload)
			for plr, st in r.players do if st.alive and not st.down and st.ammo < CFG.ReloadTo then st.ammo += 1 setAmmo(plr, st) end end
		end
		for plr, st in r.players do
			if st.alive then
				local ch, hrp, hum = parts(plr)
				if not plr.Parent or not ch and r.mode == "last" then
					st.alive = false
					tell({t = "feed", victim = plr.DisplayName, id = plr.UserId, weapon = "left", alive = alive()})
				elseif hrp and hum and hum.Health > 0 and not st.down then
					local o = hrp.Position - A
					if hrp.Position.Y < CFG.KillY or math.abs(o.X) > 220 or math.abs(o.Z) > 220 then
						if r.mode == "last" then hum.Health = 0 else knock(plr, "fall") end
					end
				end
			end
		end
		local n = alive()
		for _, st in r.players do if opt.target and st.kills >= opt.target then r.reached = true end end
		if n == 0 or n <= 1 and not r.solo or r.lost or r.reached or now() >= r.endsAt then r.over = true end
	end
	r.left = math.max(0, r.endsAt - now())
	if r.mode == "teams" then
		local hp = {1, 1}
		for _, e in r.targets do hp[e.team] = e.hp / e.max end
		r.win = r.solo and (r.lost and 1 or nil) or hp[1] > hp[2] and 1 or hp[2] > hp[1] and 2 or nil
	end
	if r.mode ~= "last" then tell({t = "over", lost = r.lost, reached = r.reached}) end
	return r
end
-- everybody who is still here, in the order they finished. up(plr) tells who is still standing ("last")
function M.order(r)
	local list = {}
	for plr, st in r.players do
		if plr.Parent then
			local _, _, hum = parts(plr)
			local up = r.mode == "last" and st.alive and hum and hum.Health > 0
			local k = r.mode == "last" and {up and 1 or 0, st.kills, up and hum.Health or 0} or r.mode == "kos" and {st.kills, -st.deaths, 0} or r.mode == "rush" and {st.score, 0, 0}
				or {st.team == r.win and 1 or 0, st.score, st.kills}
			list[#list + 1] = {plr = plr, st = st, up = up, k = k}
		end
	end
	table.sort(list, function(a, b) for i = 1, 3 do if a.k[i] ~= b.k[i] then return a.k[i] > b.k[i] end end return a.plr.UserId < b.plr.UserId end)
	return list
end
-- hold: they stay frozen where they are (between two games)
function M.clear(r, hold)
	for plr, st in r.players do
		if st.conn then st.conn:Disconnect() end
		if plr.Parent then
			dropGun(plr)
			local g = plr.Character and plr.Character:FindFirstChild("TeamGlow")
			if g then g:Destroy() end
			local _, hrp = parts(plr)
			if hrp and not hold then hrp.Anchored = false end
		end
	end
	proj:ClearAllChildren()
	live:ClearAllChildren()
	if round == r then round = nil end
end
-- back to the island, or to the place they came from
function M.home(plr, back)
	if not plr.Parent then return end
	GE:FireClient(plr, {t = "home"})
	task.delay(0.45, function()
		plr:SetAttribute("Harpoons", nil)
		plr:SetAttribute("ArenaTeam", nil)
		plr:SetAttribute("InArena", false)
		if not plr.Parent then return end
		pcall(function() plr:LoadCharacter() end)
		local ch = plr.Character
		local hrp = back and ch and ch:WaitForChild("HumanoidRootPart", 5)
		if hrp then
			task.wait(0.15) -- IntroSpawn has put the new body on the island by now
			if ch.Parent then ch:PivotTo(back) end
		end
	end)
end
Players.PlayerRemoving:Connect(function(plr) local st = round and round.players[plr] if st then st.alive = false end end)
return M
