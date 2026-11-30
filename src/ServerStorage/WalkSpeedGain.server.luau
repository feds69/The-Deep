-- @studio: Disabled (Enabled=false in Studio)
-- Gives +1 WalkSpeed for every second a player spends walking.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GAIN_INTERVAL = 1   -- seconds of walking per +1 speed
local GAIN_AMOUNT = 1
local START_SPEED = 16

local walkTime = {}

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local speed = Instance.new("IntValue")
	speed.Name = "Speed"
	speed.Value = START_SPEED
	speed.Parent = leaderstats

	walkTime[player] = 0

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.WalkSpeed = speed.Value -- keep speed after respawning
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	walkTime[player] = nil
end)

RunService.Heartbeat:Connect(function(dt)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local stats = player:FindFirstChild("leaderstats")
		local speed = stats and stats:FindFirstChild("Speed")
		if humanoid and speed and humanoid.Health > 0
			and humanoid.MoveDirection.Magnitude > 0 then
			walkTime[player] = (walkTime[player] or 0) + dt
			while walkTime[player] >= GAIN_INTERVAL do
				walkTime[player] -= GAIN_INTERVAL
				speed.Value += GAIN_AMOUNT
				humanoid.WalkSpeed = speed.Value
			end
		end
	end
end)
