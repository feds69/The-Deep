-- BattleUI: the card that asks you to join a battle (with the pot), the name of each game, the scores in between and the results.
-- The weapons, timer and knock-outs during a game are EventUI's. The server decides everything (ServerScriptService.Battle).
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local RS = game.ReplicatedStorage
local K = require(RS:WaitForChild("ReefKit"))
local B = require(RS:WaitForChild("BattleConfig"))
local Cat = require(RS:WaitForChild("CoralCatalog"))
local Ev = RS:WaitForChild("Remotes"):WaitForChild("Battle")
RS:WaitForChild("CoralTemplates")
local plr = Players.LocalPlayer
local new, tw, off = K.new, K.D.tw, UDim2.fromOffset
local MID, BACK = Vector2.new(0.5, 0.5), Enum.EasingStyle.Back
local ORDER = {Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5}
local REEF = {Common = "reef_common", Uncommon = "reef_uncommon", Rare = "reef_rare", Epic = "reef_epic", Legendary = "reef_legendary"}
local function now() return workspace:GetServerTimeNow() end
local function clock(s) s = math.max(0, math.ceil(s)) return string.format("%d:%02d", s // 60, s % 60) end

local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "BattleUI", ResetOnSpawn = false, DisplayOrder = 40, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = false})
local root, scale = K.layer(gui)
root.ZIndex = 2 -- over the dark screen between the games
task.spawn(function() -- not over the film at the start
	plr.PlayerGui:WaitForChild("IntroGui", 4)
	while plr.PlayerGui:FindFirstChild("IntroGui") do task.wait(0.25) end
	gui.Enabled = true
end)

local head = K.head

-- ================= the pot: a giant clam full of coral. A picture, not a count: the real numbers stand beside it
local LIGHT = {} -- the corals of each rarity that are made of few parts
for _, sp in Cat.Book do
	if sp.page == 1 then LIGHT[sp.rarity] = LIGHT[sp.rarity] or {} if not sp.id:find("^reef_") then table.insert(LIGHT[sp.rarity], sp.id) end end
