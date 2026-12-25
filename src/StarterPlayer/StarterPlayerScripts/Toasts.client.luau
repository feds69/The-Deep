-- Toasts: short messages. Computers: bottom right, above the level. Phones and tablets: on the right, under the depth.
-- While a window is open they drop into the empty middle of its header, so they never cover a card or a price.
-- The same message twice in a row only bumps the one already showing.
local RS = game.ReplicatedStorage
local K = require(RS:WaitForChild("ReefKit"))
local gui = K.new("ScreenGui", game.Players.LocalPlayer:WaitForChild("PlayerGui"), {Name = "Toasts", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local root, scale = K.layer(gui)
local list = K.new("Frame", root, {Name = "List", BackgroundTransparency = 1, Size = UDim2.fromOffset(340, 300)})
local layout = K.new("UIListLayout", list, {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right})
local away = UDim2.fromOffset(380, 0) -- where a message waits before it slides in
local function place()
	local touch = K.isTouch() or K.isPhone()
	local _, bar = K.topbar()
	local p = K.current and K.current.panel
	if p then
		local k = scale.Scale
		local from = p.AbsolutePosition - root.AbsolutePosition
		list.AnchorPoint = Vector2.new(0.5, 0)
		list.Position = UDim2.fromOffset((from.X + p.AbsoluteSize.X / 2) / k, math.max(4, (from.Y + 33 * p.AbsoluteSize.Y / p.Size.Y.Offset) / k - 33))
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	else
		list.AnchorPoint = touch and Vector2.new(1, 0) or Vector2.one
		list.Position = touch and UDim2.new(1, -16, 0, bar / scale.Scale + (K.isPhone() and 104 or 416)) or UDim2.new(1, -24, 1, -122)
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	end
	layout.VerticalAlignment = (p or touch) and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	away = p and UDim2.fromOffset(0, -160) or UDim2.fromOffset(380, 0)
end
K.onView(function() task.defer(place) end)

local n, live = 0, {}
local function toast(title, body, color)
	title, body = tostring(title), body and tostring(body) or ""
	for _, t in live do
		if t.key == title .. body then
			t.dies = os.clock() + 3
			t.pop.Scale = 1.05
			K.D.tw(t.pop, 0.2, {Scale = 1})
			return
		end
	end
	if #live == 0 or K.current then place() end
	n += 1
	local h = body ~= "" and 66 or 46
	local out = away
	local slot = K.new("Frame", list, {BackgroundTransparency = 1, Size = UDim2.fromOffset(340, h), LayoutOrder = layout.VerticalAlignment == Enum.VerticalAlignment.Top and -n or n})
	local card = K.plate(slot, {Position = out, Size = UDim2.fromScale(1, 1)}, color)
	K.box(card, color or K.GOLD, 3, {Position = UDim2.fromOffset(10, 10), Size = UDim2.new(0, 5, 1, -20)})
	K.text(card, title, 18, nil, {Position = UDim2.fromOffset(26, body ~= "" and 8 or 0), Size = UDim2.new(1, -38, 0, body ~= "" and 26 or h), TextTruncate = Enum.TextTruncate.AtEnd}, K.H)
	if body ~= "" then K.text(card, body, 15, K.SOFT, {Position = UDim2.fromOffset(26, 33), Size = UDim2.new(1, -38, 0, 24), TextTruncate = Enum.TextTruncate.AtEnd}) end
	local t = {key = title .. body, dies = os.clock() + 3.4, pop = K.new("UIScale", card)}
	live[#live + 1] = t
	while #live > 3 do live[1].dies = 0 table.remove(live, 1) end
	K.D.tw(card, 0.3, {Position = UDim2.new()}, Enum.EasingStyle.Back)
	task.spawn(function()
		while os.clock() < t.dies do task.wait(0.1) end
		local i = table.find(live, t)
		if i then table.remove(live, i) end
		K.D.tw(card, 0.25, {Position = out}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.25)
		slot:Destroy()
	end)
end
RS:WaitForChild("Notify").OnClientEvent:Connect(function(a, b) toast(a, b, K.GOLD) end)
RS:WaitForChild("LocalToast").Event:Connect(toast)
