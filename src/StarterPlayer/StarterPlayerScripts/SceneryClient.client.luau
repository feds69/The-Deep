-- SceneryClient: keeps the scene light without changing the map.
--   * Small parts (under 1.6 studs) cast no shadow. Nobody sees those shadows, but the graphics card draws every one.
--   * The battle arena's decoration only exists on your screen while you're in a battle.
--   * Deep under water the island above is taken away in small steps, and put back before you surface.
--   * Corals too far away to matter are taken away too (closer on phones). There are about 280, each made of up to 83 parts.
local RunService = game:GetService("RunService")
if not game:IsLoaded() then game.Loaded:Wait() end
local plr, cam = game:GetService("Players").LocalPlayer, workspace.CurrentCamera
local island, arena = workspace:WaitForChild("Island"), workspace:WaitForChild("Arena")

task.spawn(function()
	for i, d in island:GetDescendants() do
		if d:IsA("BasePart") and d.CastShadow and math.max(d.Size.X, d.Size.Y, d.Size.Z) < 1.6 then d.CastShadow = false end
		if i % 1500 == 0 then task.wait() end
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

local KEEP = {MainDock = true, DiveWay = true, SpawnLocation = true} -- where you come back up
local above = {}
local function collect(c, depth) -- big groups are split up, so no single step moves thousands of parts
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

-- ================= far corals
local UIS = game:GetService("UserInputService")
local reef = workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local gone = {} -- corals that are away right now
local list, at = {}, 0
local function reach() return (plr:GetAttribute("SetLowGfx") == true or UIS.TouchEnabled and not UIS.MouseEnabled) and 130 or 240 end
task.spawn(function()
	while true do
		local here, far = cam.CFrame.Position, reach()
		for m in gone do -- first bring back what is near again
			if (m:GetPivot().Position - here).Magnitude < far then
				gone[m] = nil
				pcall(function() m.Parent = reef end) -- fails only if the server has removed it meanwhile
			end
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
