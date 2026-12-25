-- Battle: about every 20 minutes everybody on the server is asked to join. Whoever says yes plays three short games in the
-- Coral Arena. Your place after three games decides how much of the pot you get. One diver alone plays against the clock.
-- The rules of the games are in ArenaKit, the numbers in BattleConfig, the card, scores and results in BattleUI.
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local SSS = game.ServerScriptService
local Arena = require(SSS:WaitForChild("ArenaKit"))
local Bag = require(SSS:WaitForChild("Bag"))
local Progression = require(SSS:WaitForChild("Progression"))
local Eco = require(RS:WaitForChild("Economy"))
local Cat = require(RS:WaitForChild("CoralCatalog"))
local B = require(RS:WaitForChild("BattleConfig"))
local Notify = RS:WaitForChild("Notify")
local R = RS:WaitForChild("Remotes")
local Ev = R:FindFirstChild("Battle") or Instance.new("RemoteEvent")
Ev.Name = "Battle"
Ev.Parent = R
local trigger = game.ServerStorage:FindFirstChild("BattleTrigger") or Instance.new("BindableEvent")
trigger.Name = "BattleTrigger"
trigger.Parent = game.ServerStorage

local rng = Random.new()
local now = Arena.now
local TIERS = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}
local lobby = nil -- {endsAt, yes = {players in the order they joined}}

local function able(plr) -- may this player be asked?
	local step = plr:GetAttribute("TutorialStep")
	return plr.Parent ~= nil and plr:GetAttribute("Loaded") == true and plr:GetAttribute("InArena") ~= true and (step == nil or step == "done") and plr:GetAttribute("TutorialDone") == true
end

-- ================= the pot
-- in the diver's own rarity: corals, corals of one rarity higher, pearls. The best divers get more Legendaries instead of a higher rarity
local function potFor(plr, n)
	local t = Eco.tier(plr)
	local own, high = B.Own * n, B.high(n)
	if t == 5 then own, high = own + high * 2, 0 end
	return {own = own, ownRarity = TIERS[t], high = high, highRarity = TIERS[math.min(t + 1, 5)], pearls = Eco.pearls(plr, B.Minutes * n)}
end
local function names(list)
	local t = {}
	for i, p in list do t[i] = {uid = p.UserId, name = p.DisplayName} end
	return t
