-- IslandRise: the opening film. Five shots on one clock, so every moment is easy to move:
--   A calm      the empty sea at sunrise
--   B below     looking straight down: a glow spreads and a dark island shape climbs towards the surface
--   C breach    low on the water: the island breaks through and surges up
--   D pouring   sliding past the shore while the sea runs off it, until spray fills the screen
--   E reveal    flying around the real island in daylight, title and Play
-- The rising island is the 1:5 copy (RS.IslandProxy); behind the white spray we cut to the real one.
-- Play dives the camera into the sea (first time) or down to the beach (returning players).
-- Studio testing: set the player attribute IntroHold to a number to freeze the film at that second; TestPlay presses Play.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local U = require(RS:WaitForChild("DeepUI"))
local K = require(RS:WaitForChild("ReefKit"))
local A = require(RS:WaitForChild("UIAssets"))
local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local new, tw = U.new, U.tw
local V3, C3 = Vector3.new, Color3.fromRGB

local reef = workspace:WaitForChild("WelcomeReef")
local proxySrc = RS:WaitForChild("IslandProxy")
local PLAT = reef:GetPivot().Position
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
char:WaitForChild("Humanoid")
-- only on the reef (a player who spawned somewhere else skips the film)
if (hrp.Position - PLAT).Magnitude > 80 then player:SetAttribute("IntroDone", true) return end

local CUT_B, CUT_C, CUT_D, CUT_E = 4, 8.2, 12.6, 15.6
local DEEP = -30 -- where the island starts, out of sight

----------------------------------------------------------------- the island copy
local C = V3(PLAT.X + 260, 0, PLAT.Z)
local target = CFrame.lookAt(C, C + V3(1, 0, 0))
local island = proxySrc:Clone()
for _, d in island:GetDescendants() do
	if d:IsA("BasePart") then
		if math.max(d.Size.X, d.Size.Y, d.Size.Z) < 0.35 then d:Destroy() else d.CanCollide = false d.CanQuery = false d.CanTouch = false d.Anchored = true end
	end
end
island:PivotTo(target)
local parts, homes = {}, {}
for _, d in island:GetDescendants() do if d:IsA("BasePart") then parts[#parts + 1] = d homes[#homes + 1] = d.CFrame end end
local frames, lastY = table.create(#parts), nil
local function setIsland(y)
	if lastY and math.abs(y - lastY) < 0.01 then return end
	lastY = y
	local off = V3(0, y, 0)
	for i, h in homes do frames[i] = h + off end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end
setIsland(DEEP)
island.Parent = workspace

hrp.Anchored = true
cam.CameraType = Enum.CameraType.Scriptable

----------------------------------------------------------------- screen: film bars, spray, title
local gui = new("ScreenGui", player:WaitForChild("PlayerGui"), { Name = "IntroGui", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 60 })
local pg = player.PlayerGui
for _, n in { "HUD", "HUDReef" } do local h = pg:FindFirstChild(n) if h then h.Enabled = false end end
local black = new("Frame", gui, { BackgroundColor3 = C3(4, 14, 22), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 50 })
local spray = new("Frame", gui, { BackgroundColor3 = C3(240, 250, 252), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 })
local barT = new("Frame", gui, { BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Size = UDim2.fromScale(1, 0.11), ZIndex = 10 })
local barB = new("Frame", gui, { BackgroundColor3 = Color3.new(), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.11), ZIndex = 10 })
local ui = new("Frame", gui, { Name = "Titles", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20 })
local uk = new("UIScale", ui)
local function fit() local v = cam.ViewportSize local k = math.clamp(math.min(v.X / 1600, v.Y / 790), 0.42, 1.4) uk.Scale = k ui.Size = UDim2.fromScale(1 / k, 1 / k) end
fit()
cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

-- the name: each letter is white above a waterline and sea below it, and the line rocks like a swell
local shade = K.box(ui, K.INK, 0, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.2), BackgroundTransparency = 1, ZIndex = 20 })
K.fade(shade, 1, 0.6)
local WORD, BIG, GAP = "THE DEEP", 1.95, 6
local widths, total = {}, 0
local TextService = game:GetService("TextService")
for i = 1, #WORD do
	local ch = WORD:sub(i, i)
	local w = 62
	if ch ~= " " then
		local p = new("GetTextBoundsParams", nil, { Text = ch, Font = K.H, Size = 100, Width = 1000 })
		local ok, b = pcall(function() return TextService:GetTextBoundsAsync(p) end)
		w = (ok and b.X or 72) * BIG + GAP
	end
	widths[i] = w total += w
