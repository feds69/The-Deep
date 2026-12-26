-- Breath: the server decides who is under water and how much air they have left.
local Players = game:GetService("Players")
local C = require(game.ReplicatedStorage:WaitForChild("CoralConfig"))
local T = workspace.Terrain
local REFILL = 2.5 -- seconds from empty to full at the surface
local DROWN_EVERY, DROWN_DAMAGE = 0.5, 6

local function underwater(head)
	local p = head.Position
	if p.Y >= -0.4 then return false end
	local lo = Vector3.new(math.floor(p.X / 4) * 4, math.floor(p.Y / 4) * 4, math.floor(p.Z / 4) * 4)
	return T:ReadVoxels(Region3.new(lo, lo + Vector3.new(4, 4, 4)), 4)[1][1][1] == Enum.Material.Water
end

local air, shown, drown = {}, {}, {} -- exact air, the value players see (quarter seconds), drowning timer
Players.PlayerRemoving:Connect(function(p) air[p], shown[p], drown[p] = nil, nil, nil end)
while true do
	local dt = task.wait(0.1)
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local head = char and char:FindFirstChild("Head")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local max = plr:GetAttribute("MaxBreath") or C.MaxBreath
		local seen = plr:GetAttribute("Breath")
		local b = seen ~= shown[plr] and seen or air[plr] or max -- another script refilled it (admin, arena): take that value
		if head and hum and hum.Health > 0 then
			local uw = underwater(head)
			plr:SetAttribute("Underwater", uw)
			b = uw and math.max(0, b - dt) or math.min(max, b + dt * max / REFILL)
			if b <= 0 then
				drown[plr] = (drown[plr] or 0) + dt
				if drown[plr] >= DROWN_EVERY then
					drown[plr] = 0
					hum:TakeDamage(DROWN_DAMAGE)
				end
			end
		else
			b = max
		end
		air[plr] = b
		shown[plr] = math.ceil(b * 4) / 4
		plr:SetAttribute("Breath", shown[plr])
	end
end
