-- DistrictUI: the Workbench, Cauldron, Daily Wheel and Ferry windows, Coral Rush, trade invites and the sailing fade.
-- The server (Districts) decides everything; this only shows it. Breed and Trade are in BreedTradeUI.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game.ReplicatedStorage
local plr = Players.LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local Cat = require(RS:WaitForChild("CoralCatalog"))
local R = RS:WaitForChild("Remotes")
local Fn, Ev = R:WaitForChild("District"), R:WaitForChild("DistrictEvt")
local GearModels = RS:WaitForChild("GearModels")
RS:WaitForChild("CoralTemplates")
local new, tw, off = K.new, K.D.tw, UDim2.fromOffset
local RED = K.RAR.Mythic[1]
local MID = Vector2.new(0.5, 0.5)

local function clock(s)
	s = math.max(0, math.floor(s))
	if s >= 3600 then return string.format("%dh %02dm", s // 3600, s % 3600 // 60) end
	return string.format("%d:%02d", s // 60, s % 60)
end

-- ================= pictures of crafted items and potions
local ART = { -- rarity colour, model, turn, tilt
	net = {"Uncommon", "net"}, valve = {"Rare", "craft_valve", -24, 0}, lens = {"Legendary", "craft_lens", -8, 0},
	pearl = {"Mythic", "potion_pearl", 0, -8}, xp = {"Uncommon", "potion_xp", 0, 8}, air = {"Rare", "potion_air", 0, -8},
}
local function art(p, id, props, zoom)
	local a = ART[id]
	if id == "net" then return K.gear(p, "net", props, zoom or 0.94) end
	return K.item(p, GearModels:FindFirstChild(a[2]), a[3], props, a[4], zoom or 0.94)
end

-- ================= WORKBENCH and CAULDRON
local function recipes(id, guiName, title, head, kind, line, verb)
	return K.win(id, guiName, title, head, 960, 600, function(W)
		local p, busy, run, refresh = W.panel, false, 0, nil
		K.wallet(W.top)
		K.text(p, line, 17, K.SOFT, {Position = off(24, 88), Size = off(900, 28)})
		local holder = new("Frame", p, {Name = "Cards", BackgroundTransparency = 1, Position = off(20, 122), Size = off(920, 462)})

		local function row(card, y, icon, sp, have, need, money)
			local q = K.well(card, {Position = off(14, y), Size = off(268, 40), ZIndex = 5})
			icon(q)
			K.text(q, sp and sp.name or "Pearls", 15, nil, {Position = off(50, sp and 3 or 0), Size = off(128, sp and 20 or 40), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7})
			if sp then K.text(q, sp.rarity, 13, K.RAR[sp.rarity][1], {Position = off(50, 20), Size = off(128, 17), ZIndex = 7}) end
			K.text(q, money and K.fmt(need) or have .. " / " .. need, 17, have >= need and K.GREEN or K.HEAD.coral[1]:Lerp(K.WHITE, 0.25),
				{AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = off(110, 40), TextXAlignment = K.RIGHT, ZIndex = 7}, K.H)
			return have >= need
		end

		local function card(i, r, my)
			local rar = ART[r.id][1]
			local b = K.box(holder, K.WHITE, 12, {Name = r.id, Position = off((i - 1) * 312, 0), Size = off(296, 462)})
			local c = K.back(b, rar, 12, true)
			K.edge(b, c[1], 2, 0.4)
			art(b, r.id, {Name = "Art", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = off(200, 148), ZIndex = 3})
			K.shade(b, 330)
			K.text(b, r.name, 22, nil, {Position = off(18, 164), Size = off(262, 28), ZIndex = 5}, K.H)
			K.text(b, r.desc, 16, K.SOFT, {Position = off(18, 192), Size = off(262, 44), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5})
			local can, y = true, 242
			table.sort(r.cost, function(x, z) return x.id < z.id end)
			for _, e in r.cost do
				local sp = Cat.ById[e.id]
				can = row(b, y, function(q) K.coral(q, e.id, {Position = off(4, 1), Size = off(40, 38), ZIndex = 7}, 0.94) end, sp, e.have, e.n) and can
				y += 45
			end
			can = row(b, y, function(q) K.pearl(q, 24, {AnchorPoint = MID, Position = UDim2.new(0, 24, 0.5, 0), ZIndex = 7}) end, nil, K.pearls(), r.pearls, true) and can
			local full = kind == "craft" and r.level >= r.max
			if kind == "craft" then
				K.tag(b, full and "Finished" or r.level .. " of " .. r.max, full and K.GREEN or K.WHITE, {Position = off(14, 14), ZIndex = 6})
			elseif r.left > 0 then
				local t = K.tag(b, clock(r.left) .. " left", K.GREEN, {Position = off(14, 14), ZIndex = 6}):FindFirstChildOfClass("TextLabel")
				local ends = os.clock() + r.left
				task.spawn(function() while run == my and t.Parent do t.Text = clock(ends - os.clock()) .. " left" if os.clock() > ends then refresh() break end task.wait(1) end end)
			end
			K.button(b, full and "Finished" or kind == "brew" and r.left > 0 and "Brew more" or verb, (full or not can) and K.QUIET or K.HEAD[head][1],
				{Name = "Go", Position = off(14, 388), Size = off(268, 62), ZIndex = 6}, function()
					if busy or full then return end
					busy = true
					local ok, res = Fn:InvokeServer(kind, r.id)
					busy = false
					if ok then
						K.sfx("Buy")
						K.toast(r.name, kind == "craft" and "Built. It works on every dive from now on." or "Brewed. It's working now.", K.GREEN)
						refresh()
						K.burst(holder, off((i - 1) * 312 + 148, 90), {c[1], K.WHITE, K.GOLD}, 22, 190)
					else
						K.toast("Not yet", tostring(res), RED)
					end
				end, 23)
		end

		refresh = function()
			run += 1
			local my = run
			local ok, data = Fn:InvokeServer("recipes")
			if my ~= run then return end
			K.wipe(holder)
			if not ok then K.text(holder, tostring(data), 20, K.SOFT, {Size = UDim2.fromScale(1, 1), TextXAlignment = K.MID}) return end
			for i, r in data[kind] do card(i, r, my) end
		end
		W.onClose = function() run += 1 end
		return refresh
	end)
end
local Craft = recipes("Craft", "WorkbenchUI", "Workbench", "copper", "craft", "Turn coral into gear upgrades that stay with you forever.", "Build")
local Brew = recipes("Brew", "CauldronUI", "Cauldron", "green", "brew", "Potions last 10 minutes. Brew the same one again to add more time.", "Brew")

-- ================= DAILY WHEEL
local WHEEL = {K.RAR.Rare, K.RAR.Legendary, K.RAR.Uncommon, K.RAR.Mythic, {Color3.fromRGB(92, 226, 220), Color3.fromRGB(18, 122, 128), Color3.fromRGB(6, 44, 52)}, K.RAR.Epic, {Color3.fromRGB(255, 132, 112), Color3.fromRGB(196, 54, 56), Color3.fromRGB(70, 14, 22)}}
local function prizeArt(p, kind, id, size, props)
	if kind == "tonic" then return art(p, "pearl", props) elseif kind == "draught" then return art(p, "xp", props) elseif kind == "coral" then return K.coral(p, id, props, 0.94) end
	local f = new("Frame", p, {BackgroundTransparency = 1})
	for k, v in props do f[k] = v end
	if kind == "xp" then
		K.text(f, "XP", size * 0.62, nil, {Size = UDim2.fromScale(1, 1), TextXAlignment = K.MID, ZIndex = f.ZIndex + 1}, K.H)
	else
		for i, o in (kind == "jackpot" and {{-0.24, 0.14, 0.62}, {0.26, 0.16, 0.56}, {0, -0.16, 0.72}} or {{0, 0, 0.84}}) do
			K.pearl(f, size * o[3], {AnchorPoint = MID, Position = UDim2.fromScale(0.5 + o[1], 0.5 + o[2]), ZIndex = f.ZIndex + i * 3})
		end
	end
	return f
end
local function wheelDisc(p, n) -- the coloured disc: thin wedges in a viewport, lighter band outside, darker inside
	local v = new("ViewportFrame", p, {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = K.WHITE, LightColor = Color3.new(), ZIndex = 3})
	local SUB, RADIUS = 5, 5
	local step = math.pi * 2 / (n * SUB)
	local function sector(a, r, z, color)
		local h = r * math.tan(step / 2) + 0.012
		local out, side = Vector3.new(math.sin(a), math.cos(a), 0), Vector3.new(math.cos(a), -math.sin(a), 0)
		for k = -1, 1, 2 do
			new("WedgePart", v, {Anchored = true, Size = Vector3.new(0.05, h, r), Color = color, Material = Enum.Material.SmoothPlastic,
				CFrame = CFrame.fromMatrix(side * k * h / 2 + out * r / 2 + Vector3.new(0, 0, z), Vector3.new(0, 0, k), side * k, out)})
		end
	end
	for i = 1, n do
		local c = WHEEL[(i - 1) % #WHEEL + 1]
		for k = 0, SUB - 1 do
			local a = ((i - 1) * SUB + k - SUB / 2 + 0.5) * step
			sector(a, RADIUS + 0.34, -0.2, k % 1 == 0 and Color3.fromRGB(255, 206, 104) or K.GOLD)
			sector(a, RADIUS + 0.12, -0.12, Color3.fromRGB(120, 66, 20))
			sector(a, RADIUS, 0, c[2]:Lerp(c[1], 0.22))
			sector(a, RADIUS * 0.56, 0.1, c[2]:Lerp(c[3], 0.35))
		end
		local e = ((i - 1) * SUB - SUB / 2) * step
		local out = Vector3.new(math.sin(e), math.cos(e), 0)
		new("Part", v, {Anchored = true, Size = Vector3.new(0.07, RADIUS, 0.05), Color = Color3.fromRGB(255, 226, 160), Material = Enum.Material.SmoothPlastic, CFrame = CFrame.new(out * RADIUS / 2 + Vector3.new(0, 0, 0.2)) * CFrame.Angles(0, 0, -e)})
	end
	local cam = new("Camera", v, {FieldOfView = 20})
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0, (RADIUS + 0.4) / math.tan(math.rad(10))), Vector3.zero)
	v.CurrentCamera = cam
	local function ring(d, t, a, b, z)
		local r = K.box(p, K.WHITE, 999, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = off(d, d), BackgroundTransparency = 1, ZIndex = z})
		local s = new("UIStroke", r, {Color = K.WHITE, Thickness = t, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
		new("UIGradient", s, {Rotation = 90, Color = ColorSequence.new(a, b)})
	end
	ring(432, 18, Color3.fromRGB(255, 226, 140), Color3.fromRGB(196, 112, 28), 4)
	ring(424, 4, Color3.fromRGB(110, 58, 18), Color3.fromRGB(74, 36, 12), 4)
	for i = 0, n * 3 - 1 do -- little lights
		local a = (i + 0.5) / (n * 3) * math.pi * 2
		K.box(p, i % 3 == 1 and Color3.fromRGB(255, 250, 226) or Color3.fromRGB(255, 176, 120), 99, {AnchorPoint = MID, Position = UDim2.new(0.5, math.sin(a) * 225, 0.5, -math.cos(a) * 225), Size = off(8, 8), ZIndex = 5})
	end
end

K.win("Wheel", "WheelUI", "Daily wheel", "violet", 960, 600, function(W)
	local p, busy, run, prizes, spinAt = W.panel, false, 0, nil, 0
	K.sprite(p, "glow", K.HEAD.violet[1], 0.5, {Position = off(262, 344), Size = off(500, 500)})
	local disc = new("Frame", p, {Name = "Disc", AnchorPoint = MID, Position = off(262, 344), Size = off(468, 468), BackgroundTransparency = 1, ZIndex = 3})
	local labels = new("Frame", disc, {Name = "Labels", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5})
	local hub = K.box(p, K.WHITE, 99, {AnchorPoint = MID, Position = off(262, 344), Size = off(92, 92), ZIndex = 20})
	K.grad(hub, Color3.fromRGB(255, 222, 130), Color3.fromRGB(186, 104, 24))
	K.edge(hub, Color3.fromRGB(255, 236, 180), 3, 0.2)
	K.pearl(hub, 50, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), ZIndex = 21})
	local tip = K.box(p, K.WHITE, 7, {Name = "Tip", AnchorPoint = MID, Position = off(262, 112), Size = off(40, 40), Rotation = 45, ZIndex = 22})
	K.grad(tip, Color3.fromRGB(255, 128, 112), Color3.fromRGB(176, 36, 52), 45)
	K.edge(tip, K.WHITE, 2.5, 0.1)
	local side = K.scene(p, 4, {Position = off(524, 98), Size = off(416, 486)}, {r = 12, top = 0.35, bottom = 0.05, dust = 26, seed = 9})
	K.edge(side, K.HEAD.violet[1], 2, 0.4)
	local stage = new("Frame", side, {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6})

	local function say(big, small, y)
		K.text(stage, big, 30, nil, {Position = off(16, y or 22), Size = off(384, 78), TextWrapped = true, TextXAlignment = K.MID, ZIndex = 8}, K.H)
		if small then K.text(stage, small, 17, K.SOFT, {Position = off(28, (y or 22) + 78), Size = off(360, 48), TextWrapped = true, TextXAlignment = K.MID, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 8}) end
	end
	local function waiting(my) -- the clock to the next spin
		local box = K.well(stage, {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -22), Size = off(320, 88), ZIndex = 7})
		K.text(box, "Next free spin in", 16, K.SOFT, {Position = off(0, 10), Size = UDim2.new(1, 0, 0, 22), TextXAlignment = K.MID, ZIndex = 8})
		local t = K.text(box, "", 32, nil, {Position = off(0, 34), Size = UDim2.new(1, 0, 0, 42), TextXAlignment = K.MID, ZIndex = 8}, K.H)
		task.spawn(function() while my == run and t.Parent do local left = spinAt - os.clock() if left <= 0 then W.repaint() break end t.Text = clock(left) task.wait(1) end end)
	end
	local function won(res, my)
		K.wipe(stage)
		local text = (res.kind == "pearls" or res.kind == "jackpot") and "+" .. K.fmt(res.n) .. " pearls" or res.kind == "xp" and "+" .. K.fmt(res.n) .. " XP"
			or res.kind == "tonic" and "Pearl Tonic" or res.kind == "draught" and "Sage Draught" or (res.n > 1 and res.n .. "x " or "") .. Cat.ById[res.id].rarity .. " Reef Coral"
		local small = res.kind == "jackpot" and "Jackpot! And a " .. Cat.ById[res.id].rarity .. " Reef Coral in your bag." or res.kind == "tonic" and "Double pearls from selling for 10 minutes."
			or res.kind == "draught" and "Double XP for 10 minutes." or res.kind == "coral" and "It's in your bag." or "Nice spin."
		say(text, small)
		local a = prizeArt(stage, res.kind, res.id, 170, {AnchorPoint = MID, Position = UDim2.new(0.5, 0, 0, 250), Size = off(60, 60), ZIndex = 8})
		tw(a, 0.45, {Size = off(190, 190)}, Enum.EasingStyle.Back)
		local c = WHEEL[res.index]
		K.burst(stage, off(208, 250), {c[1], K.WHITE, K.GOLD}, 30, 230)
		K.sfx("Buy")
		waiting(my)
	end
	local seg = 360 / 7
	local function spin()
		if busy then return end
		busy = true
		plr:SetAttribute("HoldPearls", true) -- the pearl counter waits for the wheel
		local ok, res = Fn:InvokeServer("spin")
		if not ok then
			busy = false
			plr:SetAttribute("HoldPearls", nil)
			if type(res) == "number" then spinAt = os.clock() + res W.repaint() else K.toast("Not yet", tostring(res), RED) end
			return
		end
		spinAt = os.clock() + 24 * 3600
		K.wipe(stage)
		say("Round it goes...")
		disc.Rotation %= 360
		local last, target = 0, 360 * 7 - (res.index - 1) * seg + (math.random() - 0.5) * seg * 0.66
		local tick_ = RunService.RenderStepped:Connect(function()
			local k = math.floor((disc.Rotation + seg / 2) / seg)
			if k ~= last then last = k K.D.ui("hover") tip.Rotation = 30 tw(tip, 0.12, {Rotation = 45}) end
		end)
		tw(disc, 5, {Rotation = target}, Enum.EasingStyle.Quint).Completed:Wait()
		tick_:Disconnect()
		busy = false
		plr:SetAttribute("HoldPearls", nil)
		won(res, run)
	end
	function W.repaint()
		if busy then return end
		run += 1
		K.wipe(stage)
		if spinAt - os.clock() > 0 then
			say("Come back tomorrow", "One free spin every day. The prizes grow with your pick.")
			waiting(run)
		else
			say("Your free spin is ready", "One free spin every day. The prizes grow with your pick.")
			K.button(stage, "Spin", K.HEAD.coral[1], {Name = "Spin", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = off(320, 88), ZIndex = 8}, spin, 34)
		end
	end
	wheelDisc(disc, 7)
	W.onClose = function() run += 1 end
	return function()
		local ok, info = Fn:InvokeServer("spin_info")
		if not ok then K.toast("Not yet", tostring(info), RED) return end
		spinAt = os.clock() + info.wait
		if not busy then
			K.wipe(labels)
			for i, z in info.prizes do
				local spoke = new("Frame", labels, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 120, 1, 0), BackgroundTransparency = 1, Rotation = (i - 1) * seg, ZIndex = 5})
				prizeArt(spoke, z.kind, z.kind == "coral" and z.show or nil, 62, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 30), Size = off(62, 62), ZIndex = 6})
				local t = z.kind == "tonic" and "2x pearls" or z.kind == "draught" and "2x XP" or z.kind == "coral" and "Reef Coral" or K.fmt(z.show)
				K.text(spoke, t, 17, nil, {Position = off(0, 94), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = K.MID, ZIndex = 9}, K.H)
			end
			W.repaint()
		end
	end
