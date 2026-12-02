-- IslandRise: the opening moment on the Welcome Reef.
-- The player is frozen facing the horizon, the island bursts up out of the sea (a 1:5 copy at 1/5 the
-- distance, so it looks like the real island far away), then "BE THE BEST. MINE THE BEST. CREATE THE BEST."
-- pops up (BEST in gold with a moving rainbow glow) and a narrator voice reads it.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local C3 = Color3.fromRGB

local reef = workspace:WaitForChild("WelcomeReef")
local proxySrc = RS:WaitForChild("IslandProxy")
local PLAT = reef:GetPivot().Position
local REAL_ISLAND = Vector3.new(-2, 0, -214)
local DIR = ((REAL_ISLAND - PLAT) * Vector3.new(1, 0, 1)).Unit
local DIST = 260
local RISE_FROM = -32

local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

-- only on the reef (a returning player who spawned elsewhere skips it)
if (hrp.Position - PLAT).Magnitude > 80 then return end

-- island copy, hidden under the sea
local island = proxySrc:Clone()
local target = CFrame.lookAt(PLAT + DIR * DIST, PLAT + DIR * (DIST + 1))
island:PivotTo(target + Vector3.new(0, RISE_FROM, 0))
island.Parent = workspace

-- freeze the player facing the horizon
local stand = CFrame.lookAt(hrp.Position, hrp.Position + DIR)
hrp.CFrame = stand
hrp.Anchored = true
cam.CameraType = Enum.CameraType.Scriptable
local camBase = CFrame.lookAt(hrp.Position - DIR * 16 + Vector3.new(0, 13, 0), PLAT + DIR * DIST + Vector3.new(0, 2, 0))
cam.CFrame = camBase

-- UI root (named IntroGui so other UI, like the tutorial note, stays hidden)
local gui = Instance.new("ScreenGui")
gui.Name = "IntroGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 60
gui.Parent = player:WaitForChild("PlayerGui")
local hud = player.PlayerGui:FindFirstChild("HUD")
local hudReef = player.PlayerGui:FindFirstChild("HUDReef")
for _, h in { hud, hudReef } do if h then h.Enabled = false end end

-- wait until the loading screen has gone
while not player:GetAttribute("LoadingDone") do task.wait(0.1) end
task.wait(0.4)

----------------------------------------------------------------- voice
local function speak(text)
	task.spawn(function()
		local ok = pcall(function()
			local tts = Instance.new("AudioTextToSpeech")
			tts.Text = text
			tts.VoiceId = "2"
			tts.Pitch = -2
			tts.Speed = 0.95
			tts.Volume = 2
			tts.Parent = SoundService
			local out = SoundService:FindFirstChild("IntroVoiceOut") or Instance.new("AudioDeviceOutput")
			out.Name = "IntroVoiceOut"
			out.Parent = SoundService
			local w = Instance.new("Wire")
			w.SourceInstance = tts
			w.TargetInstance = out
			w.Parent = tts
			tts:LoadAsync()
			tts:Play()
			task.delay(6, function() tts:Destroy() end)
		end)
		if not ok then warn("IslandRise: voice unavailable") end
	end)
end

----------------------------------------------------------------- splash + rumble
local function splashRing(radius, n, burst)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.CFrame = target
	holder.Parent = workspace
	for i = 1, n do
		local a = i / n * math.pi * 2
		local at = Instance.new("Attachment")
		at.Position = Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
		at.Parent = holder
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Color = ColorSequence.new(C3(255, 255, 255), C3(200, 240, 245))
		pe.LightEmission = 0.4
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 8), NumberSequenceKeypoint.new(1, 26) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
		pe.Lifetime = NumberRange.new(1.4, 2.4)
		pe.Speed = NumberRange.new(40, 80)
		pe.SpreadAngle = Vector2.new(22, 22)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Acceleration = Vector3.new(0, -45, 0)
		pe.Drag = 0.6
		pe.Rate = 0
		pe.Parent = at
		pe:Emit(burst)
	end
	task.delay(6, function() holder:Destroy() end)
end

local function rumble(vol)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://93281700241946"
	s.Volume = vol
	s.PlaybackSpeed = 0.45
	s.Parent = SoundService
	s:Play()
	task.delay(5, function() s:Destroy() end)
end

----------------------------------------------------------------- the rise
local shake = 0
local shakeConn = RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local off = Vector3.new(math.noise(t * 9, 1) , math.noise(t * 9, 2), 0) * shake
	cam.CFrame = camBase * CFrame.new(off) * CFrame.Angles(0, 0, math.noise(t * 6, 3) * shake * 0.01)
end)

rumble(1.2)
for i = 1, 8 do shake = i * 0.06 task.wait(0.06) end
local riseTime = 3.2
local val = Instance.new("NumberValue")
val.Value = RISE_FROM
val.Changed:Connect(function(v) island:PivotTo(target + Vector3.new(0, v, 0)) end)
TweenService:Create(val, TweenInfo.new(riseTime, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Value = 0 }):Play()
splashRing(70, 22, 6)
task.delay(0.6, function() splashRing(78, 26, 5) end)
task.delay(1.3, function() splashRing(84, 30, 4) shake = 0.9 end)
task.delay(2.2, function() shake = 0.35 end)
task.wait(riseTime)
shake = 0
shakeConn:Disconnect()

-- hand control back (frozen ~4.5 s in total)
hrp.Anchored = false
cam.CameraType = Enum.CameraType.Custom

