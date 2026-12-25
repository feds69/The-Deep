-- HybridMaker: puts the 30 hybrids of page II together from the corals of page 1, and stores them in ReplicatedStorage.CoralTemplates.
-- Run it again in Edit after a coral of page 1 gets a new look:  require(game.ServerStorage.HybridMaker:Clone())()
local RS = game.ReplicatedStorage
local V, A = Vector3.new, CFrame.Angles
return function()
	local Cat = require(RS.CoralCatalog:Clone())
	local T = RS.CoralTemplates
	local function source(name, rar) for _, s in Cat.Book do if s.name == name and s.rarity == rar then return T:FindFirstChild(s.id) end end end
	-- a copy with only its biggest parts, `tall` studs high, standing on 0,0,0. hue: the colour of its accent (its light and dark stay the same)
	local function piece(src, most, tall, hue)
		local m = src:Clone()
		local parts = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then if d.Transparency < 1 then parts[#parts + 1] = d else d.Size = V(0.05, 0.05, 0.05) end
			elseif d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("LuaSourceContainer") then d:Destroy() end
		end
		table.sort(parts, function(a, b) return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z end)
		local list = {}
		for i, d in parts do
			if i > most then d:Destroy() else
				local h, s, v = d.Color:ToHSV()
				if hue and not (v > 0.9 and s < 0.25) then d.Color = Color3.fromHSV(hue, math.clamp(math.max(s, 0.62), 0, 0.9), math.clamp(v * 1.15 + 0.08, 0.35, 1)) end
				list[#list + 1] = d
			end
		end
		local lo, hi = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
		local function bounds() lo, hi = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9) for _, d in list do local c, s = d.CFrame, d.Size / 2 local e = V(math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z, math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z, math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z) lo = lo:Min(d.Position - e) hi = hi:Max(d.Position + e) end end
		bounds()
		m:ScaleTo(m:GetScale() * tall / (hi.Y - lo.Y))
		bounds()
		local foot = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
		return {m = m, list = list, foot = foot, size = hi - lo}
	end
	-- a small branching coral in the colours of a Reef Coral, light at the tips. The real one has 83 parts, too many to use three times
	local function antler(src, arms, depth, tall, hue, seed)
		local dark, light, tip
		for _, d in src:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then
			local h, s, v = d.Color:ToHSV()
			if v > 0.9 and s < 0.25 then tip = d.Color elseif not dark or v < select(3, dark:ToHSV()) then dark = d.Color end
			if s >= 0.25 and (not light or v > select(3, light:ToHSV())) then light = d.Color end
		end end
		light = light or dark
		if hue then local function to(c) local _, s, v = c:ToHSV() return Color3.fromHSV(hue, math.clamp(math.max(s, 0.62), 0, 0.9), math.clamp(v * 1.12 + 0.06, 0.4, 1)) end dark, light = to(dark), to(light) end
		tip = (tip or light):Lerp(light, 0.12)
		local m, list, rnd = Instance.new("Model"), {}, Random.new(seed)
		local function part(shape, size, cf, c) local d = Instance.new("Part") d.Shape = shape d.Size = size d.CFrame = cf d.Color = c d.Material = Enum.Material.SmoothPlastic d.TopSurface = 0 d.BottomSurface = 0 d.Parent = m list[#list + 1] = d end
		local function grow(p, dir, len, r, left)
			local q = p + dir * len
			local c = dark:Lerp(light, 1 - left / (depth + 0.6))
			part(Enum.PartType.Cylinder, V(len, r * 2, r * 2), CFrame.lookAt((p + q) / 2, q) * A(0, math.pi / 2, 0), c)
			part(Enum.PartType.Ball, V(r, r, r) * (left == 0 and 2.3 or 2), CFrame.new(q), left == 0 and tip or c)
			if left == 0 then return end
			local side = dir:Cross(math.abs(dir.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis).Unit
			side = CFrame.fromAxisAngle(dir, rnd:NextNumber(0, 6.28)):VectorToWorldSpace(side)
			for s = -1, 1, 2 do grow(q, (dir + side * s * rnd:NextNumber(0.42, 0.62) + V(0, 0.18, 0)).Unit, len * rnd:NextNumber(0.68, 0.86), r * 0.8, left - 1) end
		end
		for i = 1, arms do local a = i / arms * 6.28 + rnd:NextNumber(-0.3, 0.3) grow(V(math.cos(a) * 0.16, 0, math.sin(a) * 0.16), V(math.cos(a) * (arms > 1 and 0.42 or 0.05), 1, math.sin(a) * (arms > 1 and 0.42 or 0.05)).Unit, 1.5, 0.36, depth) end
		local lo, hi = 1e9, -1e9
		for _, d in list do lo = math.min(lo, d.Position.Y - d.Size.Y * 0.4) hi = math.max(hi, d.Position.Y + math.min(d.Size.X, d.Size.Y) / 2) end
		local k = tall / (hi - lo)
		for _, d in list do d.Size *= k d.CFrame = CFrame.new(d.Position * k) * d.CFrame.Rotation end
		return {m = m, list = list, foot = CFrame.new(0, lo * k, 0), size = V(2, 1, 2) * k}
	end
	local function add(model, p, cf) -- moves the parts into the model
		for _, d in p.list do d.CFrame = cf * p.foot:ToObjectSpace(d.CFrame) d.Anchored = true d.CanCollide = false d.CanTouch = false d.Parent = model end
		p.m:Destroy()
	end
	-- how each pair is built: a, b = the pieces of the first and the second coral. y = height of the first piece it stands in
	local HUE = {antlerstone = 0.015, bubbleantler = 0.12, hornpipes = 0.92, dunestone = 0.5, chimney = 0.07, foampipes = 0.44}
	local BASE = {Common = 0.07, Uncommon = 0.4, Rare = 0.6, Epic = 0.75, Legendary = 0.12}
	local MAKE = {
		antlerstone = function(m, a, b, hue)
			local s = piece(b, 11, 2.5) local w = s.size
			add(m, s, CFrame.new())
			add(m, antler(a, 3, 2, 3.5, hue, 5), CFrame.new(-w.X * 0.04, 1.6, 0) * A(0, 0.4, 0.05))
			add(m, antler(a, 1, 1, 1.7, hue, 8), CFrame.new(w.X * 0.33, 1.2, w.Z * 0.14) * A(0.25, 2.2, -0.55))
		end,
		bubbleantler = function(m, a, b, hue)
			add(m, antler(a, 3, 1, 4.4, nil, 11), CFrame.new())
			for i, q in {{-1.05, 3.2, 0.5, 1.5}, {1.1, 3.4, 0.2, 1.65}, {0, 3.7, -0.9, 1.4}, {0.6, -0.1, 0.8, 1.5}, {-0.8, -0.1, 0.5, 1.3}} do add(m, piece(b, 8, q[4], hue), CFrame.new(q[1], q[2], q[3]) * A(0, i * 1.3, (i - 2.5) * 0.08)) end
		end,
		hornpipes = function(m, a, b, hue)
			local t = piece(b, 22, 4)
			local w = t.size
			add(m, t, CFrame.new())
			for i, q in {{0, 2.9, 0, 2.7}, {-0.34, 1.7, 0.2, 1.9}, {0.34, 1.6, -0.2, 1.9}} do add(m, antler(a, i == 1 and 2 or 1, 1, q[4], hue, i + 20), CFrame.new(w.X * q[1], q[2], w.Z * q[3]) * A(0, i * 2.1, -q[1] * 1.6)) end
		end,
		dunestone = function(m, a, b, hue)
			local s = piece(a, 11, 2.9) local w = s.size
			add(m, s, CFrame.new())
			for i, q in {{0.02, 2.35, 0, 1.7}, {-0.3, 1.5, 0.22, 1.35}, {0.32, 1.45, 0.1, 1.45}, {0.12, 1.4, -0.34, 1.2}, {0.44, 0, 0.42, 1.1}} do add(m, piece(b, 8, q[4], hue), CFrame.new(w.X * q[1], q[2], w.Z * q[3]) * A(q[3] * 0.9, i * 1.7, -q[1] * 1.1)) end
		end,
		chimney = function(m, a, b, hue)
			local s = piece(a, 11, 2.6) local w = s.size
			add(m, s, CFrame.new())
			add(m, piece(b, 20, 3.3, hue), CFrame.new(-w.X * 0.06, 1.35, 0) * A(0, 0.7, 0.05))
			add(m, piece(b, 9, 1.8, hue), CFrame.new(w.X * 0.3, 0.9, w.Z * 0.2) * A(0.15, 2.4, -0.35))
		end,
		foampipes = function(m, a, b, hue)
			local t = piece(b, 22, 4.2) local w = t.size
			add(m, t, CFrame.new())
			for i, q in {{0, 3.6, 0.05, 1.7}, {-0.36, 2.3, 0.1, 1.35}, {0.36, 2.1, -0.05, 1.35}, {-0.42, 0, 0.42, 1.5}, {0.46, 0, 0.36, 1.25}} do add(m, piece(a, 8, q[4], hue), CFrame.new(w.X * q[1], q[2], w.Z * q[3]) * A(0, i * 1.9, 0)) end
		end,
	}
	local grow = {Common = 0.95, Uncommon = 1.05, Rare = 1.15, Epic = 1.3, Legendary = 1.5}
	local made = 0
	for _, s in Cat.Hybrids do
		local old = T:FindFirstChild(s.id)
		if old then old:Destroy() end
		local a, b = source(s.pair.a, s.rarity), source(s.pair.b, s.rarity)
		local hue = HUE[s.pair.key]
		if math.min(math.abs(hue - BASE[s.rarity]), 1 - math.abs(hue - BASE[s.rarity])) < 0.09 then hue = (hue + 0.42) % 1 end -- never the colour it stands on
		local m = Instance.new("Model")
		m.Name = s.id
		local root = Instance.new("Part")
		root.Name = "Root" root.Size = V(0.1, 0.1, 0.1) root.Transparency = 1 root.Anchored = true root.CanCollide = false root.CanTouch = false root.CFrame = CFrame.new() root.Parent = m
		m.PrimaryPart = root
		MAKE[s.pair.key](m, a, b, hue)
		m:ScaleTo(grow[s.rarity])
		m:SetAttribute("Species", s.id) m:SetAttribute("Rarity", s.rarity)
		m.Parent = T
		made += 1
	end
	return made
end
