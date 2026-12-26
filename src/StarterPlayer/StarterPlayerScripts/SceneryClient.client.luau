-- SceneryClient: keeps the scene light without changing the map.
--   * Small parts (under 1.6 studs) cast no shadow. Nobody sees those shadows, but the graphics card draws every one.
--   * The battle arena's decoration only exists on your screen while you're in a battle.
--   * Deep under water the island above is taken away in small steps, and put back before you surface.
--   * Corals and rocks too far away to matter are taken away too (closer on phones). There are about 280 corals of up to 83 parts, and 1,000 rocks.
--   * The same goes for the island's coral gardens, the pearl wall and the gear on the shop wall: 3,700 little parts together.
--   * Coral branches, plants and other small things only cast a shadow near you. Walls, roofs and docks always do.
--   * If the game still runs slowly, all these distances shrink a little until it runs well again (Tight attribute: 1 = full distance).
local RunService = game:GetService("RunService")
if not game:IsLoaded() then game.Loaded:Wait() end
local plr, cam = game:GetService("Players").LocalPlayer, workspace.CurrentCamera
local island, arena = workspace:WaitForChild("Island"), workspace:WaitForChild("Arena")

local UIS = game:GetService("UserInputService")
local function low() return plr:GetAttribute("SetLowGfx") == true or UIS.TouchEnabled and not UIS.MouseEnabled end

local tight = 1 -- 1 = everything at its full distance, 0.65 = the closest it ever gets
task.spawn(function()
	task.wait(20) -- loading in is always slow and says nothing
	local slow, good = 0, 0
	while true do
		local frames, t0 = 0, os.clock()
		while os.clock() - t0 < 2 do RunService.Heartbeat:Wait() frames += 1 end
		local fps = frames / (os.clock() - t0)
		slow, good = fps < 48 and slow + 1 or 0, fps > 57 and good + 1 or 0
		if fps < 5 then slow = 0 end -- the window is in the background
		if slow >= 3 and tight > 0.65 then tight, slow = math.max(tight - 0.175, 0.65), 0
		elseif good >= 45 and tight < 1 then tight, good = math.min(tight + 0.175, 1), 0 end
		plr:SetAttribute("Tight", tight)
	end
end)

