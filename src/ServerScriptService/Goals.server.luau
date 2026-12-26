-- Goals: checks and pays lifetime goals and the daily 15 minutes. What the goals are lives in ReplicatedStorage.GoalConfig.
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local G = require(RS:WaitForChild("GoalConfig"))
local E = require(RS:WaitForChild("Economy"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local R = RS:WaitForChild("Remotes")
local Fn = R:FindFirstChild("Goals") or Instance.new("RemoteFunction")
Fn.Name = "Goals"
Fn.Parent = R

local TICK = 5
task.spawn(function()
	while true do
		task.wait(TICK)
		local today = G.today()
		for _, p in Players:GetPlayers() do
			if p:GetAttribute("Loaded") then
				if p:GetAttribute("S_Day") ~= today then
					p:SetAttribute("S_Day", today)
					p:SetAttribute("S_DayT", 0)
				end
				local t = p:GetAttribute("S_DayT") or 0
				if t < G.DaySeconds then p:SetAttribute("S_DayT", math.min(t + TICK, G.DaySeconds)) end
			end
		end
	end
end)

-- ("claim", goal id) or ("day"). Returns true, pearls, or false and the reason.
Fn.OnServerInvoke = function(p, what, id)
	if not p:GetAttribute("Loaded") then return false, "Still loading" end
	local pearls = p.leaderstats.Pearls
	if what == "claim" then
		local g = type(id) == "string" and G.ById[id]
		if not g then return false, "Unknown goal" end
		local _, _, step, state = G.state(p, g)
		if state ~= "ready" then return false, "Not finished yet" end
		p:SetAttribute("S_Goal_" .. id, step)
		local n = E.pearls(p, G.Minutes[step] or 2)
		pearls.Value += n
		Progression.Award(p, E.xp(p, 20 * step))
		return true, n
	elseif what == "day" then
		local secs, streak, claimed = G.day(p)
		if claimed then return false, "Come back tomorrow" end
		if secs < G.DaySeconds then return false, "Play a little longer" end
		streak += 1
		p:SetAttribute("S_Streak", streak)
		p:SetAttribute("S_DayDone", G.today())
		p:SetAttribute("S_Days", (p:GetAttribute("S_Days") or 0) + 1)
		local n = E.pearls(p, G.dayMinutes(E, streak))
		pearls.Value += n
		Progression.Award(p, E.xp(p, 60))
		return true, n, streak
	end
	return false, "Unknown request"
end
