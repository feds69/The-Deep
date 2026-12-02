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
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hrp and hum then
		-- stand them straight up on the ground at the island spawn, facing the plaza (+Z)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { char }
		local p = islandSpawn.Position
		local hit = workspace:Raycast(Vector3.new(p.X, p.Y + 40, p.Z), Vector3.new(0, -100, 0), params)
		local ground = hit and hit.Position or p
		local height = hum.HipHeight + hrp.Size.Y / 2
		local pos = ground + Vector3.new(0, height + 0.1, 0)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(0, 0, 1)))
		hum:ChangeState(Enum.HumanoidStateType.Running)
	end
end)
