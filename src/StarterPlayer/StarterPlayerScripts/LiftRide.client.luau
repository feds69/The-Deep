-- LiftRide: the exit lift ride. Glide into the glass tube, rise to the top facing the dock,
-- then get launched out in an arc and land standing on the main path.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

RS:WaitForChild("Remotes"):WaitForChild("LiftRide").OnClientEvent:Connect(function(d)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	char:SetAttribute("AirLift", true) -- pauses the swim controller
	local face = Vector3.new(d.land.X, 0, d.land.Z) - Vector3.new(d.centre.X, 0, d.centre.Z)
	face = face.Magnitude > 0.1 and face.Unit or Vector3.new(0, 0, -1)
	local function at(y) local p = Vector3.new(d.centre.X, y, d.centre.Z) return CFrame.lookAt(p, p + face) end
	hrp.Anchored = true
	-- into the tube, then up
	local t1 = TweenService:Create(hrp, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { CFrame = at(-2.2) })
	t1:Play() t1.Completed:Wait()
	local topY = d.deckY + 10.5
	local t2 = TweenService:Create(hrp, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { CFrame = at(topY) })
	t2:Play() t2.Completed:Wait()
	-- launch out of the top in an arc and land standing on the dock
	local standY = d.deckY + hum.HipHeight + hrp.Size.Y / 2 + 0.05
	local p0 = Vector3.new(d.centre.X, topY, d.centre.Z)
	local p1 = Vector3.new(d.land.X, standY, d.land.Z)
	local apex = math.max(topY, standY) + 5
	local T = 0.75
	local t0 = os.clock()
	local RunService = game:GetService("RunService")
	while true do
		local k = math.min(1, (os.clock() - t0) / T)
		local pos = p0:Lerp(p1, k)
		local y = (1 - k) * (1 - k) * p0.Y + 2 * (1 - k) * k * (apex + 2) + k * k * p1.Y
		hrp.CFrame = CFrame.lookAt(Vector3.new(pos.X, y, pos.Z), Vector3.new(pos.X, y, pos.Z) + face)
		if k >= 1 then break end
		RunService.Heartbeat:Wait()
	end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.Anchored = false
	char:SetAttribute("AirLift", nil)
	hum:ChangeState(Enum.HumanoidStateType.Landed)
end)
