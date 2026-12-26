-- PickClient: aiming and swinging. Hold the mouse (or the pick button on a touch screen) to keep mining.
-- The server (CoralMining) checks range, speed, pick power and bag space; this only asks.
local tool = script.Parent
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game.ReplicatedStorage
local C = require(RS:WaitForChild("CoralConfig"))
local Cat = require(RS:WaitForChild("CoralCatalog"))
local S = require(RS:WaitForChild("ShopConfig"))
local K = require(RS:WaitForChild("ReefKit"))
local R = RS:WaitForChild("Remotes")
local plr, cam = Players.LocalPlayer, workspace.CurrentCamera
local reef = workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local equipped, holding, lastSwing, target = false, false, 0, nil

-- ================= the card over the coral you're aiming at
-- a new diver gets a new pick: clear what the last one left behind
for _, g in plr:WaitForChild("PlayerGui"):GetChildren() do if g.Name == "CoralCard" then g:Destroy() end end
for _, h in game:GetService("CollectionService"):GetTagged("PickOutline") do h:Destroy() end
local outline = Instance.new("Highlight")
outline:AddTag("PickOutline")
outline.FillTransparency, outline.OutlineTransparency, outline.DepthMode, outline.Enabled = 1, 0.15, Enum.HighlightDepthMode.Occluded, false
local card = K.new("BillboardGui", plr:WaitForChild("PlayerGui"), {Name = "CoralCard", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(260, 70), StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0), Enabled = false})
local name = K.text(card, "", 19, nil, {Size = UDim2.new(1, 0, 0, 26), TextXAlignment = K.MID}, K.H)
local bar = K.box(card, K.WELL, 7, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 28), Size = UDim2.fromOffset(176, 16)})
K.edge(bar, K.LINE, 1.5, 0.1)
local lag = K.box(bar, K.WHITE, 5, {Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 0.25}) -- what the last hit took off
local fill = K.box(bar, K.WHITE, 5, {Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 2})
local grad = K.grad(fill, K.GOLD, K.GOLD)
local note = K.text(card, "", 14, nil, {Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 20), TextXAlignment = K.MID})
local function pickFor(power)
	local best
	for _, p in S.Picks do if p.power >= power and not p.robux and (not best or p.power < best.power) then best = p end end
	return best and best.name or "stronger pick"
end
local shownFor, shownHP
local function paint(m)
	local sp = Cat.ById[m:GetAttribute("Species") or ""]
	if not sp then return end
	local k = math.clamp((m:GetAttribute("HP") or 1) / (m:GetAttribute("MaxHP") or 1), 0, 1)
	local size = UDim2.new(math.max(k, 0.02), -6, 1, -6)
	if m ~= shownFor then
		shownFor, shownHP = m, k
		local locked = (plr:GetAttribute("PickPower") or 1) < sp.minPower
		local c = K.RAR[sp.rarity] or K.RAR.Common
		name.Text, name.TextColor3 = sp.name, locked and K.SOFT or K.WHITE
		note.Text, note.TextColor3 = locked and "Needs the " .. pickFor(sp.minPower) or sp.rarity, locked and K.HEAD.coral[1]:Lerp(K.WHITE, 0.25) or c[1]
		local col = locked and K.QUIET or c[1]
		grad.Color = ColorSequence.new(col:Lerp(K.WHITE, 0.25), col:Lerp(K.INK, 0.25))
		outline.OutlineColor = locked and K.HEAD.coral[1] or c[1]:Lerp(K.WHITE, 0.4)
		fill.Size, lag.Size = size, size
	elseif k ~= shownHP then
		shownHP = k
		fill.Size = size
		K.D.tw(lag, 0.3, {Size = size}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
end

-- ================= aiming
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {reef, workspace.Terrain}
local function modelOf(inst) while inst and inst.Parent ~= reef do inst = inst.Parent end return inst end
local function open(m) return m:GetAttribute("Mineable") and not m:GetAttribute("Broken") end
local function aim()
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local at = K.isTouch() and cam.ViewportSize / 2 or UIS:GetMouseLocation()
	local ray = cam:ViewportPointToRay(at.X, at.Y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 120, params)
	local m = hit and hit.Instance:IsDescendantOf(reef) and modelOf(hit.Instance)
	if m and open(m) and (m:GetPivot().Position - hrp.Position).Magnitude <= C.PickRange then return m end
	-- nothing under the pointer: the nearest coral in front of you
	local best, bd = nil, C.PickRange * 0.95
	for _, c in reef:GetChildren() do
		if open(c) then
			local d = c:GetPivot().Position - hrp.Position
			if d.Magnitude < bd and d.Unit:Dot(cam.CFrame.LookVector) > 0.35 then best, bd = c, d.Magnitude end
		end
	end
	return best
end

-- ================= swinging
local function swing()
	local now = os.clock()
	if not equipped or plr:GetAttribute("InArena") or now - lastSwing < C.SwingCooldown then return end
	lastSwing = now
	if plr.Character then plr.Character:SetAttribute("SwingT", now) end -- TidalSwim plays the arm
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.Parent = "rbxasset://sounds/swoosh.wav", 0.3, 1.25 + math.random() * 0.15, tool.Handle
	s:Play()
	game.Debris:AddItem(s, 1)
	local m = target or aim()
	if m then task.delay(0.12, function() R.Mine:FireServer(m) end) end
end
tool.Equipped:Connect(function() equipped = true end)
tool.Unequipped:Connect(function() equipped, holding = false, false end)
tool.Activated:Connect(function() holding = true swing() end)
tool.Deactivated:Connect(function() holding = false end)
RS:WaitForChild("MineHold").Event:Connect(function(on)
	if on and not equipped then -- the pick was put away: take it out first
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:EquipTool(tool) end
	end
	holding = on
end)
R:WaitForChild("MineFX").OnClientEvent:Connect(function(_, kind, who) if who == plr and (kind == "locked" or kind == "bagfull") then holding = false end end)

local nextLook = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if not equipped or plr:GetAttribute("InArena") then target = nil
	elseif now >= nextLook or target and not (target.Parent and open(target)) then -- twenty looks a second are plenty
		nextLook = now + 0.05
		target = aim()
	end
	outline.Enabled, card.Enabled = target ~= nil, target ~= nil
	if target then
		if outline.Adornee ~= target then outline.Adornee, outline.Parent, card.Adornee = target, target, target.PrimaryPart end
		paint(target)
	else
		shownFor = nil
	end
	if holding then swing() end
end)
tool.Destroying:Connect(function() card:Destroy() outline:Destroy() end)

