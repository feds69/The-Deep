-- Ranked: a queue you can join from anywhere, short knock-out matches in the Coral Arena, trophies, ranks and the reward road.
-- Trophies are saved: S_Trophies (now), S_TrophyBest (most ever) and S_RoadGot (rewards taken). Numbers: RankConfig. Screen: RankedUI.
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local SSS = game.ServerScriptService
local Arena = require(SSS:WaitForChild("ArenaKit"))
local Bag = require(SSS:WaitForChild("Bag"))
local Progression = require(SSS:WaitForChild("Progression"))
local Eco = require(RS:WaitForChild("Economy"))
local C = require(RS:WaitForChild("RankConfig"))
local R = RS:WaitForChild("Remotes")
local Ev = R:FindFirstChild("RankedEvt") or Instance.new("RemoteEvent")
Ev.Name = "RankedEvt"
Ev.Parent = R
local Fn = R:FindFirstChild("Ranked") or Instance.new("RemoteFunction")
Fn.Name = "Ranked"
Fn.Parent = R
local now = Arena.now
local MATCH = C.Time + 25 -- seconds a match takes from start to finish

local queue, startsAt = {}, nil
local function get(p, k) return p:GetAttribute(k) or 0 end
local function able(p)
	local step = p:GetAttribute("TutorialStep")
	return p.Parent ~= nil and p:GetAttribute("Loaded") == true and p:GetAttribute("InArena") ~= true and (step == nil or step == "done") and (p:GetAttribute("Level") or 1) >= C.Level
end
local function soon() -- what a match has to wait for: the Golden Coral and the Battle need the arena themselves
	for k, what in {Golden = "golden", Battle = "battle"} do
		local t = workspace:GetAttribute(k .. "NextAt")
		if workspace:GetAttribute(k .. "Active") or t and t - now() < MATCH then return what end
	end
	return Arena.Busy and "arena" or nil