end)

-- ================= FERRY
local function sail(dest)
	local gui = new("ScreenGui", plr.PlayerGui, {Name = "SailUI", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 80})
	local f = new("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = K.INK, BackgroundTransparency = 1, BorderSizePixel = 0})
	local a = K.text(f, "Setting sail for", 20, K.SOFT, {AnchorPoint = MID, Position = UDim2.new(0.5, 0, 0.5, -44), Size = off(600, 30), TextXAlignment = K.MID, TextTransparency = 1})
	local b = K.text(f, dest, 52, nil, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = off(800, 64), TextXAlignment = K.MID, TextTransparency = 1}, K.H)
	local strokes = {a:FindFirstChildOfClass("UIStroke"), b:FindFirstChildOfClass("UIStroke")}
	for _, s in strokes do s.Transparency = 1 end
	tw(f, 0.7, {BackgroundTransparency = 0}) tw(a, 0.7, {TextTransparency = 0}) tw(b, 0.7, {TextTransparency = 0})
	task.delay(2.2, function()
		tw(f, 0.9, {BackgroundTransparency = 1}) tw(a, 0.6, {TextTransparency = 1}) tw(b, 0.6, {TextTransparency = 1})
		task.wait(1)
		gui:Destroy()
	end)
end
K.win("Ferry", "FerryUI", "Ferry", "blue", 960, 600, function(W)
	local p = W.panel
	local Z = K.scene(p, 1, {Position = off(20, 98), Size = off(540, 486)}, {r = 12, top = 0.75, bottom = 0.05, dust = 26, seed = 21})
	K.edge(Z, K.HEAD.blue[1], 2, 0.4)
	K.text(Z, "Reef II", 18, K.SOFT, {Position = UDim2.new(0, 24, 1, -131), Size = off(300, 30), ZIndex = 6}, K.H)
	K.text(Z, "The Lagoon", 42, nil, {Position = UDim2.new(0, 24, 1, -106), Size = off(480, 50), ZIndex = 6}, K.H)
	K.text(Z, "A ring of islands with Reef Coral of every colour.", 17, K.SOFT, {Position = UDim2.new(0, 24, 1, -54), Size = off(490, 28), ZIndex = 6})
	local side = new("Frame", p, {BackgroundTransparency = 1, Position = off(576, 98), Size = off(364, 486)})
	return function()
		local ok, info = Fn:InvokeServer("ferry")
		if not ok then K.toast("Not yet", tostring(info), RED) return end
		K.wipe(side)
		local stamped = plr:GetAttribute("BookCount") or 0
		local ready = info.page1 and info.level >= 25
		K.text(side, ready and "The captain is ready when you are." or "The captain takes divers who have:", 20, nil, {Size = off(364, 54), TextWrapped = true}, K.H)
		local function need(y, label, have, want)
			local q = K.well(side, {Position = off(0, y), Size = off(364, 118)})
			K.text(q, label, 18, nil, {Position = off(18, 14), Size = off(328, 28)}, K.H)
			K.meter(q, have >= want and K.GREEN or K.GOLD, {Position = off(16, 56), Size = off(332, 42)}, 17)(have / want, have >= want and "Done" or have .. " / " .. want)
		end
		need(66, "Every coral on page 1 of the Book", info.page1 and 20 or math.min(stamped, 19), 20)
		need(198, "Reached level 25", math.min(info.level, 25), 25)
		K.button(side, ready and "Set sail" or "Not yet", ready and K.HEAD.blue[1] or K.QUIET, {Name = "Sail", Position = off(0, 398), Size = off(364, 88)}, function()
			if not ready then return end
			local good, err = Fn:InvokeServer("ferry_go")
			if not good then K.toast("Not yet", tostring(err), RED) return end
			W.close()
			sail("The Lagoon")
		end, 30)
	end
end)

