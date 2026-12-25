-- HUDReef (v4): everything on screen while you play. Pearls, bag, next goal, menu buttons, level, depth and zones, air, health.
-- One layout for computers, one for tablets and one for phones (see place()). The windows live in MenusUI, GoalsUI, GearShopUI, SellShopUI and CoralBook.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game.ReplicatedStorage
local K = require(RS:WaitForChild("ReefKit"))
local T = require(RS:WaitForChild("UITheme"))
local L = require(RS:WaitForChild("LevelConfig"))
local S = require(RS:WaitForChild("ShopConfig"))
local G = require(RS:WaitForChild("GoalConfig"))
local RC = require(RS:WaitForChild("RankConfig"))
RS:WaitForChild("RankBadges")
RS:WaitForChild("GearModels") RS:WaitForChild("CoralTemplates")
local plr = Players.LocalPlayer
local new, tw, off = K.new, K.D.tw, UDim2.fromOffset
local MID, BACK = Vector2.new(0.5, 0.5), Enum.EasingStyle.Back
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health, false) end)

local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "HUDReef", ResetOnSpawn = false, DisplayOrder = 5, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, Enabled = false})
local root, scale = K.layer(gui)
local function openWin(n) local e = RS:FindFirstChild("OpenWindow") if e then e:Fire(n) end end
local function on(names, f) for _, a in names do plr:GetAttributeChangedSignal(a):Connect(f) end f() end
local function rise(text, color, size, from, anchor) -- a number that floats up and fades
	local t = K.text(root, text, size, color, {AnchorPoint = anchor or MID, Position = from, Size = off(200, size + 8), TextXAlignment = anchor and anchor.X == 0 and K.LEFT or anchor and anchor.X == 1 and K.RIGHT or K.MID, ZIndex = 20}, K.H)
	tw(t, 0.9, {Position = from - off(0, 34)})
	task.delay(0.45, function() tw(t, 0.45, {TextTransparency = 1}) tw(t:FindFirstChildOfClass("UIStroke"), 0.45, {Transparency = 1}) end)
	game.Debris:AddItem(t, 1)
end

-- ================= pearls and bag
local pearls = K.plate(root, {Name = "Pearls", Size = off(176, 58)})
local pearlIcon = K.pearl(pearls, 40, {AnchorPoint = MID, Position = UDim2.new(0, 30, 0.5, 0)})
local pearlText = K.text(pearls, "0", 26, nil, {Position = off(60, 0), Size = UDim2.new(1, -64, 1, 0)}, K.H)
local bag = K.plate(root, {Name = "Bag", Size = off(214, 58)})
K.gear(bag, "pouch", {Position = off(6, 6), Size = off(46, 46)}, 0.94)
local setBag = K.meter(bag, K.GOLD, {Position = off(60, 14), Size = off(142, 30)}, 16)
local bagScale = new("UIScale", bag)
new("TextButton", bag, {Name = "Open", BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 8}).Activated:Connect(function() openWin("Inventory") end)
local bagWas = 0
on({"BagCount", "BagCap"}, function()
	local n, cap = plr:GetAttribute("BagCount") or 0, plr:GetAttribute("BagCap") or 25
	setBag(n / cap, n >= cap and "Full" or n .. " / " .. cap, n >= cap and K.HEAD.coral[1] or K.GOLD, 0.25)
	if n > bagWas then bagScale.Scale = 1.08 tw(bagScale, 0.3, {Scale = 1}, BACK) end
	bagWas = n
end)
local pulse = RS:FindFirstChild("BagFullPulse") or new("BindableEvent", RS, {Name = "BagFullPulse"})
pulse.Event:Connect(function()
	local t0 = os.clock()
	local c c = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > 0.45 then c:Disconnect() bag.Rotation = 0 return end
		bag.Rotation = math.sin(t * 50) * 5 * (1 - t / 0.45)
	end)
