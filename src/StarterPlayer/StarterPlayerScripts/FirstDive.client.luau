-- FirstDive: right after the intro the player is underwater by the Starter Coral.
-- On their 2nd hit on any coral, point them at the oxygen gauge (bottom-left) so they learn to watch it.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local C3 = Color3.fromRGB

while not player:GetAttribute("IntroDone") do task.wait(0.2) end

local hits = 0
local shown = false
local conn
local function showOxygen()
	shown = true
	if conn then conn:Disconnect() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "OxygenHint"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 40
	gui.Parent = player.PlayerGui

	-- pulsing ring round the air gauge (HUDReef: 120x66 at x=20, 18 from the bottom)
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0, 80, 1, -48)
	ring.Size = UDim2.fromOffset(150, 150)
	ring.BackgroundTransparency = 1
	ring.Parent = gui
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local rs = Instance.new("UIStroke")
	rs.Thickness = 5
	rs.Color = C3(96, 212, 218)
	rs.Parent = ring

	-- callout card in the villa coral style
	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0, 1)
	card.Position = UDim2.new(0, 170, 1, -150)
	card.Size = UDim2.fromOffset(330, 96)
	card.BackgroundColor3 = C3(255, 236, 226)
	card.Parent = gui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
	local cs = Instance.new("UIStroke")
	cs.Thickness = 4
	cs.Color = C3(28, 92, 104)
	cs.Parent = card
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(C3(255, 240, 230), C3(250, 206, 214))
	g.Parent = card
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(18, 10)
	title.Size = UDim2.new(1, -36, 0, 34)
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 30
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "WATCH YOUR OXYGEN!"
	title.TextColor3 = C3(213, 96, 120)
	title.Parent = card
	local ts = Instance.new("UIStroke") ts.Thickness = 2 ts.Color = C3(255, 255, 255) ts.Parent = title
	local body = Instance.new("TextLabel")
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(18, 46)
	body.Size = UDim2.new(1, -36, 0, 42)
	body.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
	body.TextSize = 16
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = "This bar drains underwater. Swim up to the surface before it runs out!"
	body.TextColor3 = C3(28, 70, 82)
	body.Parent = card

	-- bouncing arrow from the card down to the gauge
	local arrow = Instance.new("TextLabel")
	arrow.BackgroundTransparency = 1
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.new(0, 150, 1, -120)
	arrow.Size = UDim2.fromOffset(70, 70)
	arrow.Font = Enum.Font.FredokaOne
	arrow.TextSize = 64
	arrow.Text = "↙"
	arrow.TextColor3 = C3(255, 214, 120)
	arrow.Parent = gui
	local as = Instance.new("UIStroke") as.Thickness = 4 as.Color = C3(110, 60, 14) as.Parent = arrow

	-- pop in
	local sc = Instance.new("UIScale") sc.Scale = 0.2 sc.Parent = card
	TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

	local t0 = os.clock()
	local anim = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local k = (math.sin(t * 6) + 1) / 2
		ring.Size = UDim2.fromOffset(140 + k * 24, 140 + k * 24)
		rs.Transparency = 0.1 + k * 0.5
		arrow.Position = UDim2.new(0, 150 - k * 10, 1, -120 + k * 10)
	end)
	task.delay(7, function()
		anim:Disconnect()
		for _, o in gui:GetDescendants() do
			if o:IsA("GuiObject") then TweenService:Create(o, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play() end
			if o:IsA("TextLabel") then TweenService:Create(o, TweenInfo.new(0.5), { TextTransparency = 1 }):Play() end
			if o:IsA("UIStroke") then TweenService:Create(o, TweenInfo.new(0.5), { Transparency = 1 }):Play() end
		end
		task.wait(0.6)
		gui:Destroy()
	end)
end

conn = RS:WaitForChild("Remotes"):WaitForChild("MineFX").OnClientEvent:Connect(function(_, kind, who)
	if shown or who ~= player then return end
	if kind == "hit" or kind == "break" then
		hits += 1
		if hits >= 2 then showOxygen() end
	end
end)
