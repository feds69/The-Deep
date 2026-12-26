-- PetFollow: draws the coral pets of everybody nearby. They walk behind their diver on land and swim in the water.
-- Only drawing: the server decides who has which pet (S_PetsOn), and nothing here touches the game.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game.ReplicatedStorage
local C = require(RS:WaitForChild("PetConfig"))
local Kit = require(RS:WaitForChild("PetKit"))
RS:WaitForChild("PetModels") RS:WaitForChild("CoralTemplates")
local me, cam = Players.LocalPlayer, workspace.CurrentCamera
local V, A = Vector3.new, CFrame.Angles
local folder = Instance.new("Folder")
folder.Name = "Pets"
folder.Parent = cam
local function low() return me:GetAttribute("SetLowGfx") == true or UIS.TouchEnabled and not UIS.MouseEnabled end
local SPOT = {V(3.6, 0, 1.9), V(-3.6, 0, 2.2), V(6, 0, -0.8)} -- beside the diver, never between him and the camera

-- one pet in the world: the body carries its coral, claws, flippers and arms move by themselves
local function make(id)
	local e = C.ById[id]
	local m = Kit.build(id, low() and 12 or 26)
	if not m then return end
	local k = 0.78 + 0.05 * e.order
	m:ScaleTo(k)
	local body, limbs = m.Body, {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CastShadow = d == body
			if d:IsDescendantOf(m.Coral) then
				local w = Instance.new("Weld") -- not a WeldConstraint: that one would take its place only once it is in the world
				w.Part0, w.Part1, w.C0, w.Parent = body, d, body.CFrame:ToObjectSpace(d.CFrame), body
				d.Anchored = false
			elseif d ~= body then limbs[#limbs + 1] = {p = d, joint = d:GetAttribute("Joint") * k, centre = d:GetAttribute("Centre") * k, side = d.Name == "Right" and 1 or d.Name == "Left" and -1 or 0} end
		end
	end
	return {m = m, body = body, centre = body:GetAttribute("Centre") * k, limbs = limbs, kind = e.kind, t = math.random() * 9, k = k}
end

local owners = {} -- [player] = {key, pets}
local function clear(o) for _, x in o.pets do x.m:Destroy() end end
local function rebuild(p)
	local o = owners[p]
	local key = p:GetAttribute("S_PetsOn") or ""
	if o and o.key == key and o.low == low() then return o end
	local was = o and o.key or ""
	if o then clear(o) end
	o = {key = key, low = low(), pets = {}, shown = false}
	owners[p] = o
	for i, id in C.split(key) do
		if i > #SPOT then break end
		local x = make(id)
		if x then x.i = #o.pets + 1 x.fresh = was ~= "" or p:GetAttribute("PetJustWoke") == id o.pets[x.i] = x end
	end
	return o
end
Players.PlayerRemoving:Connect(function(p) if owners[p] then clear(owners[p]) owners[p] = nil end end)

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.IgnoreWater = true
local function move(o, hrp, dt, near)
	local wet = hrp.Position.Y < -1.5
	local flat = hrp.CFrame.LookVector * V(1, 0, 1)
	flat = flat.Magnitude > 0.05 and flat.Unit or V(0, 0, -1)
	local frame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
	for _, x in o.pets do
		x.t += dt
		local want = (frame * CFrame.new(SPOT[x.i])).Position
		if wet then want += V(0, -0.6 + math.sin(x.t * 1.4 + x.i) * 0.35, 0)
		else
			x.look = (x.look or 0) - dt
			if x.look <= 0 or not x.ground then -- where the ground is, a few times a second
				x.look = near and 0.1 or 0.3
				ray.FilterDescendantsInstances = {hrp.Parent, cam}
				local hit = workspace:Raycast(want + V(0, 2.5, 0), V(0, -16, 0), ray)
				x.ground = hit and hit.Position.Y or hrp.Position.Y - 3
			end
			want = V(want.X, math.max(x.ground, -0.6), want.Z)
		end
		local at = x.at
		if not at or (at - want).Magnitude > 45 then at = want x.dir = flat x.speed = 0 end
		local nxt = at:Lerp(want, 1 - math.exp(-4.2 * dt))
		local v = (nxt - at) / math.max(dt, 1e-3)
		x.at = nxt
		x.speed = x.speed + (math.min(v.Magnitude / 14, 1) - x.speed) * math.min(1, dt * 6)
		local go = v * V(1, 0, 1)
		x.dir = x.dir:Lerp(go.Magnitude > 1.5 and go.Unit or flat, 1 - math.exp(-6 * dt))
		if x.dir.Magnitude < 0.05 then x.dir = flat end
		local s, t = x.speed, x.t
		local cf = CFrame.lookAt(nxt, nxt + x.dir.Unit)
		if wet then cf *= A(math.clamp(v.Y * 0.04, -0.5, 0.5), 0, 0) end
		local limb
		if x.kind == "crab" then
			cf *= CFrame.new(0, math.abs(math.sin(t * 9)) * 0.09 * s, 0) * A(0, math.sin(t * 9) * 0.06 * s, math.sin(t * 9) * 0.05 * s)
			limb = function(q) return A(0.12 * math.sin(t * 1.7 + q.side), q.side * (0.1 + 0.13 * math.sin(t * 2.3 + q.side * 0.8)), 0) end
		elseif x.kind == "turtle" then
			local w = math.sin(t * (wet and 3 + 4 * s or 1.5 + 7 * s))
			cf *= CFrame.new(0, wet and -w * 0.08 or 0, 0) * A(wet and w * 0.05 or 0, 0, wet and 0 or w * 0.05 * s)
			limb = function(q) return A(0, q.side * w * (wet and 0.12 or 0.35 * s), q.side * (wet and w * 0.6 or 0.06 * w)) end
		elseif x.kind == "slug" then
			cf *= CFrame.new(0, wet and 0 or 0.03, 0) * A(math.sin(t * 2.6) * 0.07, math.sin(t * 1.9) * 0.1 * (0.4 + s), math.sin(t * 2.1) * 0.09)
		else
			local w = math.sin(t * (wet and 2.6 or 2))
			cf *= CFrame.new(0, wet and w * 0.18 or 0, 0) * A(wet and -0.35 * s or 0, 0, math.sin(t * 1.3) * 0.05)
			limb = function() return CFrame.new(0, wet and -w * 0.07 or 0, 0) * A(0, w * 0.12, 0) end
		end
		x.body.CFrame = cf * CFrame.new(x.centre)
		for _, q in x.limbs do q.p.CFrame = cf * CFrame.new(q.joint) * limb(q) * CFrame.new(q.centre) end
		if not x.shown then
			x.shown = true
			x.m.Parent = folder
			if x.fresh then -- it has just come to life
				local e = Instance.new("ParticleEmitter")
				e.Texture = "rbxassetid://109857987178165" e.Rate = 0 e.Lifetime = NumberRange.new(0.5, 1.1) e.Speed = NumberRange.new(3, 8) e.SpreadAngle = Vector2.new(180, 180) e.LightEmission = 1
				e.Color = ColorSequence.new(Color3.fromRGB(255, 236, 180)) e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)}) e.Drag = 3
				e.Parent = x.body
				e:Emit(26)
				game.Debris:AddItem(e, 2)
			end
		end
	end
end
local function hide(o) for _, x in o.pets do if x.shown then x.shown = false x.fresh = false x.at = nil x.m.Parent = nil end end end

RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1)
	local here, list = cam.CFrame.Position, {}
	local reach, room = low() and 60 or 120, low() and 5 or 14 -- how far away, and how many at most
	for _, p in Players:GetPlayers() do
		local o = rebuild(p)
		if #o.pets > 0 then
			local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			local step = p:GetAttribute("TutorialStep")
			local d = h and (h.Position - here).Magnitude or math.huge
			if h and d < reach and p:GetAttribute("InArena") ~= true and (step == nil or step == "done") then list[#list + 1] = {o, h, p == me and 0 or d} else hide(o) end
		end
	end
	table.sort(list, function(a, b) return a[3] < b[3] end)
	for _, e in list do
		if room > 0 then room -= #e[1].pets move(e[1], e[2], dt, e[3] < 40) else hide(e[1]) end
	end
end)
