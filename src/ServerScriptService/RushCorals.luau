-- RushCorals: the little glowing corals you grab in a Coral Rush, at Shipwreck Cove and in the battle.
-- They are small copies of the real corals inside an unseen ball that is easy to touch.
local Players = game:GetService("Players")
local rng = Random.new()
local M = {}
local kit = {}
for _, id in {"mint_bubble", "sand_finger", "ember_fan", "glowvein_lattice", "starlit_crown", "pebble_brain", "plum_feather"} do
	local t = game.ReplicatedStorage:WaitForChild("CoralTemplates"):FindFirstChild(id)
	if t then
		local m = t:Clone()
		local s = m:GetExtentsSize()
		m:ScaleTo(m:GetScale() * 2.9 / math.max(s.X, s.Y, s.Z))
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false d.CanTouch = false d.CanQuery = false d.CastShadow = false
			elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("LuaSourceContainer") then d:Destroy() end
		end
		kit[#kit + 1] = m
	end
end
-- ground = the point it stands on. take(player) runs when somebody touches it: return true to let them have it
function M.new(parent, ground, take)
	local o = Instance.new("Part")
	o.Name = "RushCoral" o.Shape = Enum.PartType.Ball o.Size = Vector3.new(3.6, 3.6, 3.6)
	o.Anchored = true o.CanCollide = false o.CanQuery = false o.CastShadow = false o.Transparency = 1
	o.Color = Color3.fromRGB(255, 150, 110)
	o.Position = ground + Vector3.new(0, 1.7, 0)
	local m = kit[rng:NextInteger(1, #kit)]:Clone()
	m.Parent = o
	local cf, s = m:GetBoundingBox()
	m:PivotTo(CFrame.new(ground + Vector3.new(0, s.Y / 2 + 0.7, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0) * cf:ToObjectSpace(m:GetPivot()))
	local disc = Instance.new("Part") -- a golden light on the ground, so nobody takes a plant for a prize
	disc.Name = "Disc" disc.Shape = Enum.PartType.Cylinder disc.Size = Vector3.new(0.14, 4.4, 4.4) disc.Material = Enum.Material.Neon disc.Color = Color3.fromRGB(255, 190, 60) disc.Transparency = 0.25
	disc.Anchored = true disc.CanCollide = false disc.CanTouch = false disc.CanQuery = false disc.CastShadow = false
	disc.CFrame = CFrame.new(ground + Vector3.new(0, 0.09, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	disc.Parent = o
	local g = Instance.new("ParticleEmitter", o)
	g.Texture = "rbxassetid://109857987178165" g.Rate = 9 g.Lifetime = NumberRange.new(0.7, 1.3) g.Speed = NumberRange.new(0.6, 1.6)
	g.SpreadAngle = Vector2.new(180, 180) g.LightEmission = 1 g.Color = ColorSequence.new(Color3.fromRGB(255, 232, 170))
	g.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.42), NumberSequenceKeypoint.new(1, 0)})
	local l = Instance.new("PointLight", o)
	l.Color = o.Color l.Range = 10 l.Brightness = 1.2 l.Shadows = false
	o.Parent = parent
	local taken = false
	o.Touched:Connect(function(hit)
		if taken then return end
		local plr = Players:GetPlayerFromCharacter(hit.Parent)
		if not plr or not take(plr) then return end
		taken = true
		o:Destroy()
	end)
	return o
end
return M
