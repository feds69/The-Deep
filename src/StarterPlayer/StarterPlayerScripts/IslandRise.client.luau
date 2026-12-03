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
if (hrp.Position - PLAT).Magnitude > 80 then player:SetAttribute("IntroDone", true) return end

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
----------------------------------------------------------------- splash + rumble
local function splashRing(radius, n, burst, power)
	power = power or 1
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
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 10 * power), NumberSequenceKeypoint.new(1, 36 * power) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
		pe.Lifetime = NumberRange.new(1.6, 3.0)
		pe.Speed = NumberRange.new(50 * power, 110 * power)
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
for i = 1, 10 do shake = i * 0.12 task.wait(0.06) end
local riseTime = 3.2
local val = Instance.new("NumberValue")
val.Value = RISE_FROM
val.Changed:Connect(function(v) island:PivotTo(target + Vector3.new(0, v, 0)) end)
TweenService:Create(val, TweenInfo.new(riseTime, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Value = 0 }):Play()
splashRing(66, 28, 10, 1.2)
splashRing(40, 14, 6, 1.9) -- tall water columns
task.delay(0.35, function() splashRing(76, 32, 9, 1.3) shake = 1.6 end)
task.delay(0.8, function() splashRing(86, 36, 8, 1.1) splashRing(30, 10, 6, 2.2) end)
task.delay(1.3, function() splashRing(96, 40, 7, 1.4) shake = 2.3 end)
task.delay(1.9, function() splashRing(110, 44, 6, 1) shake = 1.4 end)
task.delay(2.6, function() shake = 0.7 end)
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
local SIZE = 100 -- Roblox caps TextSize at 100; BIG scales the whole block up
local BIG = 1.4

local holder = Instance.new("Frame")
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.4)
holder.Size = UDim2.new(1, 0, 0, SIZE * 3.3)
holder.BackgroundTransparency = 1
holder.Parent = gui
local list = Instance.new("UIListLayout")
list.FillDirection = Enum.FillDirection.Vertical
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.VerticalAlignment = Enum.VerticalAlignment.Center
list.Padding = UDim.new(0, -6)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = holder
local fit = Instance.new("UIScale")
local vw = cam.ViewportSize.X
fit.Scale = BIG * (vw > 200 and math.clamp(vw / 1700, 0.4, 1) or 1)
fit.Parent = holder

local rainbowGrads = {}
local TextService = game:GetService("TextService")
local function measure(text)
	return TextService:GetTextSize(text, SIZE, Enum.Font.FredokaOne, Vector2.new(4000, 4000))
end
local function label(parent, text, z, w, h)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextSize = SIZE
	t.Text = text
	t.Size = UDim2.fromOffset(w, h)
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

local GAP = 16
local lines = {}
local function makeLine(prefix, order)
	local pw = measure(prefix)
	local bw = measure("BEST.")
	local h = math.max(pw.Y, bw.Y)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(pw.X + GAP + bw.X, h)
	row.LayoutOrder = order
	row.Parent = holder
	local sc = Instance.new("UIScale")
	sc.Scale = 2.3
	sc.Parent = row

	local pre = label(row, prefix, 3, pw.X, h)
	local pg = Instance.new("UIGradient") pg.Rotation = 90 pg.Color = CORAL_GRAD pg.Parent = pre
	stroke(pre, 10, TEAL)

	-- BEST: gold text with a moving rainbow glow behind it (all three labels share the exact same box)
	local x = pw.X + GAP
	for i, cfg in ipairs({ { 24, 0.55 }, { 13, 0.15 } }) do
		local glow = label(row, "BEST.", 5 - i, bw.X, h)
		glow.Position = UDim2.fromOffset(x, 0)
		glow.TextTransparency = 1
		local gs = stroke(glow, cfg[1], Color3.new(1, 1, 1), cfg[2])
		local rg = Instance.new("UIGradient") rg.Color = RAINBOW rg.Parent = gs
		table.insert(rainbowGrads, rg)
	end
	local best = label(row, "BEST.", 5, bw.X, h)
	best.Position = UDim2.fromOffset(x, 0)
	local bg = Instance.new("UIGradient") bg.Rotation = 90 bg.Color = GOLD_GRAD bg.Parent = best
	stroke(best, 9, C3(110, 60, 14))

	for _, d in row:GetDescendants() do
		if d:IsA("TextLabel") and d.TextTransparency == 0 then d:SetAttribute("Show", true) d.TextTransparency = 1 end
		if d:IsA("UIStroke") then d:SetAttribute("T", d.Transparency) d.Transparency = 1 end
	end
	table.insert(lines, { row = row, scale = sc, h = h })
