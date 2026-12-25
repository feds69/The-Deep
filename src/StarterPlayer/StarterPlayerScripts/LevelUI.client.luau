-- LevelUI: the banners for a new level and for a new diver title. The level bar itself is part of HUDReef.
local RS = game.ReplicatedStorage
local plr = game:GetService("Players").LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local L = require(RS:WaitForChild("LevelConfig"))
local gui = K.new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "LevelUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 34, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local root = K.layer(gui)
local tw, off, MID = K.D.tw, UDim2.fromOffset, Vector2.new(0.5, 0.5)

local queue, showing = {}, false
local function show(level, milestone, reward)
	local title = L.titleFor(level)
	local c = milestone and title.color or K.GOLD
	local w, h = milestone and 620 or 400, milestone and 230 or 130
	local box = K.new("CanvasGroup", root, {Name = "Banner", BackgroundTransparency = 1, AnchorPoint = MID, Position = UDim2.fromScale(0.5, plr:GetAttribute("InArena") and 0.56 or K.isPhone() and 0.49 or 0.3), Size = off(w + 120, h + 120), GroupTransparency = 1})
	local pop = K.new("UIScale", box, {Scale = 0.5})
	K.sprite(box, "glow", c, 0.35, {Position = UDim2.fromScale(0.5, 0.5), Size = off(w + 100, h + 110)})
	local card = K.plate(box, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = off(w, h)}, c)
	card.ClipsDescendants = true
	K.sprite(card, "glow", c, 0.55, {Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1.1, 1.3)})
	K.text(card, milestone and "New title" or "Level up", milestone and 20 or 19, c, {Position = off(0, 16), Size = UDim2.new(1, 0, 0, 26), TextXAlignment = K.MID, ZIndex = 3}, K.H)
	K.text(card, milestone and title.name or "Level " .. level, milestone and 48 or 46, nil, {Position = off(0, milestone and 44 or 46), Size = UDim2.new(1, 0, 0, 60), TextXAlignment = K.MID, ZIndex = 3}, K.H)
	if milestone then
		K.text(card, title.line, 18, K.SOFT, {Position = off(20, 108), Size = UDim2.new(1, -40, 0, 26), TextXAlignment = K.MID, ZIndex = 3})
		K.box(card, K.LINE, 0, {Position = UDim2.new(0.5, -120, 0, 148), Size = off(240, 2), ZIndex = 3})
		K.money(card, "+" .. K.fmt(reward), 26, {Position = off(0, 160), Size = UDim2.new(1, 0, 0, 50), ZIndex = 3})
	end
	tw(box, 0.18, {GroupTransparency = 0})
	tw(pop, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
	K.sfx("Buy")
	K.burst(root, box.Position, {c, K.WHITE, K.GOLD}, milestone and 44 or 22, milestone and 420 or 260)
	task.wait(milestone and 3.4 or 1.5)
	tw(pop, 0.25, {Scale = 0.85})
	tw(box, 0.25, {GroupTransparency = 1})
	task.wait(0.25)
	box:Destroy()
end
RS:WaitForChild("Remotes"):WaitForChild("LevelUp").OnClientEvent:Connect(function(level, milestone, reward)
	local last = queue[#queue]
	if not milestone and last and not last[2] then last[1] = level return end -- several levels at once: only show the last one
	table.insert(queue, {level, milestone, reward})
	if showing then return end
	showing = true
	while #queue > 0 do
		while plr.PlayerGui:FindFirstChild("IntroGui") or K.current do task.wait(0.25) end -- not over the film or an open window
		show(table.unpack(table.remove(queue, 1)))
	end
	showing = false
end)
