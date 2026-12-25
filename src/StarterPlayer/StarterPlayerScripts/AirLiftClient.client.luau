-- AirLiftClient: the air cylinder gadget every player carries. Button next to the tool slot, key F.
-- Click underwater -> 2 s while it inflates (you hover) -> it drags you up by your raised right arm,
-- starting at 8 studs/s, +12 studs/s every second, max 55 studs/s -> pops at the surface. 6 s cooldown.
-- Under a rock or in a cave it first floats you sideways to the nearest open water, so you never hang under a ceiling.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local C3 = Color3.fromRGB

local INFLATE, V0, ACCEL, VMAX, COOLDOWN = 2, 8, 12, 55, 6
local SURFACE_Y = -1.5
local ev = RS:WaitForChild("Remotes"):WaitForChild("AirLift")

local gui = Instance.new("ScreenGui")
gui.Name = "AirLiftUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
local K = require(RS:WaitForChild("ReefKit"))
local root = K.layer(gui)

-- hidden during the island-rise intro; appears once the player is in the water with the pick
gui.Enabled = player:GetAttribute("IntroDone") == true
local function showBtn() gui.Enabled = player:GetAttribute("IntroDone") == true and player:GetAttribute("InArena") ~= true end -- not in arena battles
player:GetAttributeChangedSignal("IntroDone"):Connect(showBtn) player:GetAttributeChangedSignal("InArena"):Connect(showBtn)
local btn = Instance.new("ImageButton")
btn.Name = "AirLiftButton"
btn.AnchorPoint = Vector2.new(0, 1)
btn.Position = UDim2.new(0.5, 6, 1, -24)
btn.Size = UDim2.fromOffset(84, 84)
btn.BackgroundTransparency = 1
btn.AutoButtonColor = false
btn.Image = ""
btn.Parent = root
local plate = K.plate(btn, { Name = "Plate", Size = UDim2.fromScale(1, 1), ZIndex = 0 }) plate.ClipsDescendants = true
K.sprite(plate, "glow", K.RAR.Rare[1], 0.45, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.2, 1.2), ZIndex = 0 })
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
local bs = Instance.new("UIStroke") bs.Thickness = 3 bs.Transparency = 1 bs.Parent = btn
local icon = Instance.new("ImageLabel")
icon.BackgroundTransparency = 1
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Position = UDim2.fromScale(0.5, 0.5)
icon.Size = UDim2.fromScale(0.86, 0.86)
icon.Image = "rbxassetid://84437635949504"
icon.Parent = btn
local cool = Instance.new("Frame")
cool.AnchorPoint = Vector2.new(0, 1)
cool.Position = UDim2.fromScale(0, 1)
cool.Size = UDim2.fromScale(1, 0)
cool.BackgroundColor3 = C3(0, 0, 0)
cool.BackgroundTransparency = 0.45
cool.ZIndex = 3
cool.Parent = btn
Instance.new("UICorner", cool).CornerRadius = UDim.new(0, 12)
local key = Instance.new("TextLabel")
key.Position = UDim2.fromOffset(5, 5)
key.Size = UDim2.fromOffset(24, 24)
key.BackgroundTransparency = 0.25
key.BackgroundColor3 = K.INK
key.FontFace = K.F
key.TextSize = 13
key.TextColor3 = K.WHITE
key.Text = "F"
key.Visible = not K.isTouch()
key.ZIndex = 4
key.Parent = btn
Instance.new("UICorner", key).CornerRadius = UDim.new(0, 6)
local cap = Instance.new("TextLabel")
cap.AnchorPoint = Vector2.new(0.5, 1)
cap.Position = UDim2.new(0.5, 0, 0, -6)
cap.Size = UDim2.fromOffset(160, 20)
cap.BackgroundTransparency = 1
cap.FontFace = key.FontFace
cap.TextSize = 17
cap.TextColor3 = C3(255, 255, 255)
cap.Text = ""
cap.Parent = btn
local cs = Instance.new("UIStroke") cs.Thickness = 1.5 cs.Transparency = 0.4 cs.Color = C3(5, 20, 30) cs.Parent = cap

local busy, readyAt = false, 0
local function msg(text)
	cap.Text = text
	task.delay(1.4, function() cap.Text = "" end)
end

-- motors we pose by hand while lifting (R15 and R6 names)
local function motor(char, ...)
	for _, n in { ... } do local m = char:FindFirstChild(n, true) if m and m:IsA("Motor6D") then return m end end
