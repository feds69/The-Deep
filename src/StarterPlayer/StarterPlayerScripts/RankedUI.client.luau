-- RankedUI: the Ranked window (your rank, finding a match, the reward road), the strip while you wait, and the result of a match.
-- Open it with the badge beside your level. The server (Ranked) decides everything.
local RS = game.ReplicatedStorage
local RunService = game:GetService("RunService")
local K = require(RS:WaitForChild("ReefKit"))
local C = require(RS:WaitForChild("RankConfig"))
local E = require(RS:WaitForChild("Economy"))
local Cat = require(RS:WaitForChild("CoralCatalog"))
local R = RS:WaitForChild("Remotes")
local Fn, Ev = R:WaitForChild("Ranked"), R:WaitForChild("RankedEvt")
RS:WaitForChild("RankBadges") RS:WaitForChild("CoralTemplates")
local GearModels = RS:WaitForChild("GearModels")
local plr = game:GetService("Players").LocalPlayer
local new, tw, off = K.new, K.D.tw, UDim2.fromOffset
local MID, BACK = Vector2.new(0.5, 0.5), Enum.EasingStyle.Back
local RED = K.RAR.Mythic[1]
local function get(k) return plr:GetAttribute(k) or 0 end
local function now() return workspace:GetServerTimeNow() end
local queue = nil -- {who, startsAt, wait}
local WAIT = {golden = "The Golden Coral comes first", battle = "The Battle comes first", arena = "The arena is busy. You're next."}

