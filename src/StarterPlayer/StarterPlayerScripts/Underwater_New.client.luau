-- Underwater look. Everything follows the depth of the camera: colour, light and how far you can see.
--   The Shallows are a bright lagoon; every zone below is darker and bluer, so the corals' own light does more and more of the work.
--   Roblox hides normal fog while an Atmosphere exists, so the Atmosphere is taken out under water and put back on the way up.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local player = game:GetService("Players").LocalPlayer
local Terrain = workspace.Terrain
local C = Color3.fromRGB

-- depth: tint, saturation, contrast, exposure | fog colour, start, end | sun, sky light, ambient, outdoor ambient
local LOOK = {
	{at = 0, tint = C(232, 252, 255), sat = 0.28, con = 0.13, exp = 0.05, fog = C(92, 214, 232), from = 2, to = 150, sun = 3, sky = 0.8, amb = C(60, 96, 116), out = C(116, 164, 188)},
	{at = 25, tint = C(226, 250, 255), sat = 0.3, con = 0.15, exp = 0.05, fog = C(40, 174, 214), from = 2, to = 130, sun = 3, sky = 0.7, amb = C(54, 90, 114), out = C(100, 150, 180)},
	{at = 60, tint = C(208, 236, 255), sat = 0.2, con = 0.12, exp = 0.04, fog = C(30, 118, 178), from = 4, to = 165, sun = 1.7, sky = 0.7, amb = C(68, 92, 122), out = C(110, 146, 184)},
	{at = 110, tint = C(204, 224, 255), sat = 0.1, con = 0.1, exp = 0.16, fog = C(18, 58, 118), from = 2, to = 145, sun = 1.6, sky = 0.7, amb = C(66, 88, 132), out = C(116, 146, 198)},
	{at = 170, tint = C(216, 214, 255), sat = 0.1, con = 0.1, exp = 0.2, fog = C(32, 26, 94), from = 0, to = 130, sun = 1.2, sky = 0.6, amb = C(70, 66, 130), out = C(116, 112, 186)},
	{at = 240, tint = C(218, 206, 246), sat = 0.12, con = 0.14, exp = -0.25, fog = C(16, 10, 40), from = 0, to = 120, sun = 0.5, sky = 0.32, amb = C(46, 36, 78), out = C(70, 58, 104)},
}
local function mix(a, b, t) return typeof(a) == "Color3" and a:Lerp(b, t) or a + (b - a) * t end
local function look(depth)
	for i = 1, #LOOK - 1 do
		local a, b = LOOK[i], LOOK[i + 1]
		if depth <= b.at then
			local t, r = math.max(0, (depth - a.at) / (b.at - a.at)), {}
			for k, v in a do r[k] = mix(v, b[k], t) end
			return r
		end
	end
	return LOOK[#LOOK]
end

local cc = Instance.new("ColorCorrectionEffect") cc.Name = "UnderwaterCC" cc.Enabled = false cc.Parent = Lighting
local dof = Instance.new("DepthOfFieldEffect") dof.Name = "UnderwaterDOF" dof.Enabled = false dof.NearIntensity = 0 dof.FocusDistance = 18 dof.InFocusRadius = 44 dof.Parent = Lighting
local bloom = Instance.new("BloomEffect") bloom.Name = "UnderwaterBloom" bloom.Enabled = false bloom.Intensity = 0.5 bloom.Size = 26 bloom.Threshold = 1.7 bloom.Parent = Lighting
local amb = Instance.new("Sound") amb.Name = "UnderwaterAmbience" amb.SoundId = "rbxassetid://9112889917" amb.Looped = true amb.Volume = 0 amb.Parent = SoundService amb:Play()

-- drifting specks in a box that follows the camera
local DOT = "rbxassetid://109857987178165"
local snowPart = Instance.new("Part") snowPart.Name = "MarineSnow" snowPart.Anchored = true snowPart.CanCollide = false snowPart.CanQuery = false snowPart.CanTouch = false snowPart.Transparency = 1 snowPart.Size = Vector3.new(60, 30, 60) snowPart.Parent = workspace.CurrentCamera
local snow = Instance.new("ParticleEmitter") snow.Shape = Enum.ParticleEmitterShape.Box snow.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward snow.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
snow.Texture = DOT snow.Rate = 0 snow.Lifetime = NumberRange.new(6, 10) snow.Speed = NumberRange.new(0.2, 0.6) snow.SpreadAngle = Vector2.new(180, 180) snow.Acceleration = Vector3.new(0, -0.15, 0) snow.Drag = 0.5
snow.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.12), NumberSequenceKeypoint.new(0.8, 0.12), NumberSequenceKeypoint.new(1, 0)})
snow.Transparency = NumberSequence.new(0.35) snow.Color = ColorSequence.new(C(220, 245, 255)) snow.LightEmission = 0.4 snow.LightInfluence = 0.2 snow.Parent = snowPart