-- ================= CORAL RUSH and trade invites (on the HUD)
local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "DistrictUI", ResetOnSpawn = false, DisplayOrder = 8, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local root = K.layer(gui)
local LOW = K.isPhone() and 232 or K.isTouch() and 266 or 196 -- where cards drop in: below the menu, the goal and the Golden Coral panel
local rush = K.plate(root, {Name = "Rush", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, LOW), Size = off(420, 84), Visible = false}, K.HEAD.coral[1])
local rushTop = K.text(rush, "Coral Rush", 24, nil, {Position = off(20, 10), Size = off(260, 32)}, K.H)
local rushSub = K.text(rush, "", 17, K.SOFT, {Position = off(20, 44), Size = off(300, 26)})
local rushBig = K.text(rush, "", 40, K.GOLD, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 0), Size = UDim2.new(0, 120, 1, 0), TextXAlignment = K.RIGHT}, K.H)
local score, ends, queued = 0, 0, false
local function showRush(top, sub, big) rush.Visible = true rushTop.Text = top rushSub.Text = sub rushBig.Text = big end

local results
local Rush = K.win("Rush", "RushUI", "Coral Rush results", "coral", 760, 560, function(W)
	local list = K.scroll(W.panel, {Position = off(20, 98), Size = off(720, 444)})
	new("UIListLayout", list, {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder})
	new("UIPadding", list, {PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 12)})
	return function()
		K.wipe(list)
		for i, e in results or {} do
			local q = K.well(list, {LayoutOrder = i, Size = UDim2.new(1, 0, 0, 68)})
			if i == 1 then K.edge(q, K.GOLD, 2, 0.2) end
			K.text(q, tostring(i), 28, i == 1 and K.GOLD or K.SOFT, {Position = off(20, 0), Size = UDim2.new(0, 40, 1, 0)}, K.H)
			K.text(q, e.name, 21, nil, {Position = off(66, 0), Size = UDim2.new(0, 260, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
			K.text(q, e.score .. " corals", 18, K.SOFT, {Position = off(340, 0), Size = UDim2.new(0, 130, 1, 0)})
			K.money(q, "+" .. K.fmt(e.prize), 21, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), Size = UDim2.new(0, 190, 1, 0)}, 2)
		end
	end
end)

