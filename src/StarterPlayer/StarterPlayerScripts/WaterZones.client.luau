-- WaterZones: terrain water colour is global, so the client blends it by where the camera is.
-- Main island = emerald lagoon, Reef 1 = extra clear (you can see the reef), Reef II = deep blue.
local RunService = game:GetService("RunService")
local Terrain = workspace.Terrain
local cam = workspace.CurrentCamera

local C3 = Color3.fromRGB
local OPEN = { col = C3(18, 168, 178), tr = 0.82 }
local ZONES = {
	{ name = "Lagoon", pos = Vector2.new(-2, -214), inner = 360, outer = 470, col = C3(26, 196, 158), tr = 0.86 },
	{ name = "Reef1", pos = Vector2.new(-3, 234), inner = 110, outer = 190, col = C3(56, 206, 214), tr = 0.94 },
	{ name = "Reef2", pos = Vector2.new(0, -820), inner = 150, outer = 260, col = C3(10, 64, 118), tr = 0.6 },
}

local col, tr = OPEN.col, OPEN.tr
RunService.RenderStepped:Connect(function(dt)
	local p = cam.CFrame.Position
	local xz = Vector2.new(p.X, p.Z)
	local tc, tt, best = OPEN.col, OPEN.tr, 0
	for _, z in ZONES do
		local d = (xz - z.pos).Magnitude
		local w = math.clamp((z.outer - d) / (z.outer - z.inner), 0, 1)
		if w > best then
			best = w
			tc = OPEN.col:Lerp(z.col, w)
			tt = OPEN.tr + (z.tr - OPEN.tr) * w
		end
	end
	local a = math.clamp(dt * 2, 0, 1)
	col = col:Lerp(tc, a)
	tr = tr + (tt - tr) * a
	Terrain.WaterColor = col
	Terrain.WaterTransparency = tr
end)