task.spawn(function()
	local SIZE, cells = 40, {}
	for i, d in island:GetDescendants() do
		if d:IsA("BasePart") and d.CastShadow then
			local big = math.max(d.Size.X, d.Size.Y, d.Size.Z)
			if big < 1.6 then d.CastShadow = false
			elseif big < 5 or d:IsA("MeshPart") and not d.CanCollide and not d.Name:find("_look", 1, true) then
				local k = (d.Position / SIZE):Floor()
				local c = cells[tostring(k)]
				if not c then c = {at = (k + Vector3.one * 0.5) * SIZE, on = true} cells[tostring(k)] = c end
				c[#c + 1] = d
			end
		end
		if i % 1500 == 0 then task.wait() end
	end
	while true do
		local here, far, n = cam.CFrame.Position, (low() and 60 or 120) * tight, 0
		for _, c in cells do
			local on = (c.at - here).Magnitude < far + (c.on and 15 or 0)
			if on ~= c.on then
				c.on = on
				for _, d in ipairs(c) do d.CastShadow = on end
				n += #c
				if n > 80 then break end
			end
		end
		task.wait(0.07)
	end
end)

-- a set of things that can be away or here. step() moves a few of them each frame, so there is never a hitch
local function set(list)
	local s = {away = false, i = 0}
	for k, o in list do list[k] = {o = o, home = o.Parent} end
	function s.step(n)
		for _ = 1, n do
			if s.away and s.i < #list then s.i += 1 list[s.i].o.Parent = nil
			elseif not s.away and s.i > 0 then list[s.i].o.Parent = list[s.i].home s.i -= 1
			else return end
		end
	end
	function s.now(away) s.away = away s.step(#list) end
	return s
end

local decor = {}
for _, n in {"Decor", "Look"} do
	local f = arena:FindFirstChild(n)
	if f then for _, c in f:GetChildren() do decor[#decor + 1] = c end end
end
local battle = set(decor)
battle.away = plr:GetAttribute("InArena") ~= true
plr:GetAttributeChangedSignal("InArena"):Connect(function() if plr:GetAttribute("InArena") then battle.now(false) else battle.away = true end end)

local detail, skip = {}, {} -- only here while you are close enough to make them out: how close on a computer, and on a phone
local function only(o, desktop, phone)
	local at, n = Vector3.zero, 0
	for _, d in o:GetDescendants() do if d:IsA("BasePart") then at += d.Position n += 1 end end
	if n == 0 then return end
	skip[o] = true
	detail[#detail + 1] = {o = o, home = o.Parent, at = at / n, far = desktop, farPhone = phone, here = true}
end
do
	local shops, life = island:FindFirstChild("Shops"), island:FindFirstChild("Life")
	local wall, gear = shops and shops:FindFirstChild("PearlWall", true), shops and shops:FindFirstChild("GearDisplay", true)
	if wall then only(wall, 150, 100) end
	if gear then only(gear, 150, 100) end
	local gardens = life and life:FindFirstChild("CoralGardens")
	for _, c in gardens and gardens:GetChildren() or {} do only(c, 240, 120) end
end

local KEEP = {MainDock = true, DiveWay = true, SpawnLocation = true} -- where you come back up
local above = {}
local function collect(c, depth) -- big groups are split up, so no single step moves thousands of parts
	if skip[c] then return end
	local split = false
	if depth < 5 and #c:GetDescendants() > 300 then
		for _, x in c:GetChildren() do if x:IsA("Model") or x:IsA("Folder") then split = true collect(x, depth + 1) end end
	end
	if not split then above[#above + 1] = c end
end
for _, c in island:GetChildren() do if not KEEP[c.Name] and (c:IsA("Model") or c:IsA("Folder")) then collect(c, 1) end end
local land = set(above)
plr.CharacterAdded:Connect(function() land.now(false) end)
RunService.Heartbeat:Connect(function()
	battle.step(8)
	local y = cam.CFrame.Position.Y
	if y < -46 and plr:GetAttribute("InArena") ~= true then land.away = true elseif y > -38 then land.away = false end
	land.step(land.away and 2 or 8)
end)
task.spawn(function()
	task.wait(5) -- the scripts that bring the pearl wall and the gear to life must find them first
	while true do
		local here, phone, moved = cam.CFrame.Position, low(), 0
		for _, e in detail do
			local want = not land.away and (e.at - here).Magnitude < (phone and e.farPhone or e.far) * tight * (e.here and 1.1 or 1)
			if want ~= e.here then
				e.here = want
				e.o.Parent = want and e.home or nil
				moved += 1
				if moved >= 3 then break end
			end
		end
		task.wait(0.08)
	end
end)

-- ================= far corals and rocks: the haze hides them anyway
local ocean = workspace:WaitForChild("Ocean")
local reef = ocean:WaitForChild("Reef")
local function reach() return (low() and 120 or 190) * tight end
local function nearest(list, n) -- the n closest ones, so what's right in front of you never comes last
	table.sort(list, function(x, y) return x[1] < y[1] end)
	for i = #list, n + 1, -1 do list[i] = nil end
	return list
end

local gone = {} -- corals that are away right now
local list, at = {}, 0
task.spawn(function()
	while true do
		local here, far, back = cam.CFrame.Position, reach(), {}
		for m in gone do
			local d = (m:GetPivot().Position - here).Magnitude
			if d < far then back[#back + 1] = {d, m} end
		end
		for _, e in nearest(back, 14) do
			gone[e[2]] = nil
			pcall(function() e[2].Parent = reef end) -- fails only if the server has removed it meanwhile
		end
		for _ = 1, 40 do
			at += 1
			local m = list[at]
			if not m then list, at = reef:GetChildren(), 0 break end
			if m.Parent == reef and m:GetAttribute("Mineable") and (m:GetPivot().Position - here).Magnitude > far + 12 then
				gone[m] = true
				m.Parent = nil
			end
		end
		task.wait(0.05)
	end
end)

local rocks = ocean:WaitForChild("ReefRocks", 20)
if rocks then
	local SIZE = 40 -- rocks come and go in blocks this big
	local cells = {}
	for _, p in rocks:GetChildren() do
		if p:IsA("BasePart") then
			local k = (p.Position / SIZE):Floor()
			local c = cells[tostring(k)]
			if not c then c = {at = (k + Vector3.one * 0.5) * SIZE, away = false} cells[tostring(k)] = c end
			c[#c + 1] = p
		end
	end
	while true do
		local here, far, back, out = cam.CFrame.Position, reach() + 25, {}, 0
		for _, c in cells do
			local d = (c.at - here).Magnitude
			if c.away and d < far then back[#back + 1] = {d, c}
			elseif not c.away and d > far + 20 and out < 4 then
				out += 1
				c.away = true
				for _, p in c do if typeof(p) == "Instance" then p.Parent = nil end end
			end
		end
		for _, e in nearest(back, 4) do
			e[2].away = false
			for _, p in e[2] do if typeof(p) == "Instance" then pcall(function() p.Parent = rocks end) end end -- fails only for a piece that no longer exists
		end
		task.wait(0.05)
	end
end
