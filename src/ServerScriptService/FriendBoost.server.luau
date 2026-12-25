-- FriendBoost: +10% pearls on every sale while one Roblox friend is in the same server, +12% with two, +14% with three or more.
-- CoralMining multiplies sales by the FriendMult attribute.
local Players = game:GetService("Players")
local Notify = game.ReplicatedStorage:WaitForChild("Notify")
local MULT = {1.10, 1.12, 1.14}
local friends = {} -- [player] = {[other player] = true}

local function update(p)
	local n = 0
	for other in friends[p] or {} do if other.Parent then n += 1 end end
	p:SetAttribute("Friends", n)
	p:SetAttribute("FriendMult", n > 0 and MULT[math.min(n, 3)] or 1)
end
local function areFriends(a, b)
	local ok, yes = pcall(function() return a:IsFriendsWithAsync(b.UserId) end)
	return ok and yes == true
end
local function join(p)
	friends[p] = {}
	update(p)
	for _, other in Players:GetPlayers() do
		if other ~= p and friends[other] and areFriends(p, other) and p.Parent and other.Parent then
			friends[p][other], friends[other][p] = true, true
			update(p)
			update(other)
			Notify:FireClient(other, "Friend boost", p.DisplayName .. " is here: +" .. math.round((other:GetAttribute("FriendMult") - 1) * 100) .. "% pearls on every sale.")
		end
	end
	if (p:GetAttribute("Friends") or 0) > 0 then
		Notify:FireClient(p, "Friend boost", "+" .. math.round((p:GetAttribute("FriendMult") - 1) * 100) .. "% pearls on every sale while your friends are here.")
	end
end
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do task.spawn(join, p) end
Players.PlayerRemoving:Connect(function(p)
	local mine = friends[p] or {}
	friends[p] = nil
	for other in mine do
		if friends[other] then friends[other][p] = nil update(other) end
	end
end)