local closeInvite -- takes the card on the screen away
local function invite(from)
	if closeInvite then task.spawn(closeInvite) end
	local f = K.plate(root, {Name = "Invite", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -140), Size = off(500, 128)}, K.HEAD.teal[1])
	local face = K.box(f, K.INK, 10, {Position = off(16, 16), Size = off(96, 96)})
	K.img(face, "rbxthumb://type=AvatarHeadShot&id=" .. from.uid .. "&w=150&h=150", {Size = UDim2.fromScale(1, 1)})
	K.edge(face, K.LINE, 1.5, 0.3)
	K.text(f, from.name, 22, nil, {Position = off(128, 12), Size = off(356, 28), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
	K.text(f, "wants to trade with you", 16, K.SOFT, {Position = off(128, 38), Size = off(356, 24)})
	local function gone() if f.Parent then tw(f, 0.2, {Position = UDim2.new(0.5, 0, 0, -140)}) task.wait(0.2) f:Destroy() end end
	closeInvite = gone
	K.button(f, "Trade", K.HEAD.teal[1], {Position = off(128, 66), Size = off(190, 50)}, function()
		task.spawn(gone)
		local ok, err = Fn:InvokeServer("trade_accept", from.uid)
		if not ok then K.toast("Can't trade", tostring(err), RED) end
	end, 20)
	K.button(f, "No thanks", K.QUIET, {Position = off(328, 66), Size = off(156, 50)}, function() task.spawn(gone) end, 18)
	tw(f, 0.35, {Position = UDim2.new(0.5, 0, 0, LOW)}, Enum.EasingStyle.Back)
	task.delay(20, gone)
end

local OPEN = {craft = "Craft", brew = "Brew", spin = "Wheel", ferry = "Ferry"}
Ev.OnClientEvent:Connect(function(kind, data, extra)
	if kind == "open" then
		if OPEN[data] then K.open(OPEN[data]) end
	elseif kind == "window" then
		K.open(data, extra)
	elseif kind == "sail" then
		sail(data == "home" and "Home" or "The Lagoon")
	elseif kind == "trade_invite" then
		invite(data)
	elseif kind == "trade_open" then
		if closeInvite then task.spawn(closeInvite) end
	elseif kind == "rush_lobby" then
		queued = table.find(data.players, plr.DisplayName) ~= nil
		if data.state == "idle" then
			if queued then showRush("Coral Rush", "Stay on the pad. Waiting for one more diver.", #data.players .. "/" .. data.need) else rush.Visible = false end
		end
	elseif kind == "rush_count" then
		showRush("Coral Rush", "Get ready to grab glowing corals", tostring(data))
	elseif kind == "rush_start" then
		score, ends = 0, os.clock() + data
		task.spawn(function()
			while os.clock() < ends do
				showRush("Coral Rush", score .. (score == 1 and " coral" or " corals"), tostring(math.ceil(ends - os.clock())))
				task.wait(0.1)
			end
			rush.Visible = false
		end)
	elseif kind == "rush_score" then
		score = data
	elseif kind == "rush_end" then
		ends, results = 0, data
		rush.Visible = false
		Rush.open()
	end
end)