end
local SEA = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(255, 255, 255)), ColorSequenceKeypoint.new(0.5, C3(226, 248, 252)), ColorSequenceKeypoint.new(0.508, C3(120, 240, 240)), ColorSequenceKeypoint.new(0.52, C3(40, 188, 214)), ColorSequenceKeypoint.new(0.72, C3(18, 98, 170)), ColorSequenceKeypoint.new(1, C3(14, 56, 118)) })
local letters = {}
do
	local x = -total / 2
	for i = 1, #WORD do
		local ch = WORD:sub(i, i)
		if ch ~= " " then
			local h = new("Frame", ui, { Name = "Letter", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(110, 120), ZIndex = 21 })
			local sc = new("UIScale", h, { Scale = BIG }) -- text size stops at 100, so scale the rest
			local function glyph(y, c, z, th)
				local l = new("TextLabel", h, { BackgroundTransparency = 1, Text = ch, TextSize = 100, FontFace = K.H, TextColor3 = c, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, y), TextTransparency = 1, ZIndex = z })
				return l, new("UIStroke", l, { Color = K.INK, Thickness = th, Transparency = 1, LineJoinMode = Enum.LineJoinMode.Round })
			end
			local d, ds = glyph(5, K.INK, 21, 3)
			local l, ls = glyph(0, K.WHITE, 22, 3)
			local g = new("UIGradient", l, { Rotation = 90, Color = SEA })
			letters[#letters + 1] = { h = h, sc = sc, all = { l, d }, strokes = { ls, ds }, g = g, x = x + widths[i] / 2, n = #letters }
		end
		x += widths[i]
	end
end
local tag = K.text(ui, "Mine the best. Create the best. Be the best.", 25, K.WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.37), Size = UDim2.fromOffset(900, 40), TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, ZIndex = 23 })
local tagS = tag:FindFirstChildOfClass("UIStroke") tagS.Transparency = 1

----------------------------------------------------------------- sound
local sounds = {}
local function sound(id, vol, speed)
	local s = new("Sound", SoundService, { Name = "IntroSound", SoundId = "rbxassetid://" .. id, Volume = vol, PlaybackSpeed = speed or 1 })
	sounds[#sounds + 1] = s
	return s
end
local swell = sound(9039690945, 0.9)
local quake = sound(9114223352, 0)
local geyser = sound(9120558177, 1.1)
local burst = sound(9120589560, 1.4, 0.9)
local theme = sound(1845360774, 0)
local dive = sound(9120589380, 1)

----------------------------------------------------------------- light: sunrise first, the game's own daylight for the reveal
local dayClock, dayExp = Lighting.ClockTime, Lighting.ExposureCompensation
local sky = Lighting:FindFirstChildOfClass("Sky")
local daySun = sky and sky.SunAngularSize
if sky then sky.SunAngularSize = 6 end -- a smaller sun while the film is on
local grade = new("ColorCorrectionEffect", Lighting, { Name = "IntroGrade" })
local dof = new("DepthOfFieldEffect", Lighting, { Name = "IntroDOF", FarIntensity = 0, NearIntensity = 0, FocusDistance = 60, InFocusRadius = 60 })

----------------------------------------------------------------- water effects
local fx = new("Folder", workspace, { Name = "IntroFX" })
local function anchor(cf, size) return new("Part", fx, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size or Vector3.one, CFrame = cf }) end
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local function NS(...) local t = {} for _, k in { ... } do t[#t + 1] = NumberSequenceKeypoint.new(k[1], k[2]) end return NumberSequence.new(t) end
local function emitter(parent, p)
	local e = Instance.new("ParticleEmitter")
	e.Texture = SMOKE e.Rate = 0 e.LightEmission = 0.35 e.LightInfluence = 0.8 e.Color = ColorSequence.new(C3(255, 255, 255), C3(214, 240, 246))
	e.Rotation = NumberRange.new(0, 360) e.RotSpeed = NumberRange.new(-25, 25)
	for k, v in p do e[k] = v end
	e.Parent = parent
	return e
end
-- soft glow + rings lying on the water, seen from above in shot B
local sheet = anchor(CFrame.new(C + V3(0, 0.9, 0)), V3(240, 0.2, 240))
local sg = new("SurfaceGui", sheet, { Face = Enum.NormalId.Top, LightInfluence = 0, Brightness = 1.6, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1000, 1000) })
local function flat(which, color) local r = A.Rect[which] return new("ImageLabel", sg, { BackgroundTransparency = 1, Image = A.UI, ImageRectOffset = r[1], ImageRectSize = r[2], ImageColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageTransparency = 1 }) end
local glowA, glowB = flat("glow", C3(120, 255, 240)), flat("glow", C3(255, 226, 160))
local rings = {} for i = 1, 4 do rings[i] = flat("ring", C3(235, 255, 255)) end
-- sea boiling
local boil = {}
for i = 1, 26 do
	local r, a = math.sqrt(math.random()) * 58, math.random() * math.pi * 2
	boil[i] = emitter(anchor(CFrame.new(C + V3(math.cos(a) * r, 0.3, math.sin(a) * r))), { Size = NS({ 0, 0.6 }, { 0.4, 4 }, { 1, 6 }), Transparency = NS({ 0, 0.5 }, { 0.5, 0.65 }, { 1, 1 }), Lifetime = NumberRange.new(0.7, 1.3), Speed = NumberRange.new(1, 5), SpreadAngle = Vector2.new(50, 50), Acceleration = V3(0, -6, 0) })