-- ================= the window
local function gift(p, r, y, room) -- the pictures of one reward at height y, at most `room` tall, and what to call it
	local list, words = {}, {}
	if r.minutes then list[#list + 1] = function(q) if r.high then q.Size = off(q.Size.X.Offset * 0.8, q.Size.Y.Offset * 0.8) end return K.pearl(p, 78, q) end words[#words + 1] = K.fmt(E.pearls(plr, r.minutes)) .. " pearls" end
	if r.own then list[#list + 1] = function(q) return K.coral(p, E.coral(plr), q, 0.94) end words[#words + 1] = r.own .. "x " .. Cat.ById[E.coral(plr)].rarity end
	if r.high then list[#list + 1] = function(q) return K.coral(p, E.coral(plr, true), q, 0.94) end words[#words + 1] = r.high .. "x " .. Cat.ById[E.coral(plr, true)].rarity end
	if r.tonic then list[#list + 1] = function(q) return K.item(p, GearModels.potion_pearl, 0, q, -8, 0.94) end words[#words + 1] = "2x pearls, " .. r.tonic .. " min" end
	if r.draught then list[#list + 1] = function(q) return K.item(p, GearModels.potion_xp, 0, q, 8, 0.94) end words[#words + 1] = "2x XP, " .. r.draught .. " min" end
	for i, f in list do
		local n = #list
		local s = math.min(room, n == 1 and 124 or 78)
		f({AnchorPoint = MID, Position = UDim2.new(0.5, (i - (n + 1) / 2) * 60, 0, y), Size = off(s, s), ZIndex = 4 + i})
	end
	return table.concat(words, "\n")
end

K.win("Ranked", "RankedUI", "Ranked", "violet", 1040, 600, function(W)
	local p = W.panel
	local h = 600 - W.cut
	local refresh
	local left = new("Frame", p, {Name = "You", BackgroundTransparency = 1, Position = off(20, 96), Size = off(300, h - 116)})
	local road = K.scroll(p, {Name = "Road", Position = off(336, 134), Size = off(684, h - 154), ScrollBarThickness = 8}, "X")
	K.text(p, "Reward road", 22, nil, {Position = off(338, 94), Size = off(260, 32)}, K.H)
	local bestText = K.text(p, "", 16, K.SOFT, {AnchorPoint = Vector2.new(1, 0), Position = off(1018, 96), Size = off(400, 30), TextXAlignment = K.RIGHT})
	local find, info, busy

	local function paintQueue()
		if not find then return end
		local lv = plr:GetAttribute("Level") or 1
		if lv < C.Level then
			K.set(find, "Opens at level " .. C.Level, K.QUIET)
			info.Text = "You are level " .. lv .. ". Keep mining!"
		elseif queue then
			K.set(find, "Leave the queue", K.QUIET)
			info.Text = queue.startsAt and "It starts in " .. math.max(0, math.ceil(queue.startsAt - now())) or queue.wait and WAIT[queue.wait] or #queue.who < C.Min and "Waiting for one more diver" or #queue.who .. " divers are ready"
		else
			K.set(find, "Find a match", K.HEAD.coral[1])
			info.Text = "First to " .. C.Target .. " knock-outs wins"
		end
	end

	local function paintYou()
		left:ClearAllChildren()
		local t = get("S_Trophies")
		local i, rank, nxt = C.rank(t)
		local s = K.scene(left, math.min(i, 5), {Size = UDim2.new(1, 0, 1, -112)}, {r = 12, seed = 21, bottom = 0, top = 0.9, dust = 16})
		K.edge(s, rank.color, 2, 0.35)
		K.sprite(s, "glow", rank.color, 0.35, {Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromScale(1.5, 1), ZIndex = 5})
		K.badge(s, rank.id, {AnchorPoint = MID, Position = UDim2.new(0.5, 0, 0, (h - 228 - 124) / 2 + 4), Size = off(math.min(h - 228 - 128, 236), math.min(h - 228 - 128, 236)), ZIndex = 6}, 0.9)
		K.text(s, rank.name, 34, rank.color, {Position = UDim2.new(0, 0, 1, -124), Size = UDim2.new(1, 0, 0, 42), TextXAlignment = K.MID, ZIndex = 7}, K.H)
		K.text(s, t .. (t == 1 and " trophy" or " trophies"), 18, nil, {Position = UDim2.new(0, 0, 1, -84), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = K.MID, ZIndex = 7})
		local set = K.meter(s, rank.color, {Position = UDim2.new(0, 16, 1, -50), Size = UDim2.new(1, -32, 0, 34), ZIndex = 7}, 16)
		set(nxt and (t - rank.at) / (nxt.at - rank.at) or 1, nxt and nxt.at - t .. " to " .. nxt.name or "Highest rank")
		find = K.button(left, "", K.HEAD.coral[1], {Name = "Find", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -32), Size = UDim2.new(1, 0, 0, 68)}, function()
			if busy then return end
			busy = true
			local ok, why = Fn:InvokeServer(queue and "leave" or "join")
			busy = false
			if not ok then K.toast("Not yet", tostring(why), RED) elseif queue then W.close() end -- back to mining while you wait
		end, 22)
		info = K.text(left, "", 16, K.SOFT, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 26), TextXAlignment = K.MID})
		paintQueue()
	end

	local STEP = 158
	local function claim(i, card)
		if busy then return end
		busy = true
		local ok, got = Fn:InvokeServer("claim")
		busy = false
		if not ok then K.toast("Not yet", tostring(got), RED) return end
		K.sfx("success")
		local at = card.AbsolutePosition - p.AbsolutePosition + card.AbsoluteSize / 2
		local k = p.AbsoluteSize.X / 1040
		K.burst(p, off(at.X / k, at.Y / k), {K.GOLD, K.WHITE, K.HEAD.violet[1]:Lerp(K.WHITE, 0.3), K.HEAD.coral[1]}, 30, 230)
		refresh()
	end
	local function paintRoad()
		local best, got = get("S_TrophyBest"), get("S_RoadGot")
		bestText.Text = "Your best: " .. best .. (best == 1 and " trophy" or " trophies")
		K.wipe(road)
		local H = h - 154 - 14
		local n = #C.Road
		local wide = n * STEP + 20
		-- the line and how far you are on it
		local line = K.box(road, K.WELL, 99, {Position = off(10, H - 34), Size = off(wide - 20, 14)})
		K.edge(line, K.LINE, 1.5, 0.2)
		local x = 0
		for i, r in C.Road do
			local from = i > 1 and C.Road[i - 1].at or 0
			if best >= r.at then x = (i - 0.5) * STEP + (i == n and STEP / 2 or 0) elseif best > from then x = (i - 1.5) * STEP + (best - from) / (r.at - from) * STEP x = math.max(x, 0) break end
		end
		if x > 0 then local f = K.box(line, K.WHITE, 99, {Position = off(2, 2), Size = UDim2.new(0, math.min(x + 6, wide - 24), 1, -4), ZIndex = 2}) K.grad(f, K.GOLD:Lerp(K.WHITE, 0.3), K.GOLD:Lerp(K.INK, 0.15)) end
		for i, r in C.Road do
			local open, taken, nextUp = best >= r.at, i <= got, i == got + 1
			local rank = r.rank and C.Ranks[r.rank]
			local col = rank and rank.color or K.HEAD.violet[1]:Lerp(K.WHITE, 0.25)
			local c = K.box(road, K.WHITE, 12, {Name = "Step" .. i, Position = off((i - 1) * STEP + 13, 3), Size = off(STEP - 12, H - 60)})
			c.ClipsDescendants = true
			K.grad(c, col:Lerp(K.INK, open and 0.42 or 0.72), K.INK:Lerp(col, 0.06))
			K.edge(c, open and not taken and K.GOLD or col, open and not taken and 3 or 1.8, open and 0.2 or 0.55)
			K.sprite(c, "glow", col:Lerp(K.WHITE, 0.3), open and 0.35 or 0.75, {Position = UDim2.new(0.5, 0, 0, (H - 60) * (rank and 0.4 or 0.33)), Size = off(270, 240)})
			local C1 = H - 60 -- the height of a card
			local W0 = C1 - 114 -- the words stand right above the button, on phones too
			local b = rank and math.floor(C1 * (C1 > 300 and 0.32 or 0.26)) or 0
			if rank then K.badge(c, rank.id, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = off(b, b), ZIndex = 4}) end
			local words = gift(c, r, (b + W0) / 2 + 4, W0 - b - 14)
			K.shade(c, 170)
			K.text(c, words, 16, nil, {Position = UDim2.new(0, 4, 0, W0), Size = UDim2.new(1, -8, 0, 48), TextXAlignment = K.MID, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6}, K.H)
			if taken then
				local d = K.box(c, K.INK, 12, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.45, ZIndex = 12})
				K.tag(c, "Taken", K.GREEN, {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), ZIndex = 13})
			elseif open then
				K.button(c, "Claim", nextUp and K.HEAD.coral[1] or K.QUIET, {Name = "Claim", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -20, 0, 52), ZIndex = 10}, function() if nextUp then claim(i, c) else K.toast("One at a time", "Take the earlier rewards first.", K.GOLD) end end, 19)
			end
			-- the number of trophies on the line
			local dot = K.box(road, open and K.GOLD or K.QUIET, 99, {AnchorPoint = MID, Position = off((i - 0.5) * STEP + 7, H - 27), Size = off(26, 26), ZIndex = 4})
			K.edge(dot, K.INK, 3, 0)
			K.text(road, tostring(r.at), 16, open and K.GOLD or K.SOFT, {AnchorPoint = Vector2.new(0.5, 1), Position = off((i - 0.5) * STEP + 7, H - 40), Size = off(90, 18), TextXAlignment = K.MID, ZIndex = 4}, K.H)
		end
		road.CanvasPosition = Vector2.new(math.max(0, got * STEP - 60), 0)
	end
	refresh = function() paintYou() paintRoad() end
	task.spawn(function() while true do task.wait(0.25) if W.isOpen then paintQueue() end end end)
	return refresh
