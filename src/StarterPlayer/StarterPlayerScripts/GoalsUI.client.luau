-- GoalsUI: today's 15 minutes, the next piece of gear to save for, and the lifetime goals. The server (Goals) checks and pays.
local RS = game.ReplicatedStorage
local plr = game:GetService("Players").LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local G = require(RS:WaitForChild("GoalConfig"))
local E = require(RS:WaitForChild("Economy"))
local S = require(RS:WaitForChild("ShopConfig"))
local Fn = RS:WaitForChild("Remotes"):WaitForChild("Goals")
RS:WaitForChild("GearModels") RS:WaitForChild("CoralTemplates")
local new, off = K.new, UDim2.fromOffset
local RED = K.RAR.Mythic[1]
local function clock(s) return string.format("%d:%02d", s // 60, s % 60) end

local Goals
Goals = K.win("Goals", "GoalsUI", "Goals", "green", 960, 600, function(W)
	local p, busy = W.panel, false
	local purse = K.wallet(W.top)
	local refresh

	local function claim(button, ...) -- asks the server, then lets pearls fly to the counter
		if busy then return end
		busy = true
		plr:SetAttribute("HoldPearls", true)
		local ok, n, streak = Fn:InvokeServer(...)
		if ok then
			K.flyPearls(W.gui, button, purse, 12, function()
				plr:SetAttribute("HoldPearls", nil)
				K.sfx("Buy")
				K.burst(purse, UDim2.fromScale(0.5, 0.5), {K.GOLD, K.WHITE, K.GREEN}, 14, 90)
			end)
			K.toast("+" .. K.fmt(n) .. " pearls", streak and (streak == 1 and "Come back tomorrow to start a streak." or streak .. " days in a row!") or "Goal finished", K.GOLD)
			task.delay(1.2, function() plr:SetAttribute("HoldPearls", nil) end)
		else
			plr:SetAttribute("HoldPearls", nil)
			K.toast("Not yet", tostring(n), RED)
		end
		task.wait(0.1)
		busy = false
		refresh()
	end

	-- today
	local day = K.box(p, K.WHITE, 12, {Name = "Today", Position = off(20, 98), Size = off(300, 262)})
	K.grad(day, K.HEAD.green[2]:Lerp(K.INK, 0.1), K.INK)
	K.edge(day, K.HEAD.green[1], 2, 0.4)
	K.text(day, "Today", 24, nil, {Position = off(18, 12), Size = off(150, 32)}, K.H)
	local streakTag = K.tag(day, "", K.GOLD, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 16)}):FindFirstChildOfClass("TextLabel")
	K.text(day, "Play for 15 minutes", 16, K.SOFT, {Position = off(18, 44), Size = off(264, 24)})
	local setDay = K.meter(day, K.GREEN, {Position = off(16, 74), Size = off(268, 36)}, 16)
	local pips = {}
	for i = 1, 7 do
		local b = K.box(day, K.WELL, 7, {Position = off(16 + (i - 1) * 38.6, 122), Size = off(33, 33)})
		K.edge(b, K.LINE, 1.5, 0.2)
		K.text(b, tostring(i), 15, K.SOFT, {Size = UDim2.fromScale(1, 1), TextXAlignment = K.MID}, K.H)
		pips[i] = b
	end
	local dayPay = new("Frame", day, {BackgroundTransparency = 1, Position = off(16, 164), Size = off(268, 26)})
	local dayBtn = K.button(day, "Claim", K.HEAD.coral[1], {Name = "Claim", Position = off(16, 194), Size = off(268, 56)}, function(b)
		local secs, _, claimed = G.day(plr)
		if secs >= G.DaySeconds and not claimed then claim(b, "day") else K.toast(claimed and "Done for today" or "Keep playing", claimed and "Come back tomorrow for the next one." or clock(G.DaySeconds - secs) .. " to go.", K.GOLD) end
	end, 20)
	local function paintDay()
		local secs, streak, claimed = G.day(plr)
		setDay(secs / G.DaySeconds, claimed and "Done" or clock(secs) .. " / 15:00", nil, 0.3)
		streakTag.Text = streak == 1 and "1 day" or streak .. " days in a row"
		streakTag.Parent.Visible = streak > 0
		local lit = streak == 0 and 0 or (streak - 1) % 7 + 1
		for i, b in pips do
			b.BackgroundColor3 = i <= lit and K.HEAD.green[1] or K.WELL
			b:FindFirstChildOfClass("TextLabel").TextColor3 = i <= lit and K.WHITE or K.SOFT
		end
		local ready = secs >= G.DaySeconds and not claimed
		dayPay:ClearAllChildren()
		K.text(dayPay, claimed and "Tomorrow" or "Reward", 15, K.SOFT, {Size = off(100, 26)})
		K.money(dayPay, K.fmt(E.pearls(plr, G.dayMinutes(E, streak + 1))), 17, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = off(160, 26)}, 2)
		K.set(dayBtn, claimed and "Done for today" or ready and "Claim" or "Not yet", ready and K.HEAD.coral[1] or K.QUIET)
	end

	-- next gear
	local gear = K.box(p, K.WHITE, 12, {Name = "NextGear", Position = off(20, 372), Size = off(300, 212)})
	local function paintGear()
		gear:ClearAllChildren()
		K.corner(gear, 12)
		local owned, best, tier = plr:FindFirstChild("Owned"), nil, 1
		for _, list in {S.Picks, S.Goggles} do
			for i, it in list do
				if it.price > 0 and (not it.robux or it.pearlsOk) and not (owned and owned:FindFirstChild(it.id)) and (not best or it.price < best.price) then best, tier = it, i end
			end
		end
		local c = K.back(gear, ({"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"})[tier], 12, true)
		K.edge(gear, c[1], 2, 0.4)
		if best then K.gear(gear, best.id, {Position = off(150, 14), Size = off(140, 116), ZIndex = 2}, 0.94, best.category == "Picks" and -35 or 0)
		else K.coral(gear, "reef_legendary", {Position = off(150, 14), Size = off(140, 116), ZIndex = 2}, 0.94) end
		K.shade(gear, 120, 3)
		K.text(gear, "Next up", 16, K.SOFT, {Position = off(18, 14), Size = off(140, 22), ZIndex = 5})
		K.text(gear, best and best.name or "Coral Book", 22, nil, {Position = off(18, 34), Size = off(150, 58), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5}, K.H)
		local have, want = best and K.pearls() or plr:GetAttribute("BookCount") or 0, best and best.price or 20
		local ready = have >= want
		K.meter(gear, ready and K.GREEN or K.GOLD, {Position = off(16, 134), Size = off(268, 34), ZIndex = 5}, 16)(have / want, ready and (best and "Ready to buy" or "Complete") or K.fmt(have) .. " / " .. K.fmt(want))
		K.text(gear, best and "Press to be led to the Gear shop" or "Every coral in your Book", 15, K.SOFT, {Position = off(18, 174), Size = off(264, 24), ZIndex = 5})
		if best then new("TextButton", gear, {Name = "Lead", BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 8}).Activated:Connect(function() W.close() local s = workspace.Island.Shops:FindFirstChild("Shop_Gear") K.guide(s and s:FindFirstChild("Pad", true) or Vector3.new(-35, 12, -46), "Gear shop") end) end
	end

	-- what's coming up in the sea
	local events = {}
	for i, e in {{K.isPhone() and "Golden" or "Golden coral", "GoldenNextAt", "GoldenActive", K.GOLD}, {"Night Tide", "NightNextAt", "NightTide", K.RAR.Rare[1]}, {K.isPhone() and "Wheel" or "Daily wheel", nil, nil, K.RAR.Epic[1]}} do
		local q = K.well(p, {Position = off(336 + (i - 1) * 204, 98), Size = off(196, 46)})
		K.box(q, e[4], 99, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = off(10, 10)})
		K.text(q, e[1], 15, nil, {Position = off(30, 0), Size = UDim2.new(0, 104, 1, 0)}, K.H)
		events[i] = {t = K.text(q, "", 15, e[4], {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 62, 1, 0), TextXAlignment = K.RIGHT}, K.H), at = e[2], on = e[3]}
		if i == 3 then -- press it and a marker leads you there
			new("TextButton", q, {Name = "GoToWheel", BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 5}).Activated:Connect(function() W.close() K.guide(workspace.Island.Districts.SpinWheel, "Daily wheel") end)
		end
	end
	local function paintEvents()
		local now = workspace:GetServerTimeNow()
		for _, e in events do
			local at = e.at and workspace:GetAttribute(e.at) or not e.at and (plr:GetAttribute("S_SpinAt") or 0) or 0
			local left = math.max(0, math.floor(at - now))
			e.t.Text = e.on and workspace:GetAttribute(e.on) and "Now!" or left >= 3600 and string.format("%dh %02dm", left // 3600, left % 3600 // 60) or left > 0 and clock(left) or e.at and "Soon" or "Ready"
		end
	end

	-- lifetime goals
	local list = K.scroll(p, {Name = "List", Position = off(336, 154), Size = off(612, 430)})
	new("UIListLayout", list, {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder})
	new("UIPadding", list, {PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 4)})
	local function row(g)
		local target, v, step, state = G.state(plr, g)
		local ready, done = state == "ready", state == "done"
		local f = K.well(list, {Name = g.id, Size = UDim2.new(1, 0, 0, 90), LayoutOrder = ready and 0 or done and 900 or 100 + math.floor((1 - math.min(v / target, 1)) * 100)})
		if ready then K.edge(f, K.GREEN, 2, 0.2) end
		local box = K.box(f, K.WHITE, 9, {Position = off(14, 17), Size = off(56, 56)})
		if done or ready then K.grad(box, K.GREEN:Lerp(K.WHITE, 0.1), K.HEAD.green[2]) else K.grad(box, K.QUIET, K.PANEL) end
		K.text(box, done and #g.at or step, 24, nil, {Position = off(0, 3), Size = UDim2.new(1, 0, 0, 32), TextXAlignment = K.MID}, K.H)
		K.text(box, "of " .. #g.at, 12, K.SOFT:Lerp(K.WHITE, 0.4), {Position = off(0, 32), Size = UDim2.new(1, 0, 0, 16), TextXAlignment = K.MID})
		K.text(f, g.name, 20, nil, {Position = off(84, 10), Size = off(310, 26), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
		K.text(f, target == 1 and g.one or string.format(g.text, K.fmt(target)), 15, K.SOFT, {Position = off(84, 35), Size = off(330, 20), TextTruncate = Enum.TextTruncate.AtEnd})
		K.meter(f, (ready or done) and K.GREEN or K.GOLD, {Position = off(82, 58), Size = off(320, 22)}, 13)(v / target, done and "Finished" or K.fmt(math.min(v, target)) .. " / " .. K.fmt(target))
		if done then return end
		local pay = K.fmt(E.pearls(plr, G.Minutes[step] or 2))
		if ready then
			local b, face = K.button(f, "", K.HEAD.coral[1], {Name = "Claim", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = off(156, 66)}, function(b) claim(b, "claim", g.id) end)
			K.text(face, "Claim", 19, nil, {Position = off(0, 5), Size = UDim2.new(1, 0, 0, 24), TextXAlignment = K.MID, ZIndex = b.ZIndex + 1}, K.H)
			K.money(face, pay, 16, {Position = off(0, 29), Size = UDim2.new(1, 0, 0, 24), ZIndex = b.ZIndex + 1})
		else
			K.money(f, pay, 18, {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0), Size = off(150, 40)}, 2)
		end
	end
	refresh = function()
		paintEvents()
		paintDay()
		paintGear()
		K.wipe(list)
		for _, g in G.List do row(g) end
	end
	task.spawn(function() while true do task.wait(1) if W.isOpen then paintDay() paintEvents() end end end)
	return refresh
end)
plr:GetAttributeChangedSignal("BookCount"):Connect(function() if Goals.isOpen() then Goals.refresh() end end)