end
local function potView(p, props)
	local v = new("ViewportFrame", nil, {BackgroundTransparency = 1, Ambient = Color3.fromRGB(148, 152, 172), LightColor = Color3.fromRGB(255, 250, 238), LightDirection = Vector3.new(0.6, -0.9, -0.7)})
	for k, x in props do v[k] = x end
	local cam = new("Camera", v, {FieldOfView = 23})
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 9.4, 23.4), Vector3.new(0, 3.4, 0))
	v.CurrentCamera = cam
	local clam = RS.ReefKit.Scenery:FindFirstChild("clam")
	if clam then local c = clam:Clone() c:PivotTo(CFrame.new(0, 0, 0)) c.Parent = v end
	v.Parent = p
	local items, rnd, run = {}, Random.new(7), nil
	local function add(rarity, high)
		local list = LIGHT[rarity]
		local t = RS.CoralTemplates:FindFirstChild(high and #items == 0 and REEF[rarity] or list[rnd:NextInteger(1, #list)])
		if not t then return end
		local m = t:Clone()
		for _, d in m:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") then d:Destroy() end end
		m:ScaleTo(m:GetScale() * (high and 3.1 or 2.3) / m:GetExtentsSize().Y)
		local cf, s = m:GetBoundingBox()
		m.Parent = v
		table.insert(items, high and 1 or #items + 1, {m = m, pivot = CFrame.new(0, s.Y / 2, 0) * cf:ToObjectSpace(m:GetPivot()), turn = rnd:NextNumber(0, 6.28), at = nil, high = high})
	end
	local function spot(i, n)
		local R = 0.9 + 2.3 * math.sqrt(n / 14)
		local r = R * math.sqrt((i - 0.6) / n)
		local a = i * 2.39996
		local y = 1.7 + (1 - (r / R) ^ 2) * (0.5 + 2 * n / 14)
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		return CFrame.new(out * r + Vector3.new(0, y, 0)) * CFrame.fromAxisAngle(Vector3.yAxis:Cross(out), 0.75 * r / 3.2)
	end
	local function step(dt)
		local busy = false
		local k = 1 - math.exp(-9 * dt)
		for i, e in items do
			local goal = spot(i, #items)
			e.at = e.at or goal + Vector3.new(0, 6 + i * 0.5, 0)
			if (e.at.Position - goal.Position).Magnitude > 0.02 then busy = true end
			e.at = e.at:Lerp(goal, k)
			e.m:PivotTo(e.at * CFrame.Angles(0, e.turn, 0) * e.pivot)
		end
		if not busy and run then run:Disconnect() run = nil end
	end
	return function(pot) -- fills up to the pot's size
		local own, high = 0, 0
		for _, e in items do if e.high then high += 1 else own += 1 end end
		for _ = high + 1, math.min(pot.high, 3) do add(pot.highRarity, true) end
		for _ = own + 1, math.min(pot.own, 12) do add(pot.ownRarity, false) end
		if not run then run = RunService.RenderStepped:Connect(step) end
	end
end

-- "8 Epic" with a picture of the coral
local function chip(p, props, rarity)
	local f = K.well(p, props)
	local col = rarity and K.RAR[rarity][1] or K.WHITE
	if rarity then K.coral(f, REEF[rarity], {Position = off(3, 3), Size = off(44, 44), ZIndex = f.ZIndex + 1}, 0.94) else K.pearl(f, 32, {AnchorPoint = MID, Position = UDim2.new(0, 25, 0.5, 0), ZIndex = f.ZIndex + 1}) end
	local n = K.text(f, "", 20, nil, {Position = off(50, 5), Size = UDim2.new(1, -54, 0, 22), ZIndex = f.ZIndex + 1}, K.H)
	K.text(f, rarity or "Pearls", 12, rarity and col or K.SOFT, {Position = off(50, 27), Size = UDim2.new(1, -52, 0, 17), ZIndex = f.ZIndex + 1})
	return f, n
end

-- ================= the card
local lob = nil -- {id, endsAt, who, pot, yes, no}
local card, parts, mode
local CARD, STRIP = Vector2.new(640, 262), Vector2.new(470, 64)
local function answer(yes)
	if not lob or lob.no or lob.yes == yes then return end
	lob.yes, lob.no = yes, not yes
	Ev:FireServer(yes)
	K.sfx(yes and "success" or "close")
end
local function place(size) -- top middle. On phones between the menu and the depth, or under the menu
	local _, bar = K.topbar()
	local x, y, k, v = 0, K.isTouch() and K.below() or 64, scale.Scale, K.view()
	if K.current then y = 10
	elseif K.isPhone() then
		local left, right = 306, v.X - 156
		if right - left >= size.X * k then x, y = ((left + right) / 2 - v.X / 2) / k, bar / k + 8 else y = (bar + 68) / k end
	end
	return UDim2.new(0.5, x, 0, y)
end
local function away()
	local c = card
	card, mode = nil, nil
	plr:SetAttribute("EventPanel", nil)
	if not c then return end
	tw(c, 0.3, {Position = UDim2.new(0.5, c.Position.X.Offset, 0, -CARD.Y - 40)}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	game.Debris:AddItem(c, 0.4)
end
local function heads(p, props, max)
	local f = new("Frame", p, {BackgroundTransparency = 1})
	for k, x in props do f[k] = x end
	local shown = ""
	return function(who)
		local key = ""
		for i, w in who do key ..= w.uid .. "," end
		if key == shown then return end
		shown = key
		f:ClearAllChildren()
		for i, w in who do
			if i > max then break end
			local h = head(f, w.uid, {Position = off((i - 1) * 27, 0), Size = off(36, 36), ZIndex = f.ZIndex + i})
			if i == #who then local s = new("UIScale", h, {Scale = 0.3}) tw(s, 0.35, {Scale = 1}, BACK) end
		end
	end
end
local function whoText(who, yes)
	local n = #who
	if n == 0 then return "Nobody has joined yet" end
	if yes then return n == 1 and "You're the first one in" or "You and " .. (n == 2 and "1 more diver" or n - 1 .. " more divers") end
	return n == 1 and who[1].name .. " is in" or n .. " divers are in"
end
local function build(kind)
	local small = kind ~= "card"
	local size = small and STRIP or CARD
	local first = card == nil
	if card then card:Destroy() end
	local pos = place(size)
	card = K.plate(root, {Name = "BattleCard", AnchorPoint = Vector2.new(0.5, 0), Position = first and UDim2.new(0.5, pos.X.Offset, 0, -size.Y - 40) or pos, Size = off(size.X, size.Y), Active = true, BackgroundTransparency = 0}, K.HEAD.pink[1])
	card.ClipsDescendants = true
	mode = kind
	parts = {}
	if small then
		K.box(card, K.WHITE, 12, {Size = UDim2.new(0, 8, 1, 0)}).BackgroundColor3 = K.HEAD.pink[1]
		local x = kind == "in" and 128 or 208
		K.text(card, kind == "in" and "You're in the battle" or "Battle", 20, nil, {Position = off(24, 8), Size = UDim2.new(1, -x - 100, 0, 26)}, K.H)
		parts.who = K.text(card, "", 14, K.SOFT, {Position = off(24, 34), Size = UDim2.new(1, -x - 100, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd})
		parts.time = K.text(card, "", 24, K.GOLD, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -x - 8, 0, 0), Size = UDim2.new(0, 70, 1, -4), TextXAlignment = K.MID}, K.H)
		if kind == "in" then K.button(card, "Leave", K.QUIET, {Name = "No", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = off(108, 44)}, function() answer(false) end, 17)
		else
			K.button(card, "Join", K.HEAD.coral[1], {Name = "Yes", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -92, 0.5, 0), Size = off(108, 44)}, function() answer(true) end, 18)
			K.button(card, "No", K.QUIET, {Name = "No", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = off(72, 44)}, function() answer(false) end, 17)
		end
	else
		local left = K.scene(card, ORDER[lob.pot.ownRarity], {Position = off(9, 9), Size = off(236, CARD.Y - 18)}, {r = 9, seed = 4, bottom = 0.55, dust = 14})
		K.edge(left, K.LINE, 1.5, 0.3)
		parts.fill = potView(left, {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02), Size = off(250, 226), ZIndex = 6})
		K.tag(left, "The pot", K.WHITE, {Position = off(9, 9), ZIndex = 8})
		K.text(card, "Battle", 30, nil, {Position = off(260, 9), Size = off(200, 36)}, K.H)
		parts.time = K.text(card, "", 28, K.GOLD, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 9), Size = off(100, 36), TextXAlignment = K.RIGHT}, K.H)
		local pot = lob.pot
		local list = pot.high > 0 and {pot.ownRarity, pot.highRarity, false} or {pot.ownRarity, false}
		local w = (366 - 7 * (#list - 1)) / #list
		for i, r in list do
			local _, t = chip(card, {Position = off(260 + (i - 1) * (w + 7), 50), Size = off(w, 50)}, r or nil)
			parts[i == 1 and "own" or r and "high" or "pearls"] = t
		end
		K.text(card, "3 short games. The better you do, the more of the pot is yours.", 15, K.SOFT, {Position = off(260, 105), Size = off(366, 40), TextWrapped = true})
		parts.heads = heads(card, {Position = off(260, 149), Size = off(200, 36)}, 5)
		parts.who = K.text(card, "", 15, nil, {Position = off(260, 149), Size = off(366, 36), TextTruncate = Enum.TextTruncate.AtEnd})
		local join, jf = K.button(card, "Join", K.HEAD.coral[1], {Name = "Yes", Position = off(260, 192), Size = off(228, 56)}, function() answer(true) end, 22)
		local no, nf = K.button(card, "No", K.QUIET, {Name = "No", Position = off(496, 192), Size = off(130, 56)}, function() answer(false) end, 20)
		if not K.isTouch() then
			for f, key in {[jf] = "Y", [nf] = "N"} do K.text(f, key, 13, nil, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = off(16, 20), TextTransparency = 0.25, TextXAlignment = K.MID, ZIndex = 4}, K.H) end
		end
		-- a soft shine runs over the button, so the eye finds it
		task.spawn(function()
			while join.Parent do
				local s = K.box(jf, K.WHITE, 0, {AnchorPoint = MID, Position = UDim2.fromScale(-0.2, 0.5), Size = UDim2.new(0, 34, 2, 0), Rotation = 18, BackgroundTransparency = 0.72, ZIndex = 2})
				jf.ClipsDescendants = true
				tw(s, 0.9, {Position = UDim2.fromScale(1.2, 0.5)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(1)
				s:Destroy()
				task.wait(2.2)
			end
		end)
	end
	plr:SetAttribute("EventPanel", true)
	if first then
		tw(card, 0.45, {Position = pos}, BACK, Enum.EasingDirection.Out)
		K.D.ui("open")
	end
end
local function paint()
	if not lob or not card then return end
	local pot, who = lob.pot, lob.who
	parts.time.Text = clock(lob.endsAt - now())
	parts.who.Text = whoText(who, lob.yes)
	if mode == "card" then
		parts.own.Text = pot.own .. "x"
		if parts.high then parts.high.Text = pot.high .. "x" end
		parts.pearls.Text = K.fmt(pot.pearls)
		parts.heads(who)
		parts.who.Position = off(260 + (#who > 0 and math.min(#who, 5) * 27 + 20 or 0), 149)
		parts.fill(pot)
	end
end
local function closeLobby() lob = nil away() end
RunService.Heartbeat:Connect(function()
	if not lob then return end
	if now() > lob.endsAt + 4 or plr:GetAttribute("InArena") then closeLobby() return end
	if lob.no then if card then away() end return end
	local want = lob.yes and "in" or (K.current or K.isPhone() and now() - lob.since > 10) and "small" or "card" -- on a phone the big card makes room after 10 seconds
	if want ~= mode then build(want) paint() end
	local t = clock(lob.endsAt - now())
	if parts.time.Text ~= t then
		parts.time.Text = t
		if lob.endsAt - now() < 5.5 then parts.time.TextColor3 = K.HEAD.coral[1] K.D.sfx("hover") end
	end
end)
K.onView(function() if card then card.Position = place(mode == "card" and CARD or STRIP) end end)
UIS.InputBegan:Connect(function(i, busy)
	if busy or not lob or lob.no or lob.yes or UIS:GetFocusedTextBox() then return end
	if i.KeyCode == Enum.KeyCode.Y or i.KeyCode == Enum.KeyCode.DPadUp then answer(true)
	elseif i.KeyCode == Enum.KeyCode.N or i.KeyCode == Enum.KeyCode.DPadDown then answer(false) end
end)

-- ================= the name of the game, on a dark screen while you travel and then along the bottom
local veil = K.box(gui, K.INK, 0, {Name = "Veil", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 1})
local title = new("Frame", root, {Name = "Title", BackgroundTransparency = 1, AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = off(900, 170), Visible = false, ZIndex = 3})
local tStep = K.text(title, "", 20, K.GOLD, {Size = UDim2.new(1, 0, 0, 28), TextXAlignment = K.MID, ZIndex = 3}, K.H)
local tName = K.text(title, "", 60, nil, {Position = off(0, 30), Size = UDim2.new(1, 0, 0, 74), TextXAlignment = K.MID, ZIndex = 3}, K.H)
local tHow = K.text(title, "", 21, nil, {Position = off(0, 108), Size = UDim2.new(1, 0, 0, 30), TextXAlignment = K.MID, ZIndex = 3})
local tScale = new("UIScale", title)
local titleId = 0
local function fadeTitle(t) for _, l in {tStep, tName, tHow} do tw(l, 0.3, {TextTransparency = t}) tw(l:FindFirstChildOfClass("UIStroke"), 0.3, {Transparency = t == 0 and 0.08 or 1}) end end
local function showGame(m)
	titleId += 1
	local id = titleId
	local g = B.Games[m.i]
	tStep.Text = m.step or "Game " .. m.i .. " of " .. #B.Games
	tName.Text = m.name or g.name
	tHow.Text = m.how or m.solo and g.solo or g.how
	veil.Visible, title.Visible = true, true
	tw(veil, 0.25, {BackgroundTransparency = 0})
	title.Position = UDim2.fromScale(0.5, 0.5)
	tScale.Scale = 0.85
	tw(tScale, 0.4, {Scale = 1}, BACK)
	fadeTitle(0)
	K.D.ui("open")
	task.wait(1.9)
	if id ~= titleId then return end
	tw(veil, 0.5, {BackgroundTransparency = 1})
	tw(title, 0.5, {Position = UDim2.fromScale(0.5, K.isPhone() and 0.72 or 0.74)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	tw(tScale, 0.5, {Scale = 0.72})
	task.wait(3)
	if id ~= titleId then return end
	fadeTitle(1)
	task.wait(0.4)
	if id == titleId then title.Visible = false veil.Visible = false end
end
local function dropVeil() titleId += 1 title.Visible = false tw(veil, 0.4, {BackgroundTransparency = 1}) task.delay(0.45, function() if not title.Visible then veil.Visible = false end end) end

local ask = RS:FindFirstChild("BattleTitle") or new("BindableEvent", RS, {Name = "BattleTitle"}) -- Ranked shows its name the same way
ask.Event:Connect(showGame)

-- ================= scores
local PLACE = {"1st", "2nd", "3rd"}
local function placeName(i) return PLACE[i] or i .. "th" end
local METAL = {K.GOLD, Color3.fromRGB(206, 216, 236), Color3.fromRGB(222, 142, 88)}
local function medals(p, n, props) -- up to three gold discs
	local f = new("Frame", p, {BackgroundTransparency = 1})
	for k, x in props do f[k] = x end
	for i = 1, 3 do
		local d = K.box(f, K.WHITE, 99, {Position = off((i - 1) * 40, 0), Size = off(32, 32), ZIndex = f.ZIndex + 1})
		if i <= n then
			K.grad(d, Color3.fromRGB(255, 226, 130), Color3.fromRGB(206, 126, 24)) K.edge(d, K.GOLD, 2, 0.1)
			K.box(d, Color3.fromRGB(255, 240, 190), 99, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 0.45, ZIndex = f.ZIndex + 2})
			local s = new("UIScale", d, {Scale = 0}) task.delay(0.25 + i * 0.22, function() tw(s, 0.35, {Scale = 1}, BACK) K.sfx("press") end)
		else K.grad(d, K.QUIET:Lerp(K.INK, 0.5), K.PANEL) K.edge(d, K.LINE, 2, 0.2) end
	end
	return f
end
local function board(p, rows, x, y, w, room, plus)
	local h = math.min(58, math.floor(room / math.max(#rows, 1)))
	for i, r in rows do
		if i * h > room + 1 then break end
		local me = r.uid == plr.UserId
		local f = K.well(p, {Position = off(x, y + (i - 1) * h), Size = off(w, h - 7)})
		if me then f.BackgroundColor3 = Color3.fromRGB(58, 44, 22) K.edge(f, K.GOLD, 2, 0.2) end
		K.text(f, tostring(i), 22, METAL[i] or K.SOFT, {Size = off(46, h - 7), TextXAlignment = K.MID}, K.H)
		head(f, r.uid, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 48, 0.5, 0), Size = off(h - 17, h - 17)})
		K.text(f, me and "You" or r.name, 19, me and K.GOLD or nil, {Position = off(h + 44, 0), Size = UDim2.new(1, -h - 200, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
		if plus and r.got > 0 then K.text(f, "+" .. r.got, 18, K.GREEN, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -84, 0, 0), Size = UDim2.new(0, 60, 1, 0), TextXAlignment = K.RIGHT}, K.H) end
		local n = K.text(f, tostring(plus and r.points - r.got or r.points), 23, nil, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), Size = UDim2.new(0, 60, 1, 0), TextXAlignment = K.RIGHT}, K.H)
		if plus and r.got > 0 then
			task.delay(0.6, function() for v = r.points - r.got + 1, r.points do if not n.Parent then return end n.Text = tostring(v) task.wait(0.05) end end)
		end
	end
	return h
end

local win
local function window(name, titleText, colour, w, h)
	if win then win.close(true) win.gui:Destroy() end
	win = K.window(name, titleText, colour, w, h)
	win.top.Close.Visible = false -- it goes by itself, and a click in the heat of the game must not close it
	local close, W = win.close, win
	W.close = function(quiet) if quiet ~= nil then close(quiet) end end
	win.gui.DisplayOrder = 38
	return win
end
local function showBoard(m)
	dropVeil()
	local g = B.Games[m.i]
	if m.solo then
		local W = window("BattleScores", g.name, "pink", 560, 250)
		local r = m.rows[1]
		local did = m.i == 3 and (r.got > 0 and "Coral smashed" or "It held out") or m.i == 1 and (r.did == 1 and "1 coral" or r.did .. " corals") or r.did .. " fish"
		K.text(W.panel, did, 34, nil, {Position = off(0, 96), Size = UDim2.new(1, 0, 0, 44), TextXAlignment = K.MID}, K.H)
		medals(W.panel, r.got, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 152), Size = off(112, 32)})
		K.text(W.panel, m.last and "Now the pot is counted" or "Next: " .. B.Games[m.i + 1].name, 17, K.SOFT, {Position = off(0, 200), Size = UDim2.new(1, 0, 0, 26), TextXAlignment = K.MID})
		W.open()
		return
	end
	local n = math.min(#m.rows, 8)
	local h = math.min(58, math.floor(440 / n))
	local W = window("BattleScores", m.last and "Final scores" or "Scores after game " .. m.i, "pink", 640, 108 + n * h + 46)
	board(W.panel, m.rows, 24, 96, 592, n * h, true)
	K.text(W.panel, m.last and "Now the pot is shared out" or "Next: " .. B.Games[m.i + 1].name, 17, K.SOFT, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -10), Size = UDim2.new(1, 0, 0, 28), TextXAlignment = K.MID})
	W.open()
end
local function showEnd(m)
	dropVeil()
	local first = m.place == 1 and not m.solo
	local lw = m.solo and 592 or 610
	local W = window("BattleResult", first and "You won the battle" or "Battle over", first and "gold" or "pink", m.solo and lw + 48 or lw + 430, 484)
	local p = W.panel
	-- your share, with the pearls and the XP
	local left = K.scene(p, 1 + math.min(4, ORDER[(m.got.corals[1] and Cat.ById[m.got.corals[1].id].rarity) or "Common"] - 1), {Position = off(24, 96), Size = off(lw, 170)}, {r = 12, seed = 9, bottom = 0.25, dust = 16})
	K.edge(left, first and K.GOLD or K.LINE, 2, 0.3)
	if m.solo then
		K.text(left, m.medals .. " of 9 medals", 40, nil, {Position = off(26, 16), Size = off(420, 50), ZIndex = 6}, K.H)
	else
		K.text(left, placeName(m.place), 60, METAL[m.place] or K.WHITE, {Position = off(26, 6), Size = off(260, 68), ZIndex = 6}, K.H)
	end
	K.text(left, "You get " .. m.share .. "% of the pot", 22, nil, {Position = off(27, 76), Size = off(420, 32), ZIndex = 6}, K.H)
	local fill = potView(left, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, 2), Size = off(214, 176), ZIndex = 5})
	local function land(f, i) -- one after the other
		local s = new("UIScale", f, {Scale = 0})
		task.delay(0.3 + i * 0.16, function() tw(s, 0.35, {Scale = 1}, BACK) K.sfx("press") end)
	end
	local list = m.got.corals
	local n, z = #list, 10
	local function prize(i, art)
		local f = K.well(left, {AnchorPoint = MID, Position = off(26 + 70 + (i - 1) * 150, 138), Size = off(140, 42), ZIndex = 6})
		art(f)
		land(f, n + i)
		return K.text(f, "", 20, nil, {Position = off(46, 0), Size = UDim2.new(1, -50, 1, 0), ZIndex = 8}, K.H)
	end
	local mt = prize(1, function(f) K.pearl(f, 30, {AnchorPoint = MID, Position = UDim2.new(0, 24, 0.5, 0), ZIndex = 7}) end)
	local xt = prize(2, function(f) K.text(f, "XP", 18, K.GOLD, {Size = off(46, 42), TextXAlignment = K.MID, ZIndex = 7}, K.H) end)
	xt.Text = "+" .. K.fmt(m.got.xp)
	-- your corals: one card for each kind
	local show = {own = 0, high = 0, ownRarity = "Common", highRarity = "Common"}
	local w = math.min(197, (lw - z * (n - 1)) / n)
	local x0 = 24 + (lw - n * w - (n - 1) * z) / 2
	for i, c in list do
		local sp = Cat.ById[c.id]
		local f = K.card(p, sp.rarity, sp.name, function(b, q) return K.coral(b, c.id, q, 0.9) end, {props = {AnchorPoint = Vector2.new(0.5, 0), Position = off(x0 + (i - 1) * (w + z) + w / 2, 282), Size = off(w, 176)}, ns = n > 4 and 13 or 15, vy = 0.4, vh = 0.56})
		f.Active = false
		K.count(f, c.n)
		land(f, i)
		if i == 1 and list[2] and sp.rarity ~= Cat.ById[list[2].id].rarity then show.high, show.highRarity = c.n, sp.rarity else show.own += c.n show.ownRarity = sp.rarity end
	end
	fill(show)
	if not m.solo then
		K.text(p, "Final scores", 18, K.SOFT, {Position = off(lw + 46, 92), Size = off(300, 26)})
		board(p, m.rows, lw + 44, 120, 362, 340, false)
	end
	W.open()
	K.sfx("success")
	if first then task.delay(0.3, function() if left.Parent then K.burst(left, UDim2.fromScale(0.2, 0.4), {K.GOLD, K.HEAD.coral[1], K.WHITE, K.RAR.Rare[1]}, 34, 320) end end) end
	local v = new("NumberValue", p, {Value = 0})
	mt.Text = "+0"
	v.Changed:Connect(function(x) mt.Text = "+" .. K.fmt(x + 0.5) end)
	task.delay(0.6 + n * 0.16, function() tw(v, 1, {Value = m.got.pearls}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end)
end

-- ================= messages
Ev.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" then return end
	if m.t == "lobby" then
		if not lob or lob.id ~= m.id then lob = {id = m.id, since = now()} end
		lob.endsAt, lob.who, lob.pot = m.endsAt, m.who, m.pot
		if m.you then lob.yes, lob.no = true, false end
		paint()
	elseif m.t == "go" then
		closeLobby()
	elseif m.t == "closed" then
		if lob and lob.yes then K.toast("The battle started without you", "You have to be in the water or on the island.", K.HEAD.coral[1]) end
		closeLobby()
	elseif m.t == "game" then
		if win then win.close(true) end
		showGame(m)
	elseif m.t == "board" then showBoard(m)
	elseif m.t == "end" then showEnd(m) end
end)
plr:GetAttributeChangedSignal("InArena"):Connect(function() if not plr:GetAttribute("InArena") then dropVeil() if win then win.close(false) end end end)
