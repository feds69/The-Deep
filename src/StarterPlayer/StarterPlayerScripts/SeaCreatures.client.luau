-- SeaCreatures: draws the shark and the seagulls on each player's own device, so they glide smoothly and cost the server nothing.
local RunService = game:GetService("RunService")
local cam = workspace.CurrentCamera

local shark = workspace:WaitForChild("Ocean"):WaitForChild("Shark")
local pos, look = shark:GetPivot().Position, Vector3.new(0, 0, 1)

local gulls = {}
local CENTRES = {Vector3.new(19, 0, 8), Vector3.new(124, 0, 74), Vector3.new(-74, 0, 34), Vector3.new(58, 0, 180), Vector3.new(-21, 0, -98)}
do
	local folder = workspace:WaitForChild("Island"):WaitForChild("Seagulls", 20)
	local list = folder and folder:GetChildren() or {}
	table.sort(list, function(a, b) return a.Name < b.Name end)
	for i, g in list do
		local c = CENTRES[(i - 1) % #CENTRES + 1]
		gulls[g] = {
			cx = c.X + (i * 7) % 15, cz = c.Z + (i * 11) % 15, r = 22 + (i * 13) % 40, h = 34 + (i * 9) % 26,
			sp = (0.11 + (i % 4) * 0.03) * (i % 2 == 0 and 1 or -1), ph = i * 1.3, flap = 1.5 + (i % 3) * 0.4,
		}
	end
end

local t = 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	local at, to = shark:GetAttribute("At"), shark:GetAttribute("Look")
	if at and to then
		local chasing = shark:GetAttribute("Chasing") == true
		if (at - pos).Magnitude > 60 then pos = at end
		local k = 1 - math.exp(-dt * 7)
		pos = pos:Lerp(at, k)
		look = look:Lerp(to, k)
		if look.Magnitude < 0.01 then look = to end
		local swish = math.sin(t * (chasing and 9 or 5)) * (chasing and 0.16 or 0.1)
		shark:PivotTo(CFrame.lookAt(pos, pos + look.Unit) * CFrame.Angles(0, swish, math.sin(t * 1.3) * 0.04))
	end
	if cam.CFrame.Position.Y < -6 then return end -- nobody sees a gull from under water
	for g, p in gulls do
		local a = t * p.sp + p.ph
		local here = Vector3.new(p.cx + math.cos(a) * p.r, p.h + math.sin(t * p.flap + p.ph) * 2.2, p.cz + math.sin(a) * p.r)
		local dir = Vector3.new(-math.sin(a), 0, math.cos(a)) * math.sign(p.sp)
		g:PivotTo(CFrame.lookAt(here, here + dir) * CFrame.Angles(math.sin(t * p.flap * 2 + p.ph) * 0.06, 0, math.rad(18) * math.sign(p.sp)))
	end
end)
