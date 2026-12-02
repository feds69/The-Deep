-- LiftExit (server): the glass exit lift at the end of the main dock (left side).
-- Swim up to its underwater doorway and press E: the client rides up the tube and is launched onto the dock.
local RS = game:GetService("ReplicatedStorage")
local Remotes = RS:WaitForChild("Remotes")
local ride = Remotes:FindFirstChild("LiftRide") or Instance.new("RemoteEvent")
ride.Name = "LiftRide"
ride.Parent = Remotes

local LIFT = Vector3.new(14.44, 0, 178.5)   -- tube centre (x/z) at the water line
local DECK_Y = 6.21
local SEA_DIR = Vector3.new(0, 0, 1)        -- doorway faces the open sea
local LAND = Vector3.new(14.44, DECK_Y, 166) -- where you land on the main path

local anchor = Instance.new("Part")
anchor.Name = "LiftPrompt"
anchor.Anchored = true
anchor.CanCollide = false
anchor.CanQuery = false
anchor.Transparency = 1
anchor.Size = Vector3.new(2, 2, 2)
anchor.Position = LIFT + SEA_DIR * 5.2 + Vector3.new(0, -2.5, 0)
anchor.Parent = workspace:WaitForChild("Island"):WaitForChild("MainDock")
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Ride Up"
prompt.ObjectText = "Exit Lift"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = anchor

local busy = {}
prompt.Triggered:Connect(function(plr)
	if busy[plr] then return end
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	if (hrp.Position - anchor.Position).Magnitude > 16 or hrp.Position.Y > 1.5 then return end
	busy[plr] = true
	ride:FireClient(plr, { centre = LIFT, deckY = DECK_Y, land = LAND })
	task.delay(4, function() busy[plr] = nil end)
end)
game:GetService("Players").PlayerRemoving:Connect(function(plr) busy[plr] = nil end)