end)
task.spawn(function()
	local v = plr:WaitForChild("leaderstats"):WaitForChild("Pearls")
	local shown, running = v.Value, nil
	pearlText.Text = K.fmt(shown)
	local n = new("NumberValue", gui, {Name = "PearlCounter", Value = shown})
	n.Changed:Connect(function(x) pearlText.Text = K.fmt(x + 0.5) end)
	local waiting = false
	v.Changed:Connect(function()
		if waiting then return end
		waiting = true
		while plr:GetAttribute("HoldPearls") do task.wait(0.1) end -- a window is still showing off the reward
		waiting = false
		local a, b = shown, v.Value
		if a == b then return end
		shown = b
		if running then running:Cancel() end
		running = tw(n, 0.6, {Value = b})
		if b > a and gui.Enabled then
			pearlIcon.Size = off(50, 50)
			tw(pearlIcon, 0.45, {Size = off(40, 40)}, BACK)
			rise("+" .. K.fmt(b - a), K.GOLD, 24, pearls.Position + off(60, 74), Vector2.zero)
		end
	end)
end)

-- ================= the next goal: the cheapest gear you don't own yet, then the Coral Book
local goal = K.plate(root, {Name = "Goal", Size = off(400, 50)})
local goalArt = new("Frame", goal, {BackgroundTransparency = 1, Position = off(6, 3), Size = off(48, 44)})
local goalName = K.text(goal, "", 16, nil, {Position = off(60, 0), Size = UDim2.new(0, 142, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
local setGoal = K.meter(goal, K.GOLD, {Position = off(206, 10), Size = UDim2.new(1, -218, 0, 30)}, 15)
new("TextButton", goal, {Name = "Open", BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 8}).Activated:Connect(function() openWin("Goals") end)
local goalId, told = nil, {}
local function gearPad() local s = workspace.Island:FindFirstChild("Shops") s = s and s:FindFirstChild("Shop_Gear") return s and s:FindFirstChild("Pad", true) or Vector3.new(-35, 12, -46) end
local function nextGear()
	local owned, best = plr:FindFirstChild("Owned"), nil
	for _, list in {S.Picks, S.Goggles} do
		for _, it in list do
			if it.price > 0 and (not it.robux or it.pearlsOk) and not (owned and owned:FindFirstChild(it.id)) and (not best or it.price < best.price) then best = it end
		end
	end
	return best
end
local function paintGoal()
	local step = plr:GetAttribute("TutorialStep")
	goal.Visible = not (step and step ~= "done") and plr:GetAttribute("InArena") ~= true and not (K.isPhone() and plr:GetAttribute("EventPanel"))
	if not goal.Visible then return end
	local it = nextGear()
	local id = it and it.id or "book"
	if id ~= goalId then
		goalId = id
		goalArt:ClearAllChildren()
		if it then K.gear(goalArt, it.id, {Size = UDim2.fromScale(1, 1)}, 0.94, it.category == "Picks" and -35 or 0) else K.coral(goalArt, "reef_legendary", {Size = UDim2.fromScale(1, 1)}, 0.94) end
		goalName.Text = it and it.name or "Coral Book"
	end
	if it then
		local have = K.pearls()
		if have >= it.price and not told[it.id] and gui.Enabled then -- the moment you can afford it
			told[it.id] = true
			local shop = plr.PlayerGui:FindFirstChild("GearShopUI")
			if not (shop and shop.Enabled) then -- somebody who is looking at the Gear window can see it already
				K.toast("You can buy the " .. it.name, "It's waiting at the Gear shop.", K.GREEN)
				K.guide(gearPad(), "Gear shop")
			end
		end
		setGoal(have / it.price, have >= it.price and "Ready to buy" or K.fmt(have) .. " / " .. K.fmt(it.price), have >= it.price and K.GREEN or K.GOLD, 0.4)
	else
		local two = plr:GetAttribute("Page1Done") == true
		local n, all = plr:GetAttribute(two and "BookHybrids" or "BookCount") or 0, two and 30 or 20
		goalName.Text = two and "Hybrids" or "Coral Book"
		setGoal(n / all, n >= all and "Complete" or n .. " / " .. all, n >= all and K.GREEN or K.GOLD, 0.4)
	end
end
on({"TutorialStep", "InArena", "BookCount", "BookHybrids", "EventPanel"}, paintGoal)
task.spawn(function()
	plr:WaitForChild("leaderstats"):WaitForChild("Pearls").Changed:Connect(paintGoal)
	local o = plr:WaitForChild("Owned")
	o.ChildAdded:Connect(paintGoal)
	o.ChildRemoved:Connect(paintGoal)
	paintGoal()
end)

-- ================= menu buttons, each in the colour of the window it opens
local menu = new("Frame", root, {Name = "Menu", BackgroundTransparency = 1})
local buttons = {}
local function item(name, head, key, art, cb)
	local h = K.HEAD[head]
	local e = new("TextButton", menu, {Name = name, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = off(92, 90), BackgroundColor3 = h[2]:Lerp(K.INK, 0.5)})
	K.corner(e, 12)
	new("UIStroke", e, {Color = K.INK, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	local f = K.box(e, K.WHITE, 12, {Name = "Face", Size = UDim2.new(1, 0, 1, -6)})
	f.ClipsDescendants = true
	K.grad(f, h[1], h[2])
	K.edge(f, h[1]:Lerp(K.WHITE, 0.35), 1.5, 0.7)
	K.sprite(f, "glow", h[1]:Lerp(K.WHITE, 0.6), 0.4, {Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(1.3, 1.1)})
	local a = new("Frame", f, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = off(58, 54), ZIndex = 3})
	art(a, {Size = UDim2.fromScale(1, 1), ZIndex = 3})
	local s = new("UIScale", a)
	K.text(f, name, 16, nil, {Position = UDim2.new(0, 0, 1, -27), Size = UDim2.new(1, 0, 0, 22), TextXAlignment = K.MID, ZIndex = 4}, K.H)
	if key and not K.isTouch() then K.text(f, key, 12, nil, {Position = UDim2.new(1, -18, 0, 4), Size = off(14, 16), TextTransparency = 0.25, ZIndex = 4}) end
	e.MouseEnter:Connect(function() tw(s, 0.18, {Scale = 1.12}, BACK) end)
	e.MouseLeave:Connect(function() tw(s, 0.15, {Scale = 1}) tw(f, 0.1, {Position = UDim2.new()}) end)
	e.MouseButton1Down:Connect(function() tw(f, 0.05, {Position = off(0, 6)}) end)
	e.MouseButton1Up:Connect(function() tw(f, 0.1, {Position = UDim2.new()}) end)
	e.Activated:Connect(cb)
	buttons[#buttons + 1] = e
	return e
end
item("Store", "gold", "G", function(h, p) K.img(h, T.Images.store, p) end, function() openWin("Store") end)
item("Bag", "blue", "B", function(h, p) K.gear(h, "pouch", p, 0.94) end, function() openWin("Inventory") end).Name = "BagButton"
local book = item("Book", "sea", "K", function(h, p) K.coral(h, "reef_legendary", p, 0.94) end, function() openWin("Book") end)
local goals = item("Goals", "green", "J", function(h, p) K.img(h, T.Images.op_chest, p) end, function() openWin("Goals") end)
item("Settings", "slate", nil, function(h, p) K.img(h, T.Images.settings, p) end, function() openWin("Settings") end)
local bookTag = K.tag(book, "0/20", K.GOLD, {AnchorPoint = MID, Position = UDim2.new(1, 0, 0, 10), ZIndex = 6, BackgroundTransparency = 0.05}):FindFirstChildOfClass("TextLabel")
on({"BookCount", "BookHybrids", "Page1Done"}, function() bookTag.Text = plr:GetAttribute("Page1Done") and (plr:GetAttribute("BookHybrids") or 0) .. "/30" or (plr:GetAttribute("BookCount") or 0) .. "/20" end)
local badge = K.box(goals, K.HEAD.coral[1], 99, {Name = "Badge", AnchorPoint = MID, Position = UDim2.new(1, -4, 0, 8), Size = off(30, 30), ZIndex = 6, Visible = false})
K.edge(badge, K.WHITE, 2, 0.1)
goals.ZIndex = 2 -- on phones the buttons stand close together, and the next one must not cover the number
local badgeText = K.text(badge, "", 16, nil, {Size = UDim2.fromScale(1, 1), TextXAlignment = K.MID, ZIndex = 7}, K.H)
task.spawn(function() -- how many rewards are waiting
	while true do
		local n = 0
		if plr:GetAttribute("Loaded") then
			for _, g in G.List do local _, _, _, state = G.state(plr, g) if state == "ready" then n += 1 end end
			local secs, _, claimed = G.day(plr)
			if secs >= G.DaySeconds and not claimed then n += 1 end
		end
		if n > 0 and tostring(n) ~= badgeText.Text then badge.Size = off(44, 44) tw(badge, 0.4, {Size = off(30, 30)}, BACK) end
		badge.Visible, badgeText.Text = n > 0, tostring(n)
		task.wait(1)
	end
end)

-- ================= level
local level = K.plate(root, {Name = "Level", Size = off(270, 66)})
local lvBox = K.box(level, K.WHITE, 9, {Position = off(9, 9), Size = off(48, 48)})
K.grad(lvBox, Color3.fromRGB(255, 206, 92), Color3.fromRGB(196, 120, 24))
K.edge(lvBox, K.GOLD, 1.5, 0.5)
local lvText = K.text(lvBox, "1", 23, nil, {Size = UDim2.fromScale(1, 1), TextXAlignment = K.MID}, K.H)
local lvTitle = K.text(level, "", 16, nil, {Position = off(68, 8), Size = off(190, 22), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
local setXP = K.meter(level, K.GOLD, {Position = off(68, 33), Size = off(190, 24)}, 13)
on({"Level", "XP", "XPNeed"}, function()
	local l, x = plr:GetAttribute("Level") or 1, plr:GetAttribute("XP") or 0
	local need = plr:GetAttribute("XPNeed") or L.xpFor(l)
	local max = l >= L.MaxLevel
	lvText.Text = tostring(l)
	lvTitle.Text = L.titleFor(l).name
	setXP(max and 1 or x / need, max and "Max level" or K.fmt(x) .. " / " .. K.fmt(need), nil, 0.35)
end)
local rank = K.plate(root, {Name = "Rank", Size = off(118, 66), Visible = false}, K.HEAD.violet[1])
local rankArt = new("Frame", rank, {BackgroundTransparency = 1, Position = off(4, 5), Size = off(56, 56)})
local rankText = K.text(rank, "0", 20, nil, {Position = off(60, 12), Size = off(52, 24), TextXAlignment = K.MID}, K.H)
K.text(rank, "Ranked", 12, K.SOFT, {Position = off(60, 35), Size = off(52, 18), TextXAlignment = K.MID})
new("TextButton", rank, {Name = "Open", BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 8}).Activated:Connect(function() K.toggle("Ranked") end)
local rankShown = nil
on({"Level", "S_Trophies", "InArena"}, function()
	rank.Visible = (plr:GetAttribute("Level") or 1) >= RC.Level and plr:GetAttribute("InArena") ~= true
	if not rank.Visible then return end
	local t = plr:GetAttribute("S_Trophies") or 0
	local _, r = RC.rank(t)
	rankText.Text = tostring(t)
	if r.id ~= rankShown then rankShown = r.id rankArt:ClearAllChildren() K.badge(rankArt, r.id, {Size = UDim2.fromScale(1, 1)}) end
end)
local xpSum, xpToken = 0, 0
RS:WaitForChild("Remotes"):WaitForChild("XPGain").OnClientEvent:Connect(function(n) -- quick hits are added up into one number
	xpSum += n
	xpToken += 1
	local my = xpToken
	task.wait(0.35)
	if my ~= xpToken and xpSum < 40 then return end
	if xpSum > 0 and gui.Enabled and level.Visible then
		local up = level.AnchorPoint.Y == 1
		rise("+" .. K.fmt(xpSum) .. " XP", Color3.fromRGB(140, 226, 255), 18, level.Position + (up and off(-284, -40) or off(200, 74)), up and Vector2.new(1, 0) or Vector2.zero)
	end
	xpSum = 0
end)

-- ================= depth and zones
local ZONES = {{"The Shallows", 0, 40}, {"Twilight Walls", 40, 100}, {"Deep Trench", 100, 180}, {"Glow Caves", 180, 238}, {"The Bottom", 238, 1e9}}
local depth = K.plate(root, {Name = "Depth", AnchorPoint = Vector2.new(1, 0), Size = off(226, 392), Visible = false})
local depthText = K.text(depth, "0 m", 44, nil, {Position = off(18, 10), Size = UDim2.new(1, -36, 0, 54)}, K.H)
local zoneText = K.text(depth, "", 16, K.SOFT, {Position = off(18, 54), Size = UDim2.new(1, -30, 0, 24), Visible = false}, K.H)
local zoneList = new("Frame", depth, {Name = "Zones", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
local zones, zone, listMade = {}, 0, false
local function makeZones() -- five little reef scenes; phones never build them
	if listMade then return end
	listMade = true
	for i, z in ZONES do
		local q = K.scene(zoneList, i, {Position = off(12, 74 + (i - 1) * 61), Size = UDim2.new(1, -24, 0, 55)}, {r = 8, top = 0.9, bottom = 0.1, dust = 5, cz = 13, cy = 2.6, ly = 3})
		K.edge(q, K.LINE, 1.3, 0.4)
		local shade = K.box(q, K.INK, 8, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.42, ZIndex = 5})
		K.ring(q, false)
		q.Ring.UICorner.CornerRadius = UDim.new(0, 8)
		zones[i] = {q = q, shade = shade, t = K.text(q, z[1], 15, K.SOFT, {Position = UDim2.new(0, 12, 1, -28), Size = UDim2.new(1, -16, 0, 22), ZIndex = 6}, K.H)}
	end
end
local function setZone(i, force)
	if i == zone and not force then return end
	zone = i
	zoneText.Text = ZONES[i] and ZONES[i][1] or ""
	for k, z in zones do
		local here = k == i
		z.q.Ring.Visible = here
		z.shade.BackgroundTransparency = here and 1 or 0.42
		z.t.TextColor3 = here and K.WHITE or K.SOFT
	end
end

-- ================= air and health
local AIR = Color3.fromRGB(88, 206, 224)
local function vital(name, icon, color)
	local f = K.plate(root, {Name = name, AnchorPoint = Vector2.new(0.5, 1), Size = off(420, 50), Visible = false})
	K.img(f, icon, {Name = "Icon", Position = off(8, 6), Size = off(38, 38)})
	return f, K.meter(f, color, {Position = off(54, 9), Size = UDim2.new(1, -64, 0, 32)}, 16)
end
local air, setAir = vital("Air", T.Images.air, AIR)
local hp, setHp = vital("Health", T.Images.heart, Color3.fromRGB(238, 84, 96))
-- running out of air: the edges of the screen go dark and breathe
local dark = {}
do
	local g = new("ScreenGui", plr.PlayerGui, {Name = "AirWarning", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2})
	for i, d in {{0, 0, 1, 0.34, 90}, {0, 0.66, 1, 0.34, -90}, {0, 0, 0.26, 1, 0}, {0.74, 0, 0.26, 1, 180}} do
		local f = new("Frame", g, {Position = UDim2.fromScale(d[1], d[2]), Size = UDim2.fromScale(d[3], d[4]), BackgroundColor3 = Color3.fromRGB(2, 8, 22), BorderSizePixel = 0, BackgroundTransparency = 1})
		new("UIGradient", f, {Rotation = d[5], Transparency = NumberSequence.new(0, 1)})
		dark[i] = f
	end
end

-- ================= where everything goes
local function place()
	local phone, touch = K.isPhone(), K.isTouch()
	local k = scale.Scale
	local left, bar = K.topbar()
	if phone then
		-- top bar: pearls, bag, level, right of Roblox's own buttons. Second row: menu, goal, depth. Thumbs keep the rest.
		local x, y = left / k + 8, math.max(2, (bar / k - 58) / 2)
		pearls.Position, bag.Position = off(x, y), off(x + 184, y)
		level.AnchorPoint, level.Position, level.Size = Vector2.zero, off(x + 406, y - 4), off(270, 66)
		rank.AnchorPoint, rank.Position = Vector2.zero, off(x + 684, y - 4)
		local row = math.max(bar / k, y + 58) + 8
		menu.Position = off(16, row)
		for i, b in buttons do b.Position = off((i - 1) * 98, 0) end
		bookTag.Parent.AnchorPoint, bookTag.Parent.Position = Vector2.new(1, 0), UDim2.new(1, -3, 0, 3) -- the next button is right beside it
		goal.Position, goal.Size = off(16 + 5 * 98, row), off(math.clamp(K.view().X / k - 506 - 258, 330, 400), 50)
		depth.Size, depth.Position = off(226, 84), UDim2.new(1, -16, 0, row)
		depthText.TextSize, zoneText.Visible, zoneList.Visible = 38, true, false
	else
		local y = math.max(62, (bar + 4) / k)
		pearls.Position, bag.Position, goal.Position, goal.Size = off(24, y), off(210, y), off(24, y + 66), off(400, 50)
		menu.Position = touch and off(24, math.max(y + 128, K.view().Y / k / 2 - 260)) or UDim2.new(0, 24, 0.5, -196)
		for i, b in buttons do b.Position = off(0, (i - 1) * 98) end
		bookTag.Parent.AnchorPoint, bookTag.Parent.Position = MID, UDim2.new(1, 0, 0, 10)
		if touch then level.AnchorPoint, level.Position, rank.AnchorPoint, rank.Position = Vector2.zero, off(434, y - 4), Vector2.zero, off(712, y - 4) -- the jump button lives bottom right
		else level.AnchorPoint, level.Position, rank.AnchorPoint, rank.Position = Vector2.one, UDim2.new(1, -24, 1, -24), Vector2.one, UDim2.new(1, -302, 1, -24) end
		depth.Size, depth.Position = off(226, 392), UDim2.new(1, -24, 0, y)
		depthText.TextSize, zoneText.Visible, zoneList.Visible = 44, false, true
		makeZones()
	end
	setZone(zone, true)
end
K.onView(function() task.defer(place) end)
pcall(function() game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(place) end)
RS:GetAttributeChangedSignal("TestTouch"):Connect(place)

local airNow, hpNow, lowWas = 1, 1, false
RunService.Heartbeat:Connect(function(dt)
	local ch = plr.Character
	local r, hu = ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
	if not r or not hu then return end
	local d = math.max(0, math.floor(-r.Position.Y))
	local arena = plr:GetAttribute("InArena") == true
	local under = d > 1 and not arena
	if depth.Visible ~= under then depth.Visible = under end
	if under then
		depthText.Text = d .. " m"
		for i, z in ZONES do if d >= z[2] and d < z[3] then setZone(i) end end
	end
	local step = math.min(1, dt * 8)
	local b, max = plr:GetAttribute("Breath") or 1, plr:GetAttribute("MaxBreath") or 1
	local a = math.clamp(b / max, 0, 1)
	airNow += (a - airNow) * step
	local low = a < 0.25
	air.Visible = under or (a < 0.99 and not arena)
	if air.Visible then
		local secs = math.ceil(b)
		setAir(airNow, secs == 1 and "1 second of air" or secs .. " seconds of air", low ~= lowWas and (low and K.HEAD.coral[1] or AIR) or nil)
		lowWas = low
		air.Rotation = low and math.sin(os.clock() * 14) * 0.7 or 0
	end
	local warn = under and low and (1 - a / 0.25) * (0.75 + 0.25 * math.sin(os.clock() * 5)) or 0
	for _, f in dark do f.BackgroundTransparency += (1 - warn * 0.95 - f.BackgroundTransparency) * step end
	local h = math.clamp(hu.Health / hu.MaxHealth, 0, 1)
	hpNow += (h - hpNow) * step
	hp.Visible = arena and plr:GetAttribute("ArenaGame") ~= "rush" or h < 0.99
	if hp.Visible then setHp(hpNow, math.ceil(hu.Health) .. " health") end
	air.Position = UDim2.new(0.5, 0, 1, -134)
	hp.Position = UDim2.new(0.5, 0, 1, air.Visible and -190 or arena and -148 or -134)
	for _, f in {pearls, bag, level, menu} do f.Visible = not arena end
end)
task.spawn(function() -- hidden until the opening film is over
	local pg = plr.PlayerGui
	pg:WaitForChild("IntroGui", 4)
	while pg:FindFirstChild("IntroGui") do gui.Enabled = false task.wait(0.25) end
	gui.Enabled = true
end)
UIS.InputBegan:Connect(function(i, typing) if not typing and i.KeyCode == Enum.KeyCode.J and gui.Enabled then openWin("Goals") end end)
