-- AirLiftClient: the air cylinder gadget every player carries. Button next to the tool slot, key F.
-- Click underwater -> 2 s while it inflates (you hover) -> it drags you up by your raised right arm,
-- starting at 8 studs/s, +12 studs/s every second, max 55 studs/s -> pops at the surface. 6 s cooldown.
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

-- ===== button (right of the tool slot, bottom centre) =====
local gui = Instance.new("ScreenGui")
gui.Name = "AirLiftUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- hidden during the island-rise intro; appears once the player is in the water with the pick
gui.Enabled = player:GetAttribute("IntroDone") == true
player:GetAttributeChangedSignal("IntroDone"):Connect(function() gui.Enabled = player:GetAttribute("IntroDone") == true end)
local btn = Instance.new("ImageButton")
btn.Name = "AirLiftButton"
btn.AnchorPoint = Vector2.new(0, 1)
btn.Position = UDim2.new(0.5, 66, 1, -20)
btn.Size = UDim2.fromOffset(74, 74)
btn.BackgroundColor3 = C3(28, 70, 82)
btn.AutoButtonColor = true
btn.Image = ""
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
local bs = Instance.new("UIStroke") bs.Thickness = 3 bs.Color = C3(255, 214, 120) bs.Parent = btn
local icon = Instance.new("ImageLabel")
icon.BackgroundTransparency = 1
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Position = UDim2.fromScale(0.5, 0.5)
icon.Size = UDim2.fromScale(1.05, 1.05)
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
Instance.new("UICorner", cool).CornerRadius = UDim.new(1, 0)
local key = Instance.new("TextLabel")
key.AnchorPoint = Vector2.new(1, 0)
key.Position = UDim2.new(1, 4, 0, -4)
key.Size = UDim2.fromOffset(24, 24)
key.BackgroundColor3 = C3(28, 70, 82)
key.Font = Enum.Font.FredokaOne
key.TextSize = 15
key.TextColor3 = C3(255, 255, 255)
key.Text = "F"
key.ZIndex = 4
key.Parent = btn
Instance.new("UICorner", key).CornerRadius = UDim.new(1, 0)
local cap = Instance.new("TextLabel")
cap.AnchorPoint = Vector2.new(0.5, 0)
cap.Position = UDim2.new(0.5, 0, 1, 2)
cap.Size = UDim2.fromOffset(90, 16)
cap.BackgroundTransparency = 1
cap.Font = Enum.Font.FredokaOne
cap.TextSize = 14
cap.TextColor3 = C3(255, 255, 255)
cap.Text = "AIR LIFT"
cap.Parent = btn
local cs = Instance.new("UIStroke") cs.Thickness = 2 cs.Color = C3(28, 70, 82) cs.Parent = cap

-- ===== lift =====
local busy, readyAt = false, 0
local function msg(text)
	cap.Text = text
	task.delay(1.4, function() cap.Text = "AIR LIFT" end)
end

local function lift()
	if busy or os.clock() < readyAt then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	if hrp.Position.Y > -2 then msg("UNDERWATER ONLY") return end
	busy = true
	ev:FireServer("start")
	char:SetAttribute("AirLift", true)

	-- raise the right arm (and keep it up while we're dragged)
	local shoulder = char:FindFirstChild("RightShoulder", true) or char:FindFirstChild("Right Shoulder", true)
	local isR15 = char:FindFirstChild("RightUpperArm") ~= nil
	local armUp = isR15 and CFrame.Angles(math.rad(175), 0, math.rad(-8)) or CFrame.Angles(0, 0, math.rad(172))
	local poseConn = RunService.Stepped:Connect(function()
		if shoulder and shoulder.Parent then shoulder.Transform = armUp end
	end)

	local att = Instance.new("Attachment") att.Name = "AirLiftAtt" att.Parent = hrp
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = hrp
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = math.huge
	ao.Responsiveness = 12
	local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.1 then look = Vector3.new(0, 0, -1) end
	ao.CFrame = CFrame.lookAt(Vector3.zero, look.Unit)
	ao.Parent = hrp
	hum:ChangeState(Enum.HumanoidStateType.Physics)

	local t0 = os.clock()
	local done = false
	local function cleanup()
		if done then return end
		done = true
		poseConn:Disconnect()
		if shoulder and shoulder.Parent then shoulder.Transform = CFrame.new() end
		lv:Destroy() ao:Destroy() att:Destroy()
		char:SetAttribute("AirLift", nil)
		busy = false
		readyAt = os.clock() + COOLDOWN
		ev:FireServer("stop")
	end
	hum.Died:Once(cleanup)
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if done then conn:Disconnect() return end
		local t = os.clock() - t0
		if t < INFLATE then
			-- inflating: hover with a little bob
			lv.VectorVelocity = Vector3.new(0, math.sin(t * 6) * 0.6, 0)
			if hum:GetState() ~= Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.Physics) end
			return
		end
		local v = math.min(VMAX, V0 + ACCEL * (t - INFLATE))
		-- swing a little under the cylinder, like being dragged by one arm
		local sway = math.sin(t * 3) * 0.18
		ao.CFrame = CFrame.lookAt(Vector3.zero, look.Unit) * CFrame.Angles(0, 0, sway)
		lv.VectorVelocity = Vector3.new(0, v, 0)
		if hum:GetState() ~= Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.Physics) end
		if hrp.Position.Y >= SURFACE_Y then
			conn:Disconnect()
			-- breach: a short pop up out of the water, then hand control back
			lv.VectorVelocity = Vector3.new(0, 28, 0)
			task.delay(0.18, function()
				cleanup()
				hum:ChangeState(Enum.HumanoidStateType.Freefall)
			end)
		end
	end)
end

btn.Activated:Connect(lift)
player:GetAttributeChangedSignal("TestAirLift"):Connect(function() readyAt = 0 lift() end) -- admin panel / test hook: use now, no cooldown
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then lift() end
end)

-- cooldown fill + hide while not underwater-able
RunService.RenderStepped:Connect(function()
	local left = readyAt - os.clock()
	cool.Size = UDim2.fromScale(1, math.clamp(left / COOLDOWN, 0, 1))
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local under = hrp and hrp.Position.Y < -2
	btn.ImageTransparency = 0
	icon.ImageTransparency = (under or busy) and 0 or 0.45
end)
