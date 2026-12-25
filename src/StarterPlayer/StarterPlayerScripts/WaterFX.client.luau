-- WaterFX: a splash whenever a diver breaks the surface, going in or coming out. The faster, the bigger.
-- (The somersault off the dock draws its own, see DiveCutscene.)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local plr, cam = Players.LocalPlayer, workspace.CurrentCamera
local FOAM = Color3.fromRGB(245, 252, 255)

local function part(props)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	for k, v in props do p[k] = v end
	p.Parent = workspace
	return p
end
local function spray(parent, count, props)
	local e = Instance.new("ParticleEmitter")
	e.Rate, e.Color, e.EmissionDirection = 0, ColorSequence.new(FOAM), Enum.NormalId.Top
	for k, v in props do e[k] = v end
	e.Parent = parent
	e:Emit(count)
end
local function splash(at, power) -- power: 0.3 (stepping in) to 1 (a real jump)
	local p = part({Transparency = 1, Size = Vector3.one, Position = at})
	spray(p, math.floor(26 * power), {Texture = "rbxasset://textures/particles/smoke_main.dds", Speed = NumberRange.new(9 * power, 24 * power), SpreadAngle = Vector2.new(24, 24), Acceleration = Vector3.new(0, -62, 0),
		Lifetime = NumberRange.new(0.45, 0.9), Size = NumberSequence.new(0.5 * power, 2.1 * power), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})})
	spray(p, math.floor(34 * power), {Texture = "rbxassetid://109857987178165", Speed = NumberRange.new(6 * power, 18 * power), SpreadAngle = Vector2.new(58, 58), Acceleration = Vector3.new(0, -50, 0),
		Lifetime = NumberRange.new(0.4, 0.8), Size = NumberSequence.new(0.3, 0.05)})
	Debris:AddItem(p, 2)
	for i = 1, 2 do
		local ring = part({Shape = Enum.PartType.Cylinder, Material = Enum.Material.SmoothPlastic, Color = FOAM, Transparency = 0.35, Size = Vector3.new(0.1, 1.5, 1.5), CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90))})
		local d = (6 + i * 5) * (0.5 + power * 0.7)
		TweenService:Create(ring, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.12), {Size = Vector3.new(0.1, d, d), Transparency = 1}):Play()
		Debris:AddItem(ring, 1.8)
	end
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance = "rbxasset://sounds/impact_water.mp3", 0.2 + 0.5 * power, 1.35 - 0.35 * power, 120
	local ear = part({Transparency = 1, Size = Vector3.one, Position = at})
	s.Parent = ear
	s:Play()
	Debris:AddItem(ear, 4)
end

local function isWater(p)
	local at = Vector3.new(math.floor(p.X / 4) * 4, -4, math.floor(p.Z / 4) * 4)
	return workspace.Terrain:ReadVoxels(Region3.new(at, at + Vector3.new(4, 4, 4)), 4)[1][1][1] == Enum.Material.Water
end
local under = {} -- [player] = below the surface?
Players.PlayerRemoving:Connect(function(p) under[p] = nil end)
RunService.Heartbeat:Connect(function()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local h = c and c:FindFirstChild("HumanoidRootPart")
		if h then
			local y, vy = h.Position.Y, h.AssemblyLinearVelocity.Y
			local was = under[p]
			if was == nil then
				under[p] = y < 0
			elseif (was and y > 0.8) or (not was and y < -0.3) then
				under[p] = not was
				local near = p == plr or (h.Position - cam.CFrame.Position).Magnitude < 180
				if near and math.abs(vy) > 7 and math.abs(y) < 8 and not c:GetAttribute("DivePose") and plr:GetAttribute("IntroDone") and isWater(h.Position) then
					splash(Vector3.new(h.Position.X, 0.1, h.Position.Z), math.clamp(math.abs(vy) / 45, 0.3, 1))
				end
			end
		end
	end
end)