end
makeLine("MINE THE", 1)
makeLine("CREATE THE", 2)
makeLine("BE THE", 3)

local spin = RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for _, g in rainbowGrads do
		g.Rotation = (t * 120) % 360
		g.Offset = Vector2.new(math.sin(t * 1.7) * 0.3, 0)
	end
end)

-- slam: white flash + camera jolt when a line lands
local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.new(1, 1, 1)
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 1
flash.Parent = gui
function slam()
	flash.BackgroundTransparency = 0.55
	TweenService:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
	local t0 = os.clock()
	local c
	c = RunService.RenderStepped:Connect(function()
		local k = 1 - (os.clock() - t0) / 0.3
		if k <= 0 then c:Disconnect() return end
		local cf = cam.CFrame
		cam.CFrame = cf * CFrame.new(math.noise(os.clock() * 40, 7) * k * 1.2, math.noise(os.clock() * 40, 8) * k * 1.2, 0)
	end)
end

local function pop(line)
	TweenService:Create(line.scale, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 1 }):Play()
	task.delay(0.3, function() slam() end)
	for _, d in line.row:GetDescendants() do
		if d:IsA("TextLabel") and d:GetAttribute("Show") then TweenService:Create(d, TweenInfo.new(0.25), { TextTransparency = 0 }):Play() end
		if d:IsA("UIStroke") then TweenService:Create(d, TweenInfo.new(0.25), { Transparency = d:GetAttribute("T") }):Play() end
	end
end

for i, line in lines do
	pop(line)
	task.wait(i < #lines and 1.4 or 0.32)
end
-- hold the words for 2 s, then the PLAY button pops up; the game starts when it's pressed
task.wait(2)
local playDone = Instance.new("BindableEvent")
do
	local holderBtn = Instance.new("Frame")
	holderBtn.BackgroundTransparency = 1
	holderBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	holderBtn.Position = UDim2.fromScale(0.5, 0.83)
	holderBtn.Size = UDim2.fromOffset(300, 96)
	holderBtn.ZIndex = 20
	holderBtn.Parent = gui
	local psc = Instance.new("UIScale") psc.Scale = 0 psc.Parent = holderBtn
	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.fromScale(1, 1) shadow.Position = UDim2.fromOffset(0, 8)
	shadow.BackgroundColor3 = C3(10, 90, 110) shadow.ZIndex = 20 shadow.Parent = holderBtn
	Instance.new("UICorner", shadow).CornerRadius = UDim.new(1, 0)
	local btn = Instance.new("TextButton")
	btn.Name = "PlayButton"
	btn.Size = UDim2.fromScale(1, 1)
	btn.BackgroundColor3 = Color3.new(1, 1, 1)
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = 21
	btn.Parent = holderBtn
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	local bgg = Instance.new("UIGradient") bgg.Rotation = 90 bgg.Color = CORAL_GRAD bgg.Parent = btn
	stroke(btn, 6, TEAL)
	local txt = Instance.new("TextLabel")
	txt.BackgroundTransparency = 1 txt.Size = UDim2.fromScale(1, 1) txt.ZIndex = 22
	txt.Font = Enum.Font.FredokaOne txt.TextScaled = true txt.Text = "PLAY" txt.TextColor3 = Color3.new(1, 1, 1)
	txt.Parent = btn
	local tp = Instance.new("UIPadding") tp.PaddingTop = UDim.new(0.16, 0) tp.PaddingBottom = UDim.new(0.16, 0) tp.Parent = txt
	stroke(txt, 5, TEAL)
	TweenService:Create(psc, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local pulse = RunService.RenderStepped:Connect(function()
		if psc.Scale > 0.98 then psc.Scale = 1 + math.sin(os.clock() * 4) * 0.04 end
	end)
	local pressed = false
	local function go()
		if pressed then return end
		pressed = true
		pulse:Disconnect()
		TweenService:Create(psc, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
		playDone:Fire()
	end
	btn.Activated:Connect(go)
	player:GetAttributeChangedSignal("TestPlay"):Connect(go) -- Studio test hook
end
playDone.Event:Wait()
spin:Disconnect()
cam.CameraType = Enum.CameraType.Custom
local hum0 = player.Character and player.Character:FindFirstChildOfClass("Humanoid") if hum0 then cam.CameraSubject = hum0 end
RS:WaitForChild("IntroFinished"):FireServer()
flash.BackgroundTransparency = 0.2
holder.Visible = false
island:Destroy()
for _, h in { hud, hudReef } do if h then h.Enabled = true end end
TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
task.delay(0.35, function() gui:Destroy() end)
player:SetAttribute("IntroDone", true)
