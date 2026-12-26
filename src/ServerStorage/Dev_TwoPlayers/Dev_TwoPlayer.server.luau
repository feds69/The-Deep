-- Dev tool: a real test with two players (StudioTestService). Does nothing in any other run.
local S = game:GetService("StudioTestService")
local ok, args = pcall(function() return S:GetTestArgs() end)
if not (ok and type(args) == "table" and args.two) then return end
local Players, RS, SS = game:GetService("Players"), game.ReplicatedStorage, game.ServerStorage
local T0, log = os.clock(), {}
local function note(...) local t = {} for _, v in {...} do t[#t + 1] = tostring(v) end log[#log + 1] = string.format("%5.1f  ", os.clock() - T0) .. table.concat(t, " ") print("[two] " .. log[#log]) end
local cal = game.ServerScriptService:FindFirstChild("EventCalendar") if cal then cal.Enabled = false end -- the test starts the events itself
local over = false
local function stop(done) if over then return end over = true pcall(function() S:EndTest({done = done, log = log}) end) end
task.delay(1200, function() note("TIME IS UP") stop(false) end)
local errs = 0
game:GetService("LogService").MessageOut:Connect(function(m, k) if k == Enum.MessageType.MessageError and not m:find("StudioAccess") and errs < 12 then errs += 1 note("SERVER ERROR", m:sub(1, 260)) end end)
local ask = Instance.new("RemoteFunction") ask.Name = "TwoPlayer" ask.Parent = RS
local function call(p, ...) local r = table.pack(pcall(ask.InvokeClient, ask, p, ...)) if not r[1] then return "CALL FAILED " .. tostring(r[2]) end return table.unpack(r, 2, r.n) end
local function until_(what, limit, f) local t = os.clock() while os.clock() - t < limit do if f() then note(what, "after", string.format("%.1f s", os.clock() - t)) return true end task.wait(0.1) end note("NO:", what, "within", limit, "s") return false end
local function hrp(p) return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function count(p, id) local v = p.Inventory:FindFirstChild(id) return v and v.Value or 0 end
local function give(p, id, n) local v = p.Inventory:FindFirstChild(id) or Instance.new("IntValue") v.Name = id v.Value = n v.Parent = p.Inventory end

local function duel(A, B) -- A shoots B from a place with nothing between them
	local base = hrp(A).Position -- a place with nothing between the two
	local q = RaycastParams.new() q.FilterType = Enum.RaycastFilterType.Exclude q.FilterDescendantsInstances = {A.Character, B.Character, workspace.Arena:FindFirstChild("Decor"), workspace.Arena:FindFirstChild("Ambience")}
	local spot
	for r = 14, 6, -2 do for i = 0, 15 do
		if not spot then
			local down = workspace:Raycast(base + Vector3.new(math.cos(i * math.pi / 8) * r, 6, math.sin(i * math.pi / 8) * r), Vector3.new(0, -14, 0), q)
			local at = down and down.Position + Vector3.new(0, 3, 0)
			local o = base + Vector3.new(0, 1.3, 0)
			if at and not workspace:Spherecast(o, 0.9, at - o, q) then spot = at end
		end
	end end
	note("free spot", spot and string.format("%.0f studs away", (spot - base).Magnitude) or "none")
	B.Character:PivotTo(CFrame.new((spot or base + Vector3.new(0, 0, 8)) + Vector3.new(0, 0.3, 0))) task.wait(0.4)
	do local o = hrp(A).Position + Vector3.new(0, 1.3, 0) local q = RaycastParams.new() q.FilterType = Enum.RaycastFilterType.Exclude q.FilterDescendantsInstances = {A.Character, workspace.Arena:FindFirstChild("Decor"), workspace.Arena:FindFirstChild("Ambience")} local r = workspace:Spherecast(o, 0.75, (hrp(B).Position - o).Unit * 220, q) note("the line of fire meets", r and r.Instance:GetFullName(), r and string.format("%.1f", r.Distance)) end
	call(A, "shoot", hrp(B).Position) task.wait(0.8)
end

local function want(n) return not args.parts or table.find(args.parts, n) ~= nil end

local good, err = pcall(function()
	if not until_("two players", 260, function() return #Players:GetPlayers() >= 2 end) then return end
	local A, B = Players:GetPlayers()[1], Players:GetPlayers()[2]
	note("players", A.Name, A.UserId, B.Name, B.UserId)
	until_("both loaded", 120, function() return A:GetAttribute("Loaded") and B:GetAttribute("Loaded") end)
	for _, p in {A, B} do p:SetAttribute("TutorialDone", true) p:SetAttribute("TutorialStep", nil) end
	until_("both past the opening film", 240, function() return call(A, "ready") == true and call(B, "ready") == true end)
	for _, p in {A, B} do p:SetAttribute("TutorialDone", true) p:SetAttribute("TutorialStep", nil) end
	if want("trade") then
	-- ===== trading
	give(A, "reef_common", 10) A.leaderstats.Pearls.Value = 5000
	give(B, "tidepipe_organ", 4) B.leaderstats.Pearls.Value = 2000
	local pad = workspace.Island.Shops.Shop_Trade.GlowBox.Pad
	A.Character:PivotTo(CFrame.new(pad.Position + Vector3.new(-3, 4, 0))) B.Character:PivotTo(CFrame.new(pad.Position + Vector3.new(3, 4, 0)))
	task.wait(1.5)
	local o, list = call(A, "district", "trade_list") note("A sees at the Trade shop:", o, type(list) == "table" and #list or list, type(list) == "table" and list[1] and list[1].name or "")
	note("A asks B:", call(A, "district", "trade_req", B.UserId)) task.wait(0.6)
	note("B was invited:", call(B, "heard", "trade_invite")) note("B's screen shows the invite:", call(B, "seen", "wants to trade"))
	note("B accepts:", call(B, "district", "trade_accept", A.UserId)) task.wait(1)
	note("trade window open for A / B:", call(A, "window", "TradeUI"), call(B, "window", "TradeUI"), "| the invite is gone:", call(B, "seen", "wants to trade") == false)
	note("A offers 1200 pearls and 3 corals:", call(A, "district", "trade_set", {pearls = 1200, items = {reef_common = 3}}))
	note("B offers 2 Tidepipe:", call(B, "district", "trade_set", {pearls = 0, items = {tidepipe_organ = 2}}))
	note("A presses Ready at once (must be refused):", call(A, "district", "trade_ready")) task.wait(3)
	note("A's window (gives, gets, bag):", call(A, "strips")) note("B's window (gives, gets, bag):", call(B, "strips"))
	task.wait(0.4)
	note("A ready:", call(A, "district", "trade_ready"))
	note("B changes the offer to 1:", call(B, "district", "trade_set", {pearls = 0, items = {tidepipe_organ = 1}})) task.wait(1.8)
	note("A's window now:", call(A, "strips")) note("B's window now:", call(B, "strips"))
	note("B ready (A must press again):", call(B, "district", "trade_ready")) task.wait(0.5)
	note("nothing moved yet:", A.leaderstats.Pearls.Value, count(A, "reef_common"), count(B, "tidepipe_organ"))
	note("A ready:", call(A, "district", "trade_ready")) task.wait(1)
	note("AFTER: A pearls", A.leaderstats.Pearls.Value, "reef", count(A, "reef_common"), "tidepipe", count(A, "tidepipe_organ"), "| B pearls", B.leaderstats.Pearls.Value, "reef", count(B, "reef_common"), "tidepipe", count(B, "tidepipe_organ"))
	note("windows closed again:", not call(A, "window", "TradeUI"), not call(B, "window", "TradeUI"), "message:", call(A, "heard", "trade_end"))
	call(B, "district", "trade_req", A.UserId) task.wait(0.4) call(A, "district", "trade_accept", B.UserId) task.wait(0.8) call(A, "district", "trade_set", {pearls = 999999, items = {reef_common = 50}}) task.wait(0.4)
	note("A asks for more than A has, the offer becomes:", call(B, "them")) note("B cancels:", call(B, "district", "trade_cancel")) task.wait(0.6) note("both told:", call(A, "heard", "trade_end"), "/", call(B, "heard", "trade_end"))
	note("a message while the Gear window is open:", call(A, "toastcheck"))
	note("friend boost / team up:", tostring(A:GetAttribute("FriendBoost")), tostring(B:GetAttribute("FriendBoost")))
	end
	if want("golden") then
	-- ===== the Golden Coral battle
	local pa, pb = A.leaderstats.Pearls.Value, B.leaderstats.Pearls.Value
	for _, p in {A, B} do p:SetAttribute("BypassDepth", true) end
	SS.GoldenTrigger:Fire()
	local at
	if not until_("golden coral up, both clients told", 25, function() local x, y = call(A, "golden", "spawn"), call(B, "golden", "spawn") if type(x) == "table" and type(y) == "table" then at = x.pos return true end end) then return end
	note("coral at", at) 
	local t = os.clock()
	while os.clock() - t < 24 and not (A:GetAttribute("InArena") and B:GetAttribute("InArena")) do
		if not A:GetAttribute("InArena") then A.Character:PivotTo(CFrame.new(at + Vector3.new(-3, 4, 0))) end
		if not B:GetAttribute("InArena") then B.Character:PivotTo(CFrame.new(at + Vector3.new(3, 4, 0))) end
		task.wait(0.4)
	end
	note("in the arena:", A:GetAttribute("InArena"), B:GetAttribute("InArena"), "after", string.format("%.1f", os.clock() - t))
	if not (A:GetAttribute("InArena") and B:GetAttribute("InArena")) then return end
	local msg until_("arena message", 15, function() msg = call(A, "golden", "arena") return type(msg) == "table" end)
	note("arena message:", type(msg) == "table" and table.concat(msg.names, " + ") .. ", " .. msg.alive .. " alive, " .. math.floor(msg.endsAt - msg.startAt) .. " s" or tostring(msg))
	while type(msg) == "table" and workspace:GetServerTimeNow() < msg.startAt + 2 do task.wait(0.2) end
	note("harpoons A / B:", A:GetAttribute("Harpoons"), B:GetAttribute("Harpoons"), "health", A.Character.Humanoid.Health, B.Character.Humanoid.Health)
	A.Character.Humanoid:EquipTool(A.Backpack:FindFirstChild("HarpoonGun")) task.wait(0.4)
	duel(A, B) note("after shot 1: B health", B.Character and B.Character.Humanoid.Health, "A's harpoons", A:GetAttribute("Harpoons")) note("B was told:", call(B, "golden", "hurt") ~= nil, "A was told:", call(A, "golden", "hit") ~= nil)
	task.wait(2.6) duel(A, B) note("after shot 2: B in arena", B:GetAttribute("InArena"))
	until_("result shown", 12, function() local r = call(A, "golden", "result") if type(r) == "table" then note("winner", r.winner, "pearls", r.pearls, "kills", r.kills, "| A gets", r.you) local q = call(B, "golden", "result") note("B gets", type(q) == "table" and q.you) return true end end)
	note("pearls won: A", A.leaderstats.Pearls.Value - pa, "B", B.leaderstats.Pearls.Value - pb, "| wins", A:GetAttribute("S_ArenaWins"), B:GetAttribute("S_ArenaWins"))
	until_("both back from the arena", 14, function() return not A:GetAttribute("InArena") and not B:GetAttribute("InArena") and hrp(A) and hrp(B) and hrp(A).Position.Magnitude < 900 and hrp(B).Position.Magnitude < 900 end)
	note("A at", hrp(A) and hrp(A).Position, "B at", hrp(B) and hrp(B).Position)
	-- ===== a second battle that ends in a draw
	call(A, "forget") call(B, "forget") for _, p in {A, B} do p:SetAttribute("BypassDepth", true) end
	at = nil
	if until_("second golden coral", 60, function() SS.GoldenTrigger:Fire() local x, y = call(A, "golden", "spawn"), call(B, "golden", "spawn") if type(x) == "table" and type(y) == "table" then at = x.pos return true end end) then
		t = os.clock()
		while os.clock() - t < 26 and not (A:GetAttribute("InArena") and B:GetAttribute("InArena")) do
			if not A:GetAttribute("InArena") and A.Character then A.Character:PivotTo(CFrame.new(at + Vector3.new(-3, 4, 0))) end
			if not B:GetAttribute("InArena") and B.Character then B.Character:PivotTo(CFrame.new(at + Vector3.new(3, 4, 0))) end
			task.wait(0.4)
		end
		note("in the arena again:", tostring(A:GetAttribute("InArena")), tostring(B:GetAttribute("InArena"))) task.wait(6)
		local p1, p2 = A.leaderstats.Pearls.Value, B.leaderstats.Pearls.Value
		A.Character.Humanoid.Health = 0 B.Character.Humanoid.Health = 0
		until_("draw shown", 14, function() local r, s = call(A, "golden", "result"), call(B, "golden", "result") if type(r) == "table" and type(s) == "table" then note("winner", tostring(r.winner), "A is told", tostring(r.you), "B is told", tostring(s.you), "| on A's screen:", tostring(call(A, "seen", "draw"))) return true end end)
		task.wait(2.2) note("A reads:", tostring(call(A, "seen", "fell together")), "| still 'Knocked out' on top:", tostring(call(A, "shout")))
		note("pearls from the draw: A", A.leaderstats.Pearls.Value - p1, "B", B.leaderstats.Pearls.Value - p2)
		until_("both home after the draw", 25, function() return A.Character and B.Character and not A:GetAttribute("InArena") and not B:GetAttribute("InArena") and hrp(A) and hrp(B) and hrp(A).Position.Magnitude < 900 and hrp(B).Position.Magnitude < 900 and A.Character.Humanoid.Health > 0 and B.Character.Humanoid.Health > 0 end)
		task.wait(3)
	end
	end
	if want("rush") then
	-- ===== Coral Rush with two
	for _, p in {A, B} do p:SetAttribute("BypassDepth", nil) end
	local pad2 = workspace.Island.Districts.ShipwreckCove.BattlePad local a0, b0 = A.leaderstats.Pearls.Value, B.leaderstats.Pearls.Value
	A.Character:PivotTo(CFrame.new(pad2.Position + Vector3.new(-4, 5, 0))) task.wait(1) B.Character:PivotTo(CFrame.new(pad2.Position + Vector3.new(4, 5, 0)))
	note("words over the pad while it starts:", (pad2.RushTag.T.Text:gsub("\n", " / ")))
	if until_("Coral Rush running", 30, function() return #workspace.RushOrbs:GetChildren() > 0 end) then
		note("words over the pad while it runs:", (pad2.RushTag.T.Text:gsub("\n", " / ")))
		for i = 1, 7 do local who = (i == 2 or i == 5) and B or A local o = workspace.RushOrbs:GetChildren()[1] if o then who.Character:PivotTo(o.CFrame) task.wait(0.6) end end
		note("scores on screen A / B:", call(A, "heard", "rush_score"), call(B, "heard", "rush_score"))
		until_("Coral Rush over", 75, function() return #workspace.RushOrbs:GetChildren() == 0 end) task.wait(1.5)
		note("words over the pad afterwards:", (pad2.RushTag.T.Text:gsub("\n", " / "))) note("pearls from the Rush: A", A.leaderstats.Pearls.Value - a0, "B", B.leaderstats.Pearls.Value - b0, "| wins", A:GetAttribute("S_RushWins"), B:GetAttribute("S_RushWins"), "| result window", call(A, "window", "RushUI"), call(B, "window", "RushUI"))
	end
	end
	-- ===== the Battle: three games
	if want("battle") then
		for _, p in {A, B} do p:SetAttribute("BypassDepth", nil) if p.Character then p.Character.Humanoid.Health = 100 end end
		local own = A.Owned:FindFirstChild("shell") or Instance.new("BoolValue") own.Name = "shell" own.Value = true own.Parent = A.Owned
		A:SetAttribute("Pick", "shell") task.wait(0.5)
		A.Character:PivotTo(CFrame.new(20, 14, -60)) B.Character:PivotTo(CFrame.new(-20, 14, -60)) task.wait(1.5)
		local wasA, wasB = hrp(A).Position, hrp(B).Position
		local pa, pb = A.leaderstats.Pearls.Value, B.leaderstats.Pearls.Value
		local function bag(p) local n = 0 for _, v in p.Inventory:GetChildren() do n += v.Value end return n end
		local ba, bb = bag(A), bag(B)
		call(A, "forget") call(B, "forget")
		SS.BattleTrigger:Fire()
		until_("both see the card", 8, function() return call(A, "seen", "3 short games") and call(B, "seen", "3 short games") end)
		note("the pot on A's screen:", call(A, "pot"), "| on B's:", call(B, "pot"))
		call(A, "battle", true) task.wait(0.8)
		note("A joined. A reads:", call(A, "seen", "in the battle"), "| B reads:", call(B, "seen", " is in"), "| pot on B's screen:", call(B, "pot"))
		call(B, "battle", true) task.wait(0.8)
		note("both in. B reads:", call(B, "seen", "more diver"), "| pot:", call(B, "pot"))
		if not until_("both in the arena", 40, function() return A:GetAttribute("InArena") and B:GetAttribute("InArena") end) then return end
		local function game_(mode) local m until_(mode .. " has started", 30, function() m = call(A, "golden", "arena") return type(m) == "table" and m.mode == mode end) while m and workspace:GetServerTimeNow() < m.startAt + 0.3 do task.wait(0.1) end return m end
		-- game 1
		game_("rush")
		for i = 1, 9 do local who = i % 3 == 0 and B or A for _, o in workspace.ArenaLive:GetChildren() do if o.Name == "RushCoral" then who.Character:PivotTo(CFrame.new(o.Position)) break end end task.wait(0.5) end
		note("on A's screen:", call(A, "seen", "best:"), "| on B's:", call(B, "seen", "best:"), "| weapons in the Rush:", A.Backpack:FindFirstChild("HarpoonGun") ~= nil)
		until_("scores after game 1", 60, function() return call(A, "seen", "scores after") ~= false end) task.wait(1.6)
		note("A's table:", call(A, "rows"), "| frozen:", hrp(A).Anchored, hrp(B).Anchored)
		-- game 2
		game_("kos")
		A.Character.Humanoid:EquipTool(A.Backpack:FindFirstChild("HarpoonGun") or A.Character:FindFirstChild("HarpoonGun")) task.wait(0.4)
		duel(A, B) note("after shot 1: B health", B.Character.Humanoid.Health) task.wait(2.6)
		duel(A, B) task.wait(0.3) note("after shot 2: B health", B.Character.Humanoid.Health, "still in:", B:GetAttribute("InArena"), "held:", hrp(B).Anchored, "| B reads:", call(B, "seen", "knocked out"), "| A reads:", call(A, "seen", "best:"))
		call(A, "shoot", hrp(B).Position) task.wait(3.6) note("3 s later: B free again:", hrp(B).Anchored == false, "health", B.Character.Humanoid.Health)
		B.Character:PivotTo(CFrame.new(workspace.Arena:GetAttribute("Center") + Vector3.new(30, -70, 30))) task.wait(1) note("B fell off: health", B.Character.Humanoid.Health, "height above the middle", string.format("%.0f", hrp(B).Position.Y - workspace.Arena:GetAttribute("Center").Y))
		task.wait(3) A.Character.Humanoid.Health = 0 task.wait(4) note("A pressed Reset: alive again", A.Character and A.Character:FindFirstChild("Humanoid") and A.Character.Humanoid.Health, "in the arena", hrp(A) and (hrp(A).Position - workspace.Arena:GetAttribute("Center")).Magnitude < 120, "with a harpoon gun", A.Backpack:FindFirstChild("HarpoonGun") ~= nil or A.Character:FindFirstChild("HarpoonGun") ~= nil)
		until_("scores after game 2", 80, function() return call(A, "seen", "scores after game 2") ~= false end) task.wait(1.6) note("A's table:", call(A, "rows"))
		-- game 3
		game_("teams")
		local ta, tb = A:GetAttribute("ArenaTeam"), B:GetAttribute("ArenaTeam") note("teams: A", ta, "B", tb, "| A reads:", call(A, "seen", "your coral"), call(A, "seen", "their coral"))
		local mine, theirs = workspace.ArenaLive:FindFirstChild("TeamCoral" .. ta), workspace.ArenaLive:FindFirstChild("TeamCoral" .. tb)
		local pick for _, t in A.Backpack:GetChildren() do if t.Name ~= "HarpoonGun" and t:IsA("Tool") then pick = t end end A.Character.Humanoid:EquipTool(pick)
		local function stand(p, coral) local cf, s = coral:GetBoundingBox() local at = cf.Position - Vector3.new(0, s.Y / 2 - 3, 0) p.Character:PivotTo(CFrame.lookAt(at + Vector3.new(at.X > 2400 and -7 or 7, 0.3, 0), at)) end
		stand(A, mine) task.wait(0.5) for _ = 1, 2 do call(A, "swing") task.wait(1.6) end note("A swings at his own coral (must do nothing):", call(A, "hp"))
		stand(A, theirs) task.wait(0.5)
		local swings = 0 while theirs.Parent and swings < 30 and not call(A, "seen", "coral smashed") do swings += 1 call(A, "swing") task.wait(1.55) end
		note("their coral is gone after", swings, "swings")
		until_("final scores", 20, function() return call(A, "seen", "final scores") ~= false end) task.wait(1.4) note("A's table:", call(A, "rows"))
		until_("results", 20, function() return call(A, "seen", "of the pot") ~= false end) task.wait(2.5)
		note("A reads:", call(A, "seen", "you won"), "/", call(A, "seen", "% of the pot"), "| B reads:", call(B, "seen", "2nd"), "/", call(B, "seen", "% of the pot"))
		note("A got", A.leaderstats.Pearls.Value - pa, "pearls and", bag(A) - ba, "corals; B got", B.leaderstats.Pearls.Value - pb, "pearls and", bag(B) - bb, "corals | wins", A:GetAttribute("S_BattleWins"), tostring(B:GetAttribute("S_BattleWins")))
		until_("both back", 25, function() return not A:GetAttribute("InArena") and not B:GetAttribute("InArena") and hrp(A) and hrp(B) and hrp(A).Position.Magnitude < 900 and hrp(B).Position.Magnitude < 900 end) task.wait(1.5)
		note("back where they were: A", string.format("%.0f studs off", (hrp(A).Position - wasA).Magnitude), "B", string.format("%.0f studs off", (hrp(B).Position - wasB).Magnitude), "| HUD back:", call(A, "seen", "settings"))
		until_("battle finished", 10, function() return workspace:GetAttribute("BattleActive") == false end)
	end
	-- ===== a ranked match
	if want("ranked") then
		for _, p in {A, B} do p:SetAttribute("Level", 4) p:SetAttribute("BypassDepth", nil) end task.wait(0.3)
		note("too low a level:", call(A, "ranked", "join")) task.wait(0.3)
		for _, p in {A, B} do p:SetAttribute("Level", 12) p.Character:PivotTo(CFrame.new(p == A and 20 or -20, 14, -60)) end
		A:SetAttribute("S_Trophies", 190) A:SetAttribute("S_TrophyBest", 190) B:SetAttribute("S_Trophies", 205) B:SetAttribute("S_TrophyBest", 260) task.wait(1.2)
		local pa, pb = A.leaderstats.Pearls.Value, B.leaderstats.Pearls.Value
		note("A joins:", call(A, "ranked", "join")) task.wait(0.7) note("A reads:", call(A, "seen", "one more diver"))
		workspace:SetAttribute("GoldenNextAt", workspace:GetServerTimeNow() + 60)
		note("B joins:", call(B, "ranked", "join")) task.wait(1.4) note("with a Golden Coral due in a minute A reads:", call(A, "seen", "comes first"))
		workspace:SetAttribute("GoldenNextAt", nil) task.wait(1.4) note("without one A reads:", call(A, "seen", "get ready"))
		if not until_("both in the arena for ranked", 40, function() return A:GetAttribute("InArena") and B:GetAttribute("InArena") end) then return end
		note("trophies while it runs (counted as lost):", A:GetAttribute("S_Trophies"), B:GetAttribute("S_Trophies"))
		call(A, "forget") local m until_("ranked has started", 20, function() m = call(A, "golden", "tally") return A.Backpack:FindFirstChild("HarpoonGun") ~= nil end) task.wait(5.5)
		A.Character.Humanoid:EquipTool(A.Backpack:FindFirstChild("HarpoonGun") or A.Character:FindFirstChild("HarpoonGun")) task.wait(0.3)
		for ko = 1, 5 do
			local t = os.clock()
			while os.clock() - t < 16 do
				if not hrp(B).Anchored then duel(A, B) end
				local x = call(A, "seen", "knock-out") if x and tonumber(x:match("You: (%d+)")) == ko then break end
				if call(A, "seen", "you won") then break end
				task.wait(2.3)
			end
		end
		until_("result", 40, function() return call(A, "seen", "rank:") ~= false or call(A, "seen", "you won") ~= false end) task.wait(3)
		note("A reads:", call(A, "seen", "rank:"), "|", call(A, "seen", " to "), "| B reads:", call(B, "seen", "match over"), "|", call(B, "seen", " to "))
		note("trophies: A", A:GetAttribute("S_Trophies"), "best", A:GetAttribute("S_TrophyBest"), "| B", B:GetAttribute("S_Trophies"), "best", B:GetAttribute("S_TrophyBest"), "| pearls", A.leaderstats.Pearls.Value - pa, B.leaderstats.Pearls.Value - pb, "| wins", A:GetAttribute("S_RankedWins"), tostring(B:GetAttribute("S_RankedWins")))
		until_("both back", 25, function() return not A:GetAttribute("InArena") and not B:GetAttribute("InArena") and hrp(A) and hrp(B) and hrp(A).Position.Magnitude < 900 and hrp(B).Position.Magnitude < 900 end)
		for i = 1, 5 do task.wait(0.4) note("claim", i, call(A, "claim")) end
		note("road taken", A:GetAttribute("S_RoadGot"), "| over A's head:", A.Character.Head.LevelTag:FindFirstChild("Rank") and A.Character.Head.LevelTag.Rank.Text)
	end
	-- ===== somebody leaves in the middle of a battle
	if want("leave") then
		call(A, "forget") task.wait(1) SS.BattleTrigger:Fire() task.wait(2) call(A, "battle", true) call(B, "battle", true)
		if until_("both in the arena again", 40, function() return A:GetAttribute("InArena") and B:GetAttribute("InArena") end) then
			task.wait(8) local w = A:GetAttribute("S_BattleWins") or 0 note("client errors B:", call(B, "errors")) B:Kick("test: leaves in the middle")
			until_("A gets a result", 60, function() return call(A, "seen", "of the pot") ~= false end) task.wait(2) note("A reads:", call(A, "seen", "% of the pot"), "| wins", w, "->", A:GetAttribute("S_BattleWins"))
			until_("A back", 25, function() return not A:GetAttribute("InArena") and hrp(A) and hrp(A).Position.Magnitude < 900 end)
			note("client errors A:", call(A, "errors")) return
		end
	end
	note("client errors A:", call(A, "errors")) note("client errors B:", call(B, "errors"))
end)
if not good then note("TEST SCRIPT ERROR", err) end
stop(good)