end
-- the coast: jets when it breaks through, then water running off the edge, then mist
local jets, falls, mist = {}, {}, {}
for i = 1, 44 do
	local a = i / 44 * math.pi * 2
	local r = 62 + math.noise(i * 0.7, 3) * 14
	local base = C + V3(math.cos(a) * r, 0, math.sin(a) * r)
	local out = CFrame.lookAt(base, base + V3(math.cos(a), 0, math.sin(a)))
	jets[i] = emitter(anchor(out), { Size = NS({ 0, 4 }, { 0.3, 11 }, { 1, 19 }), Transparency = NS({ 0, 0.05 }, { 0.55, 0.35 }, { 1, 1 }), Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(24, 62), SpreadAngle = Vector2.new(16, 16), Acceleration = V3(0, -34, 0), Drag = 0.5 })
	local f = anchor(out + V3(0, 1, 0), V3(9, 0.4, 2))
	falls[i] = { p = f, cf = out, e = emitter(f, { EmissionDirection = Enum.NormalId.Front, Shape = Enum.ParticleEmitterShape.Box, Size = NS({ 0, 0.7 }, { 0.5, 1.7 }, { 1, 2.6 }), Transparency = NS({ 0, 0.15 }, { 0.6, 0.4 }, { 1, 1 }), Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(12, 12), Acceleration = V3(0, -26, 0), Squash = NumberSequence.new(1.1) }) }
	if i % 3 == 0 then mist[#mist + 1] = emitter(anchor(CFrame.new(base + V3(0, 1, 0))), { Size = NS({ 0, 9 }, { 1, 26 }), Transparency = NS({ 0, 1 }, { 0.25, 0.94 }, { 1, 1 }), Lifetime = NumberRange.new(2.5, 4), Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(80, 80) }) end
end
local columns = {}
for i = 1, 9 do
	local a, r = i * 2.4, 12 + i * 5
	columns[i] = emitter(anchor(CFrame.new(C + V3(math.cos(a) * r, 0, math.sin(a) * r))), { Size = NS({ 0, 5 }, { 1, 24 }), Transparency = NS({ 0, 0 }, { 0.6, 0.3 }, { 1, 1 }), Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(70, 105), SpreadAngle = Vector2.new(7, 7), Acceleration = V3(0, -58, 0), Drag = 0.4 })
end
local function rate(list, r) for _, e in list do (typeof(e) == "table" and e.e or e).Rate = r end end
local function emit(list, n) for _, e in list do (typeof(e) == "table" and e.e or e):Emit(n) end end

----------------------------------------------------------------- signs and tags stay out of the film
local hidden = {}
local function clean(on)
	if on then
		for _, d in workspace:GetDescendants() do if d:IsA("BillboardGui") and d.Enabled then hidden[#hidden + 1] = d d.Enabled = false end end
	else
		for _, d in hidden do if d.Parent then d.Enabled = true end end
		table.clear(hidden)
	end
	local mh = workspace:FindFirstChild("Ocean") and workspace.Ocean:FindFirstChild("MineHere")
	if mh then for _, d in mh:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 1 or 0 end end end
end

----------------------------------------------------------------- the clock
local function lerp(a, b, t) return a + (b - a) * t end
local function sat(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = sat(x) return x * x * (3 - 2 * x) end
local function span(t, a, b) return sat((t - a) / (b - a)) end
local function look(p, q, roll) return CFrame.lookAt(p, q) * CFrame.Angles(0, 0, roll or 0) end

local function islandY(t)
	if t < CUT_B then return DEEP end
	if t < CUT_C then return lerp(DEEP, -14.5, smooth(span(t, CUT_B, CUT_C + 0.6))) end
	local u = t - CUT_C
	if u < 1.1 then return lerp(-14.5, -9.5, smooth(u / 1.1)) end -- the tips push through first
	local k = span(u, 1.1, 3.6)
	local e = 1 - (1 - k) ^ 3.2
	return lerp(-9.5, 0, e) + math.sin(k * math.pi) * 0.9 -- then it surges, rides a little high, and settles
end
local function shakeAt(t)
	if t < CUT_B + 0.5 then return 0 end
	if t < CUT_C then return lerp(0.05, 0.5, span(t, CUT_B + 0.5, CUT_C)) end
	local u = t - CUT_C
	if u < 1.1 then return 0.35 end
	if u < 2.2 then return 1.15 end
	return math.max(0, 1.15 - (u - 2.2) * 0.45)
end
local Q = V3(0, 0, -90) -- middle of the real island
local TA0, TA1, TR0, TR1, TH0, TH1, TL0, TL1 = 40, 62, 300, 372, 20, 40, 30, 62 -- title shot: angle, distance, height, aim
local function camera(t)
	if t < CUT_B then
		local u = smooth(t / CUT_B) * 0.6 + t / CUT_B * 0.4
		return look(C + V3(lerp(-205, -140, u), lerp(2.6, 5.5, u), lerp(86, 52, u)), C + V3(120, lerp(9, 6, u), -10), math.rad(lerp(1.4, 0, u))), lerp(48, 54, u)
	elseif t < CUT_C then
		local u = smooth(span(t, CUT_B, CUT_C))
		return look(C + V3(lerp(-46, -30, u), lerp(128, 92, u), lerp(10, -6, u)), C + V3(lerp(-6, 0, u), 0, 0), math.rad(lerp(-5, 4, u))), 58
	elseif t < CUT_D then
		local u = span(t, CUT_C, CUT_D)
		local e = 1 - (1 - u) ^ 2
		return look(C + V3(lerp(-116, -150, e), lerp(2.4, 13, e), lerp(38, 62, e)), C + V3(0, lerp(3, 7, e), lerp(0, 4, e)), math.rad(lerp(-1.5, 0, e))), lerp(46, 52, e)
	elseif t < CUT_E then
		local u = smooth(span(t, CUT_D, CUT_E + 0.4))
		local a = math.rad(lerp(196, 164, u))
		return look(C + V3(math.cos(a) * lerp(108, 92, u), lerp(9, 6.5, u), math.sin(a) * lerp(108, 92, u)), C + V3(math.cos(a) * 20, 5.5, math.sin(a) * 20 + lerp(10, -4, u)), 0), 50
	end
	-- low over the water, so the sea runs to the skyline and the island stands up against the sky
	local u = t - CUT_E
	local e = 1 - (1 - sat(u / 7)) ^ 3
	local a = math.rad(lerp(TA0, TA1, e) + u * 0.25)
	local r, h = lerp(TR0, TR1, e), lerp(TH0, TH1, e)
	return look(Q + V3(math.cos(a) * r, h, math.sin(a) * r), Q + V3(0, lerp(TL0, TL1, e), 0)), lerp(56, 60, e)
end

local cues, fired = {}, {}
local function cue(t, fn) cues[#cues + 1] = { t, fn } end
local function fade(s, v, d) tw(s, d, { Volume = v }, Enum.EasingStyle.Sine) end
cue(0.1, function() tw(black, 1.8, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end)
cue(CUT_B - 1.2, function() swell:Play() end)
cue(CUT_B, function() quake:Play() fade(quake, 0.9, 3.5) rate(boil, 5) end)
cue(CUT_B + 2.2, function() rate(boil, 22) end)
cue(CUT_C, function() rate(boil, 34) rate(mist, 1.5) end)
cue(CUT_C + 0.75, function() geyser:Play() end)
cue(CUT_C + 1.05, function() burst:Play() emit(jets, 7) emit(columns, 12) rate(falls, 26) rate(mist, 2.5) end)
cue(CUT_C + 1.45, function() emit(jets, 8) emit(columns, 7) end)
cue(CUT_C + 1.95, function() emit(jets, 7) rate(boil, 0) end)
cue(CUT_C + 2.6, function() emit(jets, 4) end)
cue(CUT_D, function() fade(quake, 0.25, 2) end)
cue(CUT_E - 1, function() rate(falls, 12) theme:Play() fade(theme, 0.75, 1.4) end)
cue(CUT_E - 0.45, function() tw(spray, 0.42, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end)

local inReveal = false
local skipB, playB
local function reveal()
	if inReveal then return end
	inReveal = true
	fx:Destroy() island:Destroy()
	if sky then sky.SunAngularSize = daySun end
	clean(true)
	fade(quake, 0, 1.5)
	if not theme.IsPlaying then theme:Play() fade(theme, 0.75, 1) end
	black.BackgroundTransparency = 1
	spray.BackgroundTransparency = 0
	tw(spray, 1.5, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
	tw(shade, 2.4, { BackgroundTransparency = 0 }, Enum.EasingStyle.Sine)
	for _, b in { barT, barB } do tw(b, 2.4, { Size = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) end
	if skipB then skipB:Destroy() skipB = nil end
end

local clock0 = os.clock()
local pressed = false
local override -- camera while diving
local function now() return player:GetAttribute("IntroHold") or (os.clock() - clock0) end
local function draw()
	local t = now()
	for i, c in cues do if not fired[i] and t >= c[1] and not inReveal then fired[i] = true c[2]() end end
	if t >= CUT_E then reveal() end
	if not inReveal then
		local y = islandY(t)
		setIsland(y)
		for _, f in falls do f.p.CFrame = f.cf + V3(0, y + 1.1, 0) end
		if t >= CUT_B and t < CUT_C + 0.4 then
			local u = span(t, CUT_B + 0.3, CUT_C)
			local s = lerp(0.12, 0.95, smooth(u)) * (1 + math.sin(t * 5) * 0.03)
			glowA.Size = UDim2.fromScale(s, s) glowA.ImageTransparency = 1 - 0.75 * smooth(u * 2.2)
			glowB.Size = UDim2.fromScale(s * 0.5, s * 0.5) glowB.ImageTransparency = 1 - 0.7 * smooth((u - 0.35) * 2)
			for i, r in rings do local k = (t * 0.55 + i / 4) % 1 r.Size = UDim2.fromScale(k * 1.05, k * 1.05) r.ImageTransparency = 1 - 0.45 * (1 - k) * smooth(u * 3) end
		else
			glowA.ImageTransparency = 1 glowB.ImageTransparency = 1 for _, r in rings do r.ImageTransparency = 1 end
		end
		Lighting.ClockTime = lerp(6.35, 6.75, span(t, 0, CUT_E))
		local dark = t >= CUT_B and t < CUT_C
		grade.Saturation = dark and -0.1 or 0.05 grade.Contrast = 0.12 grade.Brightness = dark and -0.03 or 0.01 grade.TintColor = dark and C3(206, 232, 255) or C3(255, 240, 226)
	else
		Lighting.ClockTime = dayClock
		grade.Saturation = 0.1 grade.Contrast = 0.06 grade.Brightness = 0 grade.TintColor = C3(255, 250, 240)
		local u = t - CUT_E
		if not pressed then
			for _, l in letters do
				local k = smooth((u - 1.2 - l.n * 0.08) / 0.8)
				l.h.Position = UDim2.new(0.5, l.x, 0.235, lerp(46, 0, k) + math.sin(t * 1.3 + l.n * 0.9) * 2.5 * k)
				for _, x in l.all do x.TextTransparency = 1 - k end
				for _, x in l.strokes do x.Transparency = 1 - k end
				l.g.Rotation = 90 + math.sin(t * 1.1 + l.n * 1.7) * 5
				l.g.Offset = Vector2.new(0, math.sin(t * 0.9 + l.n * 0.8) * 0.02)
			end
			local k = smooth((u - 2.6) / 0.8)
			tag.TextTransparency = 1 - k tagS.Transparency = 1 - k * 0.92
		end
	end
	local cf, fov
	if override then cf, fov = override() else cf, fov = camera(t) end
	local s = not inReveal and shakeAt(t) or 0
	if s > 0 then
		local q = os.clock() * 11
		cf *= CFrame.new(math.noise(q, 1) * s, math.noise(q, 2) * s, 0) * CFrame.Angles(math.noise(q, 4) * s * 0.012, 0, math.noise(q, 3) * s * 0.022)
	end
	cam.CFrame = cf cam.FieldOfView = fov
end

----------------------------------------------------------------- go
-- hold on the first frame until the loading screen has gone
cam.CFrame, cam.FieldOfView = camera(0)
while not player:GetAttribute("LoadingDone") do task.wait(0.05) end
clock0 = os.clock()
RunService:BindToRenderStep("IntroFilm", Enum.RenderPriority.Camera.Value + 1, draw)
task.delay(1.6, function()
	if inReveal then return end
	skipB = K.button(ui, "Skip", K.HEAD.slate[1], { Name = "Skip", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -40, 0.89, -22), Size = UDim2.fromOffset(120, 52), ZIndex = 22 }, function()
		clock0 = os.clock() - CUT_E
		reveal()
	end)
end)

local playEv = Instance.new("BindableEvent")
while now() < CUT_E + 3.2 do task.wait(0.05) end
do
	local b = K.button(ui, "PLAY", K.HEAD.coral[1], { Name = "PlayButton", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 1.12), Size = UDim2.fromOffset(300, 88), ZIndex = 24 }, function() playEv:Fire() end, 38)
	playB = b
	tw(b, 0.7, { Position = UDim2.fromScale(0.5, 0.84) }, Enum.EasingStyle.Back)
	player:GetAttributeChangedSignal("TestPlay"):Connect(function() playEv:Fire() end) -- Studio test hook
	UIS.InputBegan:Connect(function(i) if b.Parent and (i.KeyCode == Enum.KeyCode.Return or i.KeyCode == Enum.KeyCode.ButtonA) then playEv:Fire() end end)
end
playEv.Event:Wait()
pressed = true

-- Play: titles go, the camera swoops down and into the game
for _, l in letters do for _, x in l.all do tw(x, 0.3, { TextTransparency = 1 }) end for _, x in l.strokes do tw(x, 0.3, { Transparency = 1 }) end end
tw(tag, 0.3, { TextTransparency = 1 }) tw(tagS, 0.3, { Transparency = 1 }) tw(shade, 0.4, { BackgroundTransparency = 1 })
tw(playB, 0.35, { Position = UDim2.fromScale(0.5, 1.15) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
fade(theme, 0, 2.2)
local from = cam.CFrame
local back = player:GetAttribute("TutorialDone") == true
local landing = workspace:FindFirstChild("Island") and workspace.Island:FindFirstChild("SpawnLocation")
local goal = back and landing and CFrame.lookAt(landing.Position + V3(0, 10, -13), landing.Position + V3(0, 6, 12)) or CFrame.lookAt(V3(0, -9, 236), V3(0, -60, 246))
local t0, LEN, splashed = os.clock(), back and 1.9 or 1.7, false
override = function()
	local u = sat((os.clock() - t0) / LEN)
	local e = u * u * (3 - 2 * u)
	local p = from.Position:Lerp(goal.Position, e) + V3(0, math.sin(u * math.pi) * 14, 0)
	local cf = CFrame.new(p) * from.Rotation:Lerp(goal.Rotation, smooth(u * 1.25))
	if not back and not splashed and p.Y < 5 then splashed = true dive:Play() end
	return cf, lerp(64, back and 70 or 86, math.sin(u * math.pi * 0.5))
end
task.wait(LEN - 0.4)
tw(spray, 0.35, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
task.wait(0.42)
hrp.Anchored = false
RS:WaitForChild("IntroFinished"):FireServer()
RunService:UnbindFromRenderStep("IntroFilm")
clean(false)
grade:Destroy() dof:Destroy()
Lighting.ClockTime = dayClock Lighting.ExposureCompensation = dayExp
cam.FieldOfView = 70
cam.CameraType = Enum.CameraType.Custom
local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if hum then cam.CameraSubject = hum end
barT.Visible = false barB.Visible = false ui.Visible = false
for _, n in { "HUD", "HUDReef" } do local h = pg:FindFirstChild(n) if h then h.Enabled = true end end
task.wait(0.15)
tw(spray, 0.6, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
player:SetAttribute("IntroDone", true)
task.delay(0.65, function() gui:Destroy() end)
task.delay(2.5, function() for _, s in sounds do s:Destroy() end end)
