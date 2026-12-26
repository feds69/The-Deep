-- Pets: wakes corals up with a Life Potion, and decides which pets come along. Saved: S_Life (potions), S_Pets (all you have), S_PetsOn (with you now).
-- What each pet gives is in PetConfig. PetPearl and PetXP go into the selling and XP bonuses, PetAir and PetBag into air and bag (Districts.applyEffects).
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local Bag = require(game.ServerScriptService:WaitForChild("Bag"))
local Progression = require(game.ServerScriptService:WaitForChild("Progression"))
local C = require(RS:WaitForChild("PetConfig"))
local Eco = require(RS:WaitForChild("Economy"))
local R = RS:WaitForChild("Remotes")
local Fn = R:FindFirstChild("Pets") or Instance.new("RemoteFunction")
Fn.Name = "Pets"
Fn.Parent = R

local function lists(p) return C.split(p:GetAttribute("S_Pets")), C.split(p:GetAttribute("S_PetsOn")) end
local function apply(p) -- what the pets that came along give
	local sum = {PetPearl = 0, PetXP = 0, PetAir = 0, PetBag = 0}
	local _, on = lists(p)
	for i, id in on do if i <= #C.Slots then local e = C.ById[id] sum[e.attr] += e.n end end
	for k, n in sum do if (p:GetAttribute(k) or 0) ~= n then p:SetAttribute(k, n) end end
end
local function take(p, id) -- one of each creature; the oldest goes home when there is no room
	local have, on = lists(p)
	if not table.find(have, id) or table.find(on, id) then return false end
	for i = #on, 1, -1 do if C.ById[on[i]].kind == C.ById[id].kind then table.remove(on, i) end end
	table.insert(on, id)
	while #on > C.slots(p:GetAttribute("Level") or 1) do table.remove(on, 1) end
	p:SetAttribute("S_PetsOn", table.concat(on, ","))
	return true
end
local function watch(p)
	p:GetAttributeChangedSignal("S_PetsOn"):Connect(function() apply(p) end)
	p:GetAttributeChangedSignal("Loaded"):Connect(function() apply(p) end)
	if p:GetAttribute("Loaded") then apply(p) end
end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do watch(p) end

local calls = {}
Players.PlayerRemoving:Connect(function(p) calls[p] = nil end)
Fn.OnServerInvoke = function(p, what, id)
	if not p:GetAttribute("Loaded") then return false, "Still loading" end
	if calls[p] and os.clock() - calls[p] < 0.15 then return false, "One moment" end
	calls[p] = os.clock()
	local e = type(id) == "string" and C.ById[id]
	if not e then return false, "Unknown pet" end
	local have, on = lists(p)
	if what == "wake" then
		if table.find(have, id) then return false, "You already have this pet" end
		if (p:GetAttribute("S_Life") or 0) < 1 then return false, "You need a Life Potion from the Cauldron" end
		if not Bag.take(p, id, 1) then return false, "You need this coral in your bag" end
		p:SetAttribute("S_Life", p:GetAttribute("S_Life") - 1)
		table.insert(have, id)
		p:SetAttribute("S_Pets", table.concat(have, ","))
		take(p, id)
		Progression.Award(p, Eco.xp(p, 100))
		return true
	elseif what == "on" then return take(p, id), "It's with you already"
	elseif what == "off" then
		local i = table.find(on, id)
		if not i then return false, "It isn't with you" end
		table.remove(on, i)
		p:SetAttribute("S_PetsOn", table.concat(on, ","))
		return true
	end
	return false, "Unknown request"
end
