-- LiftRide: the exit lift. Press E in the water: you shoot straight up the glass tube,
-- fly out of the top in a real parabola (peak = 2 character heights above the tube top)
-- and land on your feet on the main path.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local TUBE_TOP = 6 -- tube top above the deck (studs)

RS:WaitForChild("Remotes"):WaitForChild("LiftRide").OnClientEvent:Connect(function(d)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	char:SetAttribute("AirLift", true) -- pauses the swim controller
	local face = Vector3.new(d.land.X, 0, d.land.Z) - Vector3.new(d.centre.X, 0, d.centre.Z)
	face = face.Magnitude > 0.1 and face.Unit or Vector3.new(0, 0, -1)
	local function cf(p) return CFrame.lookAt(p, p + face) end
	hrp.Anchored = true
	-- turn the camera the way you are going to land, so the island and its shops are in front of you
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Custom then
		for _ = 1, 3 do
			cam.CFrame = CFrame.lookAt(hrp.Position - face * 12 + Vector3.new(0, 4, 0), hrp.Position + Vector3.new(0, 1.5, 0))
			RunService.RenderStepped:Wait()
		end
	end
	local head = char:FindFirstChild("Head")
	local feetY = hrp.Position.Y - hrp.Size.Y / 2 - hum.HipHeight
	local charH = head and (head.Position.Y + head.Size.Y / 2 - feetY) or 5.5 -- feet to top of head (ignores held tools)
	local standY = d.deckY + hum.HipHeight + hrp.Size.Y / 2 + 0.05
	local topY = d.deckY + TUBE_TOP + hrp.Size.Y / 2
	-- 1) shoot up the tube, fast and accelerating
	local start = hrp.Position
	local bottom = Vector3.new(d.centre.X, math.min(start.Y, -2), d.centre.Z)
	local T1 = 0.4
	local t0 = os.clock()
	while true do
		local k = math.min(1, (os.clock() - t0) / T1)
		local e = k * k -- accelerate
		local hz = Vector3.new(start.X, 0, start.Z):Lerp(Vector3.new(d.centre.X, 0, d.centre.Z), math.min(1, k * 3))
		hrp.CFrame = cf(Vector3.new(hz.X, bottom.Y + (topY - bottom.Y) * e, hz.Z))
		if k >= 1 then break end
		RunService.Heartbeat:Wait()
	end
	-- 2) ballistic arc: peak 2 character heights above where you leave the tube
	local g = workspace.Gravity
	local apex = topY + 2 * charH
	local vy = math.sqrt(2 * g * (apex - topY))
	local tUp = vy / g
	local tDown = math.sqrt(2 * (apex - standY) / g)
	local T = tUp + tDown
	local p0 = Vector3.new(d.centre.X, 0, d.centre.Z)
	local p1 = Vector3.new(d.land.X, 0, d.land.Z)
	t0 = os.clock()
	while true do
		local t = math.min(T, os.clock() - t0)
		local h = p0:Lerp(p1, t / T)
		local y = topY + vy * t - 0.5 * g * t * t
		hrp.CFrame = cf(Vector3.new(h.X, y, h.Z))
		if t >= T then break end
		RunService.Heartbeat:Wait()
	end
	hrp.CFrame = cf(Vector3.new(d.land.X, standY, d.land.Z))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.Anchored = false
	char:SetAttribute("AirLift", nil)
	hum:ChangeState(Enum.HumanoidStateType.Landed)
end)