end
local function smooth(rate, dt) return 1 - math.exp(-rate * dt) end
local function easeOutCubic(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

-- the nearest place with nothing between you and the surface. nil: there is none you can float to
local CENTRE = Vector3.new(0, 0, 236) -- the middle of the reef pit
local function openWater(char, pos)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { char }
	rp.IgnoreWater, rp.RespectCanCollide = true, true
	local function clear(p) return workspace:Spherecast(p, 2.2, Vector3.new(0, math.max(SURFACE_Y - p.Y, 0.1), 0), rp) == nil end
	if clear(pos) then return pos end
	local to = (CENTRE - pos) * Vector3.new(1, 0, 1)
	local first = math.atan2(to.Z, to.X)
	for _, d in { 5, 9, 14, 20, 28, 38, 50 } do
		for i = 0, 11 do -- towards the middle first, then further and further to both sides
			local a = first + math.ceil(i / 2) * (i % 2 == 0 and 1 or -1) * math.pi / 6
			local off = Vector3.new(math.cos(a), 0, math.sin(a)) * d
			if not workspace:Spherecast(pos, 1.7, off, rp) and clear(pos + off) then return pos + off end
		end
	end
	return nil
end

local function lift()
	if busy or os.clock() < readyAt then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	if hrp.Position.Y > -2 then msg("Only works under water") return end
	busy = true
	ev:FireServer("start")
	char:SetAttribute("AirLift", true)

	local isR15 = char:FindFirstChild("RightUpperArm") ~= nil
	local rSh = motor(char, "RightShoulder", "Right Shoulder")
	local lSh = motor(char, "LeftShoulder", "Left Shoulder")
	local rHip = motor(char, "RightHip", "Right Hip")
	local lHip = motor(char, "LeftHip", "Left Hip")
	local neck = motor(char, "Neck")
	local ARM_UP = isR15 and CFrame.Angles(math.rad(172), 0, math.rad(-6)) or CFrame.Angles(0, 0, math.rad(170))
	local ARM_L = isR15 and CFrame.Angles(math.rad(-12), 0, math.rad(-18)) or CFrame.Angles(0, 0, math.rad(-18))
	local function hipKick(a) return isR15 and CFrame.Angles(a, 0, 0) or CFrame.Angles(0, 0, a) end
	local LOOK_UP = isR15 and CFrame.Angles(math.rad(18), 0, 0) or CFrame.Angles(math.rad(-18), 0, 0)

	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then for _, tr in animator:GetPlayingAnimationTracks() do tr:Stop(0.25) end end

	local att = Instance.new("Attachment") att.Name = "AirLiftAtt" att.Parent = hrp
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = 6e4
	local vel = hrp.AssemblyLinearVelocity
	lv.VectorVelocity = vel
	lv.Parent = hrp
	local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.1 then look = Vector3.new(0, 0, -1) end
	look = look.Unit
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = 4e4
	ao.Responsiveness = 7
	ao.CFrame = hrp.CFrame.Rotation
	ao.Parent = hrp
	hum.AutoRotate = false
	hum:ChangeState(Enum.HumanoidStateType.Physics)

	local cam = workspace.CurrentCamera
	local fov0 = cam.FieldOfView
	local swing, swingV = 0, 0
	local roll, rollV = 0, 0
	local t0 = os.clock()
	local done, breaching, breachT = false, false, 0
	local arm, kick = 0, 0
	local poseConn, conn
	local goal = openWater(char, hrp.Position)
	local rising = false
	local wasAt, wasT = hrp.Position, os.clock()
	local solid = nil -- set when there is no way out: the parts that stop bumping into rock until you are up
	local function letThrough()
		goal, solid = nil, {}
		for _, p in char:GetDescendants() do if p:IsA("BasePart") and p.CanCollide then solid[#solid + 1] = p end end
	end
	if not goal then letThrough() end

	local function cleanup()
		if done then return end
		done = true
		if conn then conn:Disconnect() end
		local relT0 = os.clock()
		local from = arm
		task.spawn(function()
			while os.clock() - relT0 < 0.35 do
				arm = from * (1 - easeOutCubic((os.clock() - relT0) / 0.35))
				RunService.Heartbeat:Wait()
			end
			arm = 0
			if poseConn then poseConn:Disconnect() end
			for _, m in { rSh, lSh, rHip, lHip, neck } do if m and m.Parent then m.Transform = CFrame.new() end end
			for _, p in solid or {} do p.CanCollide = true end
		end)
		lv:Destroy() ao:Destroy() att:Destroy()
		hum.AutoRotate = true
		TweenService:Create(cam, TweenInfo.new(0.6, Enum.EasingStyle.Sine), { FieldOfView = fov0 }):Play()
		char:SetAttribute("AirLift", nil)
		busy = false
		readyAt = os.clock() + COOLDOWN
		ev:FireServer("stop")
	end
	hum.Died:Once(cleanup)

	poseConn = RunService.Stepped:Connect(function()
		local t = os.clock() - t0
		if rSh and rSh.Parent then rSh.Transform = CFrame.new():Lerp(ARM_UP, arm) end
		if lSh and lSh.Parent then lSh.Transform = CFrame.new():Lerp(ARM_L * CFrame.Angles(math.sin(t * 2.2) * 0.15, 0, 0), arm) end
		local k = math.sin(t * (6 + kick * 4)) * (0.12 + kick * 0.35)
		if rHip and rHip.Parent then rHip.Transform = CFrame.new():Lerp(hipKick(k), arm) end
		if lHip and lHip.Parent then lHip.Transform = CFrame.new():Lerp(hipKick(-k), arm) end
		if neck and neck.Parent then neck.Transform = CFrame.new():Lerp(LOOK_UP, arm) end
		if solid then for _, p in solid do p.CanCollide = false end end
	end)

	conn = RunService.Heartbeat:Connect(function(dt)
		if done then return end
		dt = math.min(dt, 1 / 20)
		local t = os.clock() - t0
		local y = hrp.Position.Y
		arm = math.min(1, arm + dt / 0.4)
		local armE = easeOutCubic(arm)
		local target
		if breaching then
			breachT += dt
			target = Vector3.new(0, 26 * (1 - breachT / 0.35), 0)
			vel = vel:Lerp(target, smooth(10, dt))
			if breachT >= 0.3 then cleanup() hum:ChangeState(Enum.HumanoidStateType.Freefall) return end
		elseif t < INFLATE then
			local k = t / INFLATE
			kick = k * 0.4
			target = Vector3.new(0, k * k * 3 + math.sin(t * 5) * 0.5, 0)
			vel = vel:Lerp(target, smooth(2.5, dt))
		elseif goal and not rising and ((goal - hrp.Position) * Vector3.new(1, 0, 1)).Magnitude > 1.5 then
			-- out from under the rock first; the climb starts from zero after that
			local off = (goal - hrp.Position) * Vector3.new(1, 0, 1)
			t0 += dt
			kick = 0.5
			target = off.Unit * math.min(22, 5 + off.Magnitude * 2.5)
			vel = vel:Lerp(target, smooth(4, dt))
		else
			rising = true
			local tl = t - INFLATE
			kick = 0.4 + math.min(0.6, tl * 0.4)
			local vy = math.min(VMAX, V0 + ACCEL * tl)
			local toTop = SURFACE_Y - y
			if toTop < 8 then vy = math.min(vy, 14 + toTop * 3) end
			target = Vector3.new(0, vy, 0)
			if goal then target += (goal - hrp.Position) * Vector3.new(1, 0, 1) * 1.5 end
			vel = vel:Lerp(target, smooth(3.5, dt))
			cam.FieldOfView = fov0 + math.clamp(vel.Y / VMAX, 0, 1) * 8
			if y >= SURFACE_Y then breaching = true ev:FireServer("pop") end
		end
		lv.VectorVelocity = vel
		if os.clock() - wasT > 1.2 then -- hardly moved since the last look: something is in the way
			if t > INFLATE and not breaching and not solid and (hrp.Position - wasAt).Magnitude < 1.5 then letThrough() rising = true end
			wasAt, wasT = hrp.Position, os.clock()
		end
		local accel = (target and target.Y or 0) - vel.Y
		swingV += (-swing * 18 - swingV * 3.2 + accel * 0.05 + math.noise(t * 0.7, 3) * 0.6) * dt
		swing += swingV * dt
		rollV += (-roll * 14 - rollV * 2.6 + math.noise(t * 0.6, 9) * 0.8) * dt
		roll += rollV * dt
		local hang = math.rad(8) * armE
		ao.CFrame = CFrame.lookAt(Vector3.zero, look) * CFrame.Angles(swing * armE - hang * 0.3, 0, roll * armE - hang)
	end)
end

btn.Activated:Connect(lift)
player:GetAttributeChangedSignal("TestAirLift"):Connect(function() readyAt = 0 lift() end) -- admin panel / test hook: use now, no cooldown
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then lift() end
end)

RunService.RenderStepped:Connect(function()
	local left = readyAt - os.clock()
	cool.Size = UDim2.fromScale(1, math.clamp(left / COOLDOWN, 0, 1))
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local under = hrp and hrp.Position.Y < -2
	btn.ImageTransparency = 0
	icon.ImageTransparency = (under or busy) and 0 or 0.45
end)
