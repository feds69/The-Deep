-- IntroSpawn: new joins spawn on the Welcome Reef (island rise intro). When the intro finishes the
-- client fires IntroFinished; the player is moved to the main island spawn, which becomes their
-- respawn point for the rest of the session.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local ev = RS:FindFirstChild("IntroFinished") or Instance.new("RemoteEvent")
ev.Name = "IntroFinished"
ev.Parent = RS

local welcome = workspace:WaitForChild("WelcomeReef"):WaitForChild("WelcomeSpawn")
local islandSpawn = workspace:WaitForChild("Island"):WaitForChild("SpawnLocation")

local done = {}
Players.PlayerAdded:Connect(function(plr)
	plr.RespawnLocation = welcome
end)
for _, plr in Players:GetPlayers() do plr.RespawnLocation = plr.RespawnLocation or welcome end
Players.PlayerRemoving:Connect(function(plr) done[plr] = nil end)

ev.OnServerEvent:Connect(function(plr)
	if done[plr] then return end
	done[plr] = true
	plr.RespawnLocation = islandSpawn
	local char = plr.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		char:PivotTo(islandSpawn.CFrame + Vector3.new(0, 4, 0))
	end
end)