local function inWater(pos)
	local r = Region3.new(pos - Vector3.one * 2, pos + Vector3.one * 2):ExpandToGrid(4)
	local ok, m = pcall(Terrain.ReadVoxels, Terrain, r, 4)
	return ok and m[1][1][1] == Enum.Material.Water
end
-- the glowing mining square is a sign for people above the water, so it is hidden from below
local box = workspace:WaitForChild("Ocean"):WaitForChild("MineHere"):FindFirstChild("GlowBox")
local function hideBox(v)
	if box then for _, q in box:GetDescendants() do if q:IsA("BasePart") then q.LocalTransparencyModifier = v and 1 or 0 end end end
end
local function quiet(v) -- the island's sounds are muffled under water
	for _, s in SoundService:GetChildren() do
		if s:IsA("Sound") and s ~= amb and s.Name ~= "IslandMusic" then
			if v then
				s:SetAttribute("BaseVol", s:GetAttribute("BaseVol") or s.Volume)
				s.Volume *= 0.2
			elseif s:GetAttribute("BaseVol") then
				s.Volume = s:GetAttribute("BaseVol")
			end
		end
	end
end

local KEYS = {"ExposureCompensation", "Brightness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "Ambient", "OutdoorAmbient", "FogColor", "FogStart", "FogEnd"}
local dry, air -- how the light was before the dive
local depth = 0
local function dive()
	dry = {}
	for _, k in KEYS do dry[k] = Lighting[k] end
	air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air then air.Parent = nil end
	hideBox(true)
	quiet(true)
	cc.Enabled = true
	depth = 0
end
local function surface()
	for k, v in dry do Lighting[k] = v end
	if air then air.Parent = Lighting end
	dry = nil
	hideBox(false)
	quiet(false)
	cc.Enabled, dof.Enabled, bloom.Enabled = false, false, false
	snow.Rate, amb.Volume = 0, 0
end

local bubbles
RunService.RenderStepped:Connect(function(dt)
	local p = workspace.CurrentCamera.CFrame.Position
	if p.Y < 0.3 and inWater(p) then
		if not dry then dive() end
		depth += (math.max(0, -p.Y) - depth) * math.min(1, dt * 3)
		local v, low = look(depth), player:GetAttribute("SetLowGfx") == true
		cc.TintColor, cc.Saturation, cc.Contrast = v.tint, v.sat, v.con
		cc.Brightness = depth < 35 and math.sin(os.clock() * 2.3) * 0.01 * (1 - depth / 35) or 0 -- the light near the surface ripples
		Lighting.ExposureCompensation = dry.ExposureCompensation + v.exp
		Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = v.sun, v.amb, v.out
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = v.sky, v.sky
		Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = v.fog, v.from, v.to
		dof.Enabled, bloom.Enabled = not low, not low
		dof.FarIntensity = 0.12
		snowPart.CFrame = CFrame.new(p)
		snow.Rate = low and 0 or (depth > 4 and 22 or 8)
		amb.Volume = 0.6
	elseif dry then
		surface()
	end
	local head = player.Character and player.Character:FindFirstChild("Head")
	if head then
		if not bubbles or bubbles.Parent ~= head then
			bubbles = Instance.new("ParticleEmitter") bubbles.Name = "DiveBubbles" bubbles.Texture = DOT bubbles.Rate = 0 bubbles.Lifetime = NumberRange.new(1.5, 2.5) bubbles.Speed = NumberRange.new(2, 4) bubbles.Acceleration = Vector3.new(0, 4, 0)
			bubbles.Size = NumberSequence.new(0.12, 0.32) bubbles.Transparency = NumberSequence.new(0.2, 0.85) bubbles.SpreadAngle = Vector2.new(12, 12) bubbles.EmissionDirection = Enum.NormalId.Top bubbles.Color = ColorSequence.new(C(230, 250, 255)) bubbles.Parent = head
		end
		bubbles.Rate = (head.Position.Y < -0.5 and inWater(head.Position)) and 4 or 0
	end
end)
if RunService:IsStudio() then -- for trying colours while the game runs: set the attribute to {"25": {"to": 160, "fog": [60, 180, 215]}}
	script:GetAttributeChangedSignal("Try"):Connect(function()
		for at, set in game:GetService("HttpService"):JSONDecode(script:GetAttribute("Try")) do
			for _, row in LOOK do if row.at == tonumber(at) then for k, v in set do row[k] = type(v) == "table" and C(v[1], v[2], v[3]) or v end end end
		end
	end)
end