end
local function lobbyMsg(plr) return {t = "lobby", id = lobby.id, endsAt = lobby.endsAt, who = names(lobby.yes), pot = potFor(plr, math.max(1, #lobby.yes)), you = table.find(lobby.yes, plr) ~= nil} end
local function tellLobby() for _, p in Players:GetPlayers() do if able(p) then Ev:FireClient(p, lobbyMsg(p)) end end end

Ev.OnServerEvent:Connect(function(plr, yes)
	if not lobby or not able(plr) or now() > lobby.endsAt then return end
	local i = table.find(lobby.yes, plr)
	if yes == true and not i then table.insert(lobby.yes, plr) elseif yes == false and i then table.remove(lobby.yes, i) else return end
	tellLobby()
end)
Players.PlayerRemoving:Connect(function(plr)
	local i = lobby and table.find(lobby.yes, plr)
	if i then table.remove(lobby.yes, i) tellLobby() end
end)
local function watch(plr) -- somebody who joins the server while the card is up gets it too
	plr:GetAttributeChangedSignal("Loaded"):Connect(function() if lobby and able(plr) then Ev:FireClient(plr, lobbyMsg(plr)) end end)
end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do watch(p) end

-- ================= corals of the prize
local function hand(plr, rarity, n) -- random corals of one rarity, as {{id, n}, ...}
	local pool, got = {}, {}
	for _, sp in Cat.Book do if sp.rarity == rarity and sp.page == 1 then pool[#pool + 1] = sp.id end end
	for _ = 1, n do
		local id = pool[rng:NextInteger(1, #pool)]
		got[id] = (got[id] or 0) + 1
	end
	local list = {}
	for id, k in got do Bag.give(plr, id, k) list[#list + 1] = {id = id, n = k} end
	table.sort(list, function(a, b) return a.id < b.id end)
	return list
end

-- ================= one battle
local function teamsFor(divers) -- the strongest with the weakest
	local team = {}
	for i, d in divers do team[d.plr] = (i % 4 == 1 or i % 4 == 0) and 1 or 2 end
	return team
end
local function rank(divers)
	table.sort(divers, function(a, b)
		if a.points ~= b.points then return a.points > b.points end
		if a.did ~= b.did then return a.did > b.did end
		return a.i < b.i
	end)
end
local function rows(divers)
	local t = {}
	for i, d in divers do t[i] = {uid = d.plr.UserId, name = d.plr.DisplayName, got = d.got, points = d.points, did = d.last} end
	return t
end
local function play(list)
	local divers, back = {}, {}
	for i, p in list do
		local _, hrp = Arena.parts(p)
		divers[i] = {plr = p, i = i, points = 0, did = 0, medals = 0}
		back[p] = hrp and hrp.CFrame
	end
	local solo = #divers == 1
	local function here() for i = #divers, 1, -1 do if not divers[i].plr.Parent then table.remove(divers, i) end end return #divers > 0 end
	local function tell(msg) for _, d in divers do if d.plr.Parent then Ev:FireClient(d.plr, msg) end end end
	for g, cfg in B.Games do
		if not here() then break end
		tell({t = "game", i = g, solo = solo})
		task.wait(g == 1 and 0.7 or 0.4)
		local at = {}
		for i, d in divers do at[i] = d.plr end
		local team = cfg.mode == "teams" and (solo and {[divers[1].plr] = 1} or teamsFor(divers)) or nil
		local r = Arena.play(at, {mode = cfg.mode, time = cfg.time, solo = solo, teams = team})
		-- points for this game
		local order = Arena.order(r)
		local size, best = {0, 0}, {}
		for _, e in order do if e.st.team then size[e.st.team] += 1 if e.st.score > 0 and not best[e.st.team] then best[e.st.team] = e.plr end end end
		for _, d in divers do d.got, d.last = 0, 0 end
		for i, e in order do
			local d for _, x in divers do if x.plr == e.plr then d = x end end
			if d then
				local v = cfg.mode == "kos" and e.st.kills or e.st.score
				d.last = v
				d.did += cfg.mode == "teams" and v / 100 or v
				if solo then
					d.got = B.medals(g, cfg.mode == "teams" and (r.lost and math.max(1, r.left) or 0) or v)
					d.medals += d.got
				elseif cfg.mode == "teams" then
					d.got = (r.win == nil and B.Team.draw or r.win == e.st.team and B.Team.win or B.Team.lose) + (size[e.st.team] > 1 and best[e.st.team] == e.plr and B.Team.best or 0)
				else
					local place = i
					while place > 1 and order[place - 1].k[1] == e.k[1] and order[place - 1].k[2] == e.k[2] do place -= 1 end -- the same result, the same points
					d.got = B.Points[place] or 1
				end
				d.points += d.got
			end
		end
		for p in r.players do local _, hrp = Arena.parts(p) if hrp then hrp.Anchored = true end end -- everybody holds still while the scores are up
		if not here() then Arena.clear(r) break end
		rank(divers)
		task.wait(0.9)
		tell({t = "board", i = g, last = g == #B.Games, solo = solo, rows = rows(divers)})
		task.wait(g == #B.Games and 3.4 or 4.6)
		Arena.clear(r, true)
	end
	if not here() then return end

	-- the pot is shared out
	local n = #divers
	local shares = {}
	for i, d in divers do shares[i] = solo and B.soloShare(d.medals) or B.share(i, n) end
	local lots = B.split(B.Own * n, shares)
	if solo then lots[1] = math.max(1, math.floor(B.Own * shares[1] + 0.5)) end
	local result = {}
	for i, d in divers do
		local p = d.plr
		local pot = potFor(p, n)
		local own, high = lots[i], (solo and d.medals >= 6 or not solo and i <= B.high(n)) and 1 or 0
		if pot.high == 0 then own, high = own + high * 2, 0 end
		local got = {pearls = Eco.pearls(p, B.Minutes * n * shares[i]), corals = {}, xp = Eco.xp(p, (solo and 40 + d.medals * 20 or i == 1 and 300 or math.max(80, 200 - i * 30)))}
		for _, c in hand(p, pot.ownRarity, own) do table.insert(got.corals, c) end
		if high > 0 then for _, c in hand(p, pot.highRarity, high) do table.insert(got.corals, 1, c) end end
		p.leaderstats.Pearls.Value += got.pearls
		Progression.Award(p, got.xp)
		p:SetAttribute("S_Battles", (p:GetAttribute("S_Battles") or 0) + 1)
		if i == 1 and not solo then p:SetAttribute("S_BattleWins", (p:GetAttribute("S_BattleWins") or 0) + 1) end
		result[p] = got
	end
	local list2 = rows(divers)
	for i, d in divers do
		if d.plr.Parent then Ev:FireClient(d.plr, {t = "end", solo = solo, place = i, medals = d.medals, share = math.floor(shares[i] * 100 + 0.5), rows = list2, got = result[d.plr]}) end
	end
	if not solo then Notify:FireAllClients("Battle won", divers[1].plr.DisplayName .. " won the battle against " .. (n == 2 and "1 diver" or n - 1 .. " divers") .. ".") end
	task.wait(9)
	for _, d in divers do Arena.home(d.plr, back[d.plr]) end
	task.wait(1)
end

local function run()
	if workspace:GetAttribute("BattleActive") or not Arena.take("battle", 5) then return end
	workspace:SetAttribute("BattleActive", true)
	workspace:SetAttribute("BattleNextAt", nil)
	lobby = {id = math.floor(now() * 10), endsAt = now() + B.Lobby, yes = {}}
	tellLobby()
	while now() < lobby.endsAt do
		task.wait(0.25)
		-- nobody left to ask: go early
		local open = 0
		for _, p in Players:GetPlayers() do if able(p) and not table.find(lobby.yes, p) then open += 1 end end
		if open == 0 and #lobby.yes > 0 and lobby.endsAt - now() > 5 then
			lobby.endsAt = now() + 5
			tellLobby()
		end
	end
	local yes = lobby.yes
	lobby = nil
	local list = {}
	for _, p in yes do
		local _, hrp, hum = Arena.parts(p)
		if able(p) and hrp and hum and hum.Health > 0 then list[#list + 1] = p end
	end
	for _, p in Players:GetPlayers() do Ev:FireClient(p, {t = table.find(list, p) and "go" or "closed"}) end
	if #list > 0 then
		local ok, err = pcall(play, list)
		if not ok then
			warn("[Battle] " .. tostring(err))
			for _, p in list do if p.Parent and p:GetAttribute("InArena") then Arena.home(p) end end
		end
	end
	Arena.free("battle")
	workspace:SetAttribute("BattleActive", false)
end
trigger.Event:Connect(run)
workspace:SetAttribute("BattleActive", false)