end, 110)

-- ================= the strip while you wait
local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "RankedQueue", ResetOnSpawn = false, DisplayOrder = 6, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local root, scale = K.layer(gui)
local strip = K.plate(root, {Name = "Strip", AnchorPoint = Vector2.new(0.5, 0), Size = off(470, 64), Visible = false, Active = true, BackgroundTransparency = 0}, K.HEAD.violet[1])
local badgeBox = new("Frame", strip, {BackgroundTransparency = 1, Position = off(10, 7), Size = off(50, 50)})
K.text(strip, "Ranked", 20, nil, {Position = off(70, 8), Size = off(170, 26)}, K.H)
local what = K.text(strip, "", 14, K.SOFT, {Position = off(70, 34), Size = off(200, 20)})
local time = K.text(strip, "", 24, K.GOLD, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -132, 0, 0), Size = UDim2.new(0, 60, 1, -4), TextXAlignment = K.MID}, K.H)
K.button(strip, "Leave", K.QUIET, {Name = "Leave", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = off(108, 44)}, function() Fn:InvokeServer("leave") end, 17)
local mine = false -- the strip is up (other panels, like the battle card, come first)
RunService.Heartbeat:Connect(function()
	local other = plr:GetAttribute("EventPanel") == true
	local want = queue ~= nil and not other and not plr:GetAttribute("InArena")
	if want ~= mine then
		mine = want
		strip.Visible = want
		if want then
			plr:SetAttribute("EventPanel", "ranked")
			K.wipe(badgeBox)
			local _, rank = C.rank(get("S_Trophies"))
			K.badge(badgeBox, rank.id, {Size = UDim2.fromScale(1, 1)})
			local _, bar = K.topbar()
			local x, y, k, v = 0, K.isTouch() and K.below() or 64, scale.Scale, K.view()
			if K.isPhone() then
				local l, r = 306, v.X - 156
				if r - l >= 470 * k then x, y = ((l + r) / 2 - v.X / 2) / k, bar / k + 8 else y = (bar + 68) / k end
			end
			strip.Position = UDim2.new(0.5, x, 0, -90)
			tw(strip, 0.4, {Position = UDim2.new(0.5, x, 0, y)}, BACK)
		elseif plr:GetAttribute("EventPanel") == "ranked" then plr:SetAttribute("EventPanel", nil) end
	end
	if not mine then return end
	time.Text = queue.startsAt and tostring(math.max(0, math.ceil(queue.startsAt - now()))) or ""
	what.Text = (queue.startsAt or #queue.who >= C.Min and not queue.wait) and #queue.who .. " divers, get ready" or queue.wait and WAIT[queue.wait] or "Waiting for one more diver"
end)

-- ================= the result
local PLACE = {"1st place", "2nd place", "3rd place"}
local METAL = {K.GOLD, Color3.fromRGB(206, 216, 236), Color3.fromRGB(222, 142, 88)}
local win
local function showEnd(m)
	local _, was = C.rank(m.before)
	local ri, rank, nxt = C.rank(m.after)
	local up = rank.at > was.at
	if win then win.gui:Destroy() end
	win = K.window("RankedResult", up and "New rank: " .. rank.name or m.draw and "It's a draw" or m.place == 1 and "You won" or "Match over", m.place == 1 and not m.draw and "gold" or "violet", 900, 480)
	win.top.Close.Visible = false
	win.gui.DisplayOrder = 38
	local close, W = win.close, win
	W.close = function(quiet) if quiet ~= nil then close(quiet) end end
	local p = W.panel
	local s = K.scene(p, math.min(ri, 5), {Position = off(24, 96), Size = off(480, 360)}, {r = 12, seed = 21, bottom = 0, top = 0.9, dust = 16})
	K.edge(s, rank.color, 2, 0.3)
	K.sprite(s, "glow", rank.color, 0.3, {Position = UDim2.fromScale(0.5, 0.34), Size = UDim2.fromScale(1.2, 1), ZIndex = 5})
	local b = K.badge(s, was.id, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.33), Size = off(210, 210), ZIndex = 6}, 0.92)
	local cups = K.text(s, tostring(m.before), 44, nil, {Position = UDim2.new(0, 0, 1, -142), Size = UDim2.new(1, 0, 0, 50), TextXAlignment = K.MID, ZIndex = 7}, K.H)
	K.text(s, "trophies", 17, K.SOFT, {Position = UDim2.new(0, 0, 1, -92), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = K.MID, ZIndex = 7})
	local set = K.meter(s, rank.color, {Position = UDim2.new(0, 20, 1, -54), Size = UDim2.new(1, -40, 0, 36), ZIndex = 7}, 17)
	local function bar(t) local _, r, n = C.rank(t) set(n and (t - r.at) / (n.at - r.at) or 1, n and n.at - t .. " to " .. n.name or "Highest rank") end
	bar(m.before)
	local d = m.after - m.before
	local change = K.text(s, d == 0 and "+0" or (d > 0 and "+" or "") .. d, 34, d >= 0 and K.GREEN or K.HEAD.coral[1], {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 16), Size = off(140, 44), TextXAlignment = K.RIGHT, ZIndex = 8}, K.H)
	-- everybody in the match
	local h = math.min(56, 300 / #m.rows)
	K.text(p, "Knock-outs", 18, K.SOFT, {Position = off(524, 92), Size = off(200, 26)})
	for i, r in m.rows do
		local me = r.uid == plr.UserId
		local f = K.well(p, {Position = off(522, 122 + (i - 1) * h), Size = off(354, h - 7)})
		if me then f.BackgroundColor3 = Color3.fromRGB(58, 44, 22) K.edge(f, K.GOLD, 2, 0.2) end
		K.text(f, tostring(r.place), 21, METAL[r.place] or K.SOFT, {Size = off(44, h - 7), TextXAlignment = K.MID}, K.H)
		K.head(f, r.uid, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 46, 0.5, 0), Size = off(h - 17, h - 17)})
		K.text(f, me and "You" or r.name, 18, me and K.GOLD or nil, {Position = off(h + 42, 0), Size = UDim2.new(1, -h - 110, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
		K.text(f, tostring(r.points), 22, nil, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), Size = UDim2.new(0, 50, 1, 0), TextXAlignment = K.RIGHT}, K.H)
	end
	local w = K.well(p, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 522, 1, -24), Size = off(354, 52)})
	K.money(w, "+" .. K.fmt(m.pearls), 22, {Position = off(16, 0), Size = UDim2.new(0.6, 0, 1, 0)}, 1)
	K.text(w, "+" .. K.fmt(m.xp) .. " XP", 19, K.HEAD.gold[1]:Lerp(K.WHITE, 0.25), {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), Size = UDim2.new(0, 160, 1, 0), TextXAlignment = K.RIGHT}, K.H)
	W.open()
	K.sfx(d >= 0 and "success" or "press")
	local n = new("NumberValue", p, {Value = m.before})
	n.Changed:Connect(function(v) local t = math.floor(v + 0.5) cups.Text = tostring(t) bar(t) end)
	task.delay(0.7, function()
		tw(n, 1.1, {Value = m.after}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if not up then return end
		task.wait(1.1)
		if not s.Parent then return end
		b:Destroy() -- the new badge drops in
		local q = K.badge(s, rank.id, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.33), Size = off(320, 320), ImageTransparency = 1, ZIndex = 6}, 0.92)
		tw(q, 0.4, {Size = off(210, 210), ImageTransparency = 0}, BACK)
		K.burst(s, UDim2.fromScale(0.5, 0.33), {rank.color, K.WHITE, K.GOLD}, 40, 260)
		K.sfx("success")
	end)
end

Ev.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" then return end
	if m.t == "queue" then
		local start = m.startsAt and not (queue and queue.startsAt)
		queue = m
		if start then K.sfx("open") end
	elseif m.t == "left" then queue = nil
	elseif m.t == "go" then
		queue = nil
		local show = RS:FindFirstChild("BattleTitle")
		if show then show:Fire({step = "Ranked", name = "Harpoon Hunt", how = "First to " .. C.Target .. " knock-outs wins."}) end
	elseif m.t == "end" then showEnd(m) end
end)
plr:GetAttributeChangedSignal("InArena"):Connect(function() if not plr:GetAttribute("InArena") and win then win.close(false) end end)
-- the day it opens
plr:GetAttributeChangedSignal("Level"):Connect(function()
	if plr:GetAttribute("Level") == C.Level and plr:GetAttribute("Loaded") then task.wait(5) K.toast("Ranked is open", "Press the badge beside your level.", K.HEAD.violet[1]:Lerp(K.WHITE, 0.35)) end
end)