end
local last = nil -- what the queue was last told it is waiting for
local function tellQueue()
	local names = {}
	for i, p in queue do names[i] = {uid = p.UserId, name = p.DisplayName} end
	for _, p in queue do Ev:FireClient(p, {t = "queue", who = names, startsAt = startsAt, wait = #queue >= C.Min and not startsAt and soon() or nil}) end
end
local function leave(p)
	local i = table.find(queue, p)
	if not i then return end
	table.remove(queue, i)
	if p.Parent then Ev:FireClient(p, {t = "left"}) end
	tellQueue()
end
Players.PlayerRemoving:Connect(leave)

-- ================= one match
local function play(list)
	local back, was, n = {}, {}, #list
	for _, p in list do
		local _, hrp = Arena.parts(p)
		back[p] = hrp and hrp.CFrame
		was[p] = get(p, "S_Trophies")
		local _, rank = C.rank(was[p])
		p:SetAttribute("S_Trophies", math.max(rank.at, was[p] + C.gain(n, n))) -- counted as a loss until it is over, so leaving never pays
		Ev:FireClient(p, {t = "go"})
	end
	task.wait(0.7)
	local t0 = now()
	local r = Arena.play(list, {mode = "kos", time = C.Time, target = C.Target})
	local pay = math.clamp((now() - t0 - Arena.CFG.StartDelay) / 45, 0.4, 1) -- a match that is over at once pays less, so friends can't trade quick wins for pearls
	for p in r.players do local _, hrp = Arena.parts(p) if hrp then hrp.Anchored = true end end
	local order, rows = Arena.order(r), {}
	local places = {}
	for i, e in order do
		places[i] = i > 1 and order[i - 1].k[1] == e.k[1] and order[i - 1].k[2] == e.k[2] and places[i - 1] or i -- the same result, the same place
		rows[i] = {uid = e.plr.UserId, name = e.plr.DisplayName, points = e.st.kills, place = places[i], got = 0}
	end
	local draw = #order > 1 and places[#order] == 1 -- everybody level: nobody wins or loses trophies
	task.wait(1.1)
	for i, e in order do
		local p, place = e.plr, places[i]
		local before = was[p]
		local _, rank = C.rank(before)
		local after = draw and before or math.max(rank.at, before + C.gain(place, n))
		p:SetAttribute("S_Trophies", after)
		p:SetAttribute("S_TrophyBest", math.max(get(p, "S_TrophyBest"), after))
		p:SetAttribute("S_Ranked", get(p, "S_Ranked") + 1)
		local first = place == 1 and not draw
		if first then p:SetAttribute("S_RankedWins", get(p, "S_RankedWins") + 1) end
		local pearls, xp = Eco.pearls(p, (first and 3 or 1.5) * pay), math.floor(Eco.xp(p, first and 160 or 80) * pay)
		p.leaderstats.Pearls.Value += pearls
		Progression.Award(p, xp)
		Progression.Tag(p)
		Ev:FireClient(p, {t = "end", place = place, draw = draw, before = before, after = after, pearls = pearls, xp = xp, rows = rows})
	end
	task.wait(8)
	Arena.clear(r, true)
	for p in r.players do Arena.home(p, back[p]) end
	task.wait(1)
end
task.spawn(function()
	while true do
		task.wait(0.5)
		for i = #queue, 1, -1 do if not able(queue[i]) then leave(queue[i]) end end
		local ready = #queue >= C.Min and not soon()
		if ready and not startsAt then startsAt = now() + (#queue >= C.Max and 5 or C.Gather) tellQueue()
		elseif not ready and startsAt then startsAt = nil tellQueue()
		elseif ready and #queue >= C.Max and startsAt - now() > 5 then startsAt = now() + 5 tellQueue() end
		local why = #queue >= C.Min and soon() or nil
		if why ~= last then last = why tellQueue() end
		if startsAt and now() >= startsAt then
			local list = {}
			for _ = 1, math.min(#queue, C.Max) do
				local p = table.remove(queue, 1)
				local _, hrp, hum = Arena.parts(p)
				if hrp and hum and hum.Health > 0 then list[#list + 1] = p else Ev:FireClient(p, {t = "left"}) end
			end
			startsAt = nil
			tellQueue()
			if #list >= C.Min and Arena.take("ranked", 0) then
				local ok, err = pcall(play, list)
				if not ok then
					warn("[Ranked] " .. tostring(err))
					for _, p in list do if p.Parent and p:GetAttribute("InArena") then Arena.home(p) end end
				end
				Arena.free("ranked")
			else
				for _, p in list do table.insert(queue, p) end
				tellQueue()
			end
		end
	end
end)

-- ================= the reward road
local function reward(p, r)
	local got = {}
	if r.minutes then got.pearls = Eco.pearls(p, r.minutes) p.leaderstats.Pearls.Value += got.pearls end
	if r.own then got.coral, got.n = Eco.coral(p), r.own Bag.give(p, got.coral, r.own) end
	if r.high then got.high, got.hn = Eco.coral(p, true), r.high Bag.give(p, got.high, r.high) end
	for k, a in {tonic = "S_PotPearl", draught = "S_PotXP"} do
		if r[k] then p:SetAttribute(a, math.max(os.time(), get(p, a)) + r[k] * 60) got[k] = r[k] end
	end
	return got
end
local calls = {}
Players.PlayerRemoving:Connect(function(p) calls[p] = nil end)
Fn.OnServerInvoke = function(p, what)
	if not p:GetAttribute("Loaded") then return false, "Still loading" end
	if calls[p] and os.clock() - calls[p] < 0.25 then return false, "One moment" end
	calls[p] = os.clock()
	if what == "join" then
		if (p:GetAttribute("Level") or 1) < C.Level then return false, "Ranked opens at level " .. C.Level end
		if not able(p) then return false, "Not right now" end
		if not table.find(queue, p) then table.insert(queue, p) tellQueue() end
		return true
	elseif what == "leave" then leave(p) return true
	elseif what == "claim" then
		local i = get(p, "S_RoadGot") + 1
		local r = C.Road[i]
		if not r then return false, "You have everything" end
		if get(p, "S_TrophyBest") < r.at then return false, "You need " .. r.at .. " trophies" end
		p:SetAttribute("S_RoadGot", i)
		return true, reward(p, r)
	end
	return false, "Unknown request"
end