----------------------------------------------------------------- BE THE BEST
local CORAL_GRAD = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C3(255, 214, 188)),
	ColorSequenceKeypoint.new(0.5, C3(226, 170, 154)),
	ColorSequenceKeypoint.new(1, C3(226, 142, 188)),
})
local GOLD_GRAD = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C3(255, 246, 190)),
	ColorSequenceKeypoint.new(0.45, C3(255, 206, 84)),
	ColorSequenceKeypoint.new(1, C3(224, 140, 36)),
})
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C3(255, 70, 110)),
	ColorSequenceKeypoint.new(0.17, C3(255, 160, 60)),
	ColorSequenceKeypoint.new(0.33, C3(255, 236, 90)),
	ColorSequenceKeypoint.new(0.5, C3(90, 240, 140)),
	ColorSequenceKeypoint.new(0.67, C3(80, 200, 255)),
	ColorSequenceKeypoint.new(0.83, C3(190, 110, 255)),
	ColorSequenceKeypoint.new(1, C3(255, 70, 110)),
})
local TEAL = C3(28, 92, 104)
local SIZE = 78

local holder = Instance.new("Frame")
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.27)
holder.Size = UDim2.fromScale(1, 0.4)
holder.BackgroundTransparency = 1
holder.Parent = gui
local list = Instance.new("UIListLayout")
list.FillDirection = Enum.FillDirection.Vertical
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.VerticalAlignment = Enum.VerticalAlignment.Center
list.Padding = UDim.new(0, 6)
list.Parent = holder

local rainbowGrads = {}
local function label(parent, text, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = SIZE
	t.Text = text
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Size = UDim2.fromOffset(0, 0)
	t.ZIndex = z
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Parent = parent
	return t
end
local function stroke(parent, thick, color, transp)
	local s = Instance.new("UIStroke")
	s.Thickness = thick
	s.Color = color
	s.Transparency = transp or 0
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local lines = {}
local function makeLine(prefix, order)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Size = UDim2.fromOffset(0, 0)
	row.LayoutOrder = order
	row.Parent = holder
	local rl = Instance.new("UIListLayout")
	rl.FillDirection = Enum.FillDirection.Horizontal
	rl.VerticalAlignment = Enum.VerticalAlignment.Center
	rl.Padding = UDim.new(0, 20)
	rl.SortOrder = Enum.SortOrder.LayoutOrder
	rl.Parent = row
	local sc = Instance.new("UIScale")
	sc.Scale = 0.3
	sc.Parent = row

	local pre = label(row, prefix, 3)
	pre.LayoutOrder = 1
	local pg = Instance.new("UIGradient") pg.Rotation = 90 pg.Color = CORAL_GRAD pg.Parent = pre
	stroke(pre, 7, TEAL)

	-- BEST: gold text with a moving rainbow glow behind it
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.AutomaticSize = Enum.AutomaticSize.XY
	box.Size = UDim2.fromOffset(0, 0)
	box.LayoutOrder = 2
	box.Parent = row
	local best = label(box, "BEST.", 5)
	local bg = Instance.new("UIGradient") bg.Rotation = 90 bg.Color = GOLD_GRAD bg.Parent = best
	stroke(best, 6, C3(110, 60, 14))
	for i, cfg in ipairs({ { 26, 0.65 }, { 15, 0.25 } }) do
		local glow = label(box, "BEST.", 5 - i)
		glow.Position = UDim2.fromOffset(0, 0)
		glow.TextTransparency = 1
		local gs = stroke(glow, cfg[1], Color3.new(1, 1, 1), cfg[2])
		local rg = Instance.new("UIGradient") rg.Color = RAINBOW rg.Parent = gs
		table.insert(rainbowGrads, rg)
		glow.Parent = box
		glow.AutomaticSize = Enum.AutomaticSize.None
		glow.Size = UDim2.fromScale(1, 1)
	end
	for _, d in row:GetDescendants() do
		if d:IsA("TextLabel") and d.TextTransparency == 0 then d:SetAttribute("Show", true) d.TextTransparency = 1 end
		if d:IsA("UIStroke") then d:SetAttribute("T", d.Transparency) d.Transparency = 1 end
	end
	table.insert(lines, { row = row, scale = sc })
end
makeLine("BE THE", 1)
makeLine("MINE THE", 2)
makeLine("CREATE THE", 3)

local spin = RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for _, g in rainbowGrads do
		g.Rotation = (t * 120) % 360
		g.Offset = Vector2.new(math.sin(t * 1.7) * 0.3, 0)
	end
end)

local function pop(line)
	TweenService:Create(line.scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	for _, d in line.row:GetDescendants() do
		if d:IsA("TextLabel") and d:GetAttribute("Show") then TweenService:Create(d, TweenInfo.new(0.25), { TextTransparency = 0 }):Play() end
		if d:IsA("UIStroke") then TweenService:Create(d, TweenInfo.new(0.25), { Transparency = d:GetAttribute("T") }):Play() end
	end
end

local words = { "Be the best.", "Mine the best.", "Create the best." }
for i, line in lines do
	pop(line)
	speak(words[i])
	task.wait(1.25)
end
task.wait(2.6)

-- fade out, give the HUD back
local fade = TweenInfo.new(0.8)
for _, d in holder:GetDescendants() do
	if d:IsA("TextLabel") then TweenService:Create(d, fade, { TextTransparency = 1 }):Play() end
	if d:IsA("UIStroke") then TweenService:Create(d, fade, { Transparency = 1 }):Play() end
end
task.wait(0.9)
spin:Disconnect()
for _, h in { hud, hudReef } do if h then h.Enabled = true end end
gui:Destroy()
player:SetAttribute("IntroDone", true)
