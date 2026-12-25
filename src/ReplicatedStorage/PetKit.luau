-- PetKit: puts a coral pet together: the creature (PetModels, made in Blender) with its real coral on its back.
-- A redesigned coral shows up on the pets by itself. Used by the menus and by PetFollow.
local RS = game:GetService("ReplicatedStorage")
local C = require(RS:WaitForChild("PetConfig"))
local M = {}
-- most: how many parts the coral may keep (the biggest ones stay)
function M.build(id, most)
	local pet = C.ById[id]
	local base = pet and RS:WaitForChild("PetModels"):FindFirstChild(pet.kind)
	local t = RS.CoralTemplates:FindFirstChild(id)
	if not base or not t then return end
	local m, c = base:Clone(), t:Clone()
	local parts, soft = {}, nil
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Transparency < 1 then parts[#parts + 1] = d if d.Material ~= Enum.Material.Neon and (not soft or d.Size.Magnitude > soft.Size.Magnitude) then soft = d end end
		elseif d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("LuaSourceContainer") then d:Destroy() end
	end
	table.sort(parts, function(a, b) return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z end)
	for i, d in parts do
		if i > (most or 60) then d:Destroy() continue end
		local _, s, v = d.Color:ToHSV()
		if v > 0.9 and s < 0.25 and soft then d.Material = Enum.Material.SmoothPlastic d.Color = soft.Color:Lerp(Color3.fromRGB(255, 240, 226), 0.6) end -- tips that glow white hide its shape at this size
		d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = true, false, false, false, true
	end
	c.Name = "Coral"
	c:ScaleTo(c:GetScale() * m:GetAttribute("MountHeight") / c:GetExtentsSize().Y)
	local cf, s = c:GetBoundingBox()
	c:PivotTo(CFrame.new(m:GetAttribute("MountAt")) * CFrame.Angles(math.rad(m:GetAttribute("MountTilt")), 0, 0) * CFrame.new(0, s.Y / 2 - 0.08, 0) * cf:ToObjectSpace(c:GetPivot()))
	c.Parent = m
	return m
end
return M
