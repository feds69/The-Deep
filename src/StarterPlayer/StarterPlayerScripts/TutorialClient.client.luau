-- TutorialClient: shows the first-time tutorial. The server (ServerScriptService.Tutorial) sets the
-- player attribute TutorialStep; for each step we show a coral-style card at the top of the screen and
-- point at the target: a pulsing ring on screen (air bar, Air Lift button) or a bouncing 3D marker in
-- the world (the lift tube, Finn, the Gear Shop).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local C3 = Color3.fromRGB
local TR = RS:WaitForChild("Remotes"):WaitForChild("Tutorial")

local TEAL, PINK, INK = C3(28, 92, 104), C3(213, 96, 120), C3(28, 70, 82)
local BODY_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local STEPS = {
	mine = { n = 1, title = "MINE THE CORAL!", text = "Click the coral in front of you with your pick until it breaks." },
	oxygen = { n = 2, title = "WATCH YOUR OXYGEN!", text = "This bar drains underwater. If it runs out, you pass out!", ui = "air" },
	airlift = { n = 3, title = "USE YOUR AIR LIFT!", text = "Tap AIR LIFT or press F. It inflates, then pulls you up to the surface.", ui = "lift" },
	tube = { n = 4, title = "GET OUT OF THE WATER", text = "Swim to the glass tube and press E. It shoots you up onto the dock.", world = "tube" },
	sell = { n = 5, title = "SELL YOUR CORAL", text = "Walk to Finn, the Pearl Trader, and sell your coral for pearls.", world = "finn" },
	gear = { n = 6, title = "SPEND YOUR PEARLS", text = "Visit Leilani's Gear Shop to see better picks and goggles.", world = "gear" },
	done = { n = 6, title = "YOU'RE READY, DIVER!", text = "Mine deeper, sell more, upgrade your gear. Good luck!" },
}

local gui = Instance.new("ScreenGui")
gui.Name = "TutorialUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 35
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

-- card (top centre)
local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 70)
card.Size = UDim2.fromOffset(460, 104)
card.BackgroundColor3 = Color3.new(1, 1, 1)
card.Parent = gui
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 20)
local cst = Instance.new("UIStroke") cst.Thickness = 4 cst.Color = TEAL cst.Parent = card
local cg = Instance.new("UIGradient") cg.Rotation = 90 cg.Color = ColorSequence.new(C3(255, 240, 230), C3(250, 206, 214)) cg.Parent = card
local cardScale = Instance.new("UIScale") cardScale.Parent = card
local stepL = Instance.new("TextLabel")
stepL.BackgroundTransparency = 1 stepL.Position = UDim2.fromOffset(20, 8) stepL.Size = UDim2.new(1, -40, 0, 16)
stepL.FontFace = BODY_FONT stepL.TextSize = 13 stepL.TextColor3 = TEAL stepL.TextXAlignment = Enum.TextXAlignment.Left stepL.Parent = card
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1 title.Position = UDim2.fromOffset(20, 24) title.Size = UDim2.new(1, -40, 0, 34)
title.Font = Enum.Font.FredokaOne title.TextSize = 30 title.TextColor3 = PINK title.TextXAlignment = Enum.TextXAlignment.Left title.Parent = card
local ts = Instance.new("UIStroke") ts.Thickness = 2 ts.Color = Color3.new(1, 1, 1) ts.Parent = title
local body = Instance.new("TextLabel")
body.BackgroundTransparency = 1 body.Position = UDim2.fromOffset(20, 60) body.Size = UDim2.new(1, -40, 0, 38)
body.FontFace = BODY_FONT body.TextSize = 16 body.TextWrapped = true body.TextColor3 = INK
body.TextXAlignment = Enum.TextXAlignment.Left body.TextYAlignment = Enum.TextYAlignment.Top body.Parent = card

-- screen pointer: pulsing ring + bouncing arrow over a HUD element
local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5, 0.5) ring.BackgroundTransparency = 1 ring.Visible = false ring.Parent = gui
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local rst = Instance.new("UIStroke") rst.Thickness = 5 rst.Color = C3(96, 212, 218) rst.Parent = ring
local arrow = Instance.new("TextLabel")
arrow.AnchorPoint = Vector2.new(0.5, 1) arrow.BackgroundTransparency = 1 arrow.Size = UDim2.fromOffset(60, 60)
arrow.Font = Enum.Font.FredokaOne arrow.TextSize = 56 arrow.Text = "▼" arrow.TextColor3 = PINK arrow.Visible = false arrow.Parent = gui
local ast = Instance.new("UIStroke") ast.Thickness = 4 ast.Color = Color3.new(1, 1, 1) ast.Parent = arrow
local UI_TARGETS = {
	air = { pos = UDim2.new(0, 80, 1, -48), size = 150 }, -- HUDReef air gauge (bottom-left)
	lift = { pos = UDim2.new(0.5, 103, 1, -57), size = 110 }, -- Air Lift button (right of the tool slot)
}

-- world marker: bouncing arrow + label above the target
local marker = Instance.new("BillboardGui")
marker.Name = "TutorialMarker" marker.AlwaysOnTop = true marker.Size = UDim2.fromOffset(160, 120)
marker.StudsOffsetWorldSpace = Vector3.new(0, 7, 0) marker.LightInfluence = 0 marker.Enabled = false marker.ResetOnSpawn = false
marker.Parent = player.PlayerGui
local mArrow = arrow:Clone() mArrow.Visible = true mArrow.AnchorPoint = Vector2.new(0.5, 1) mArrow.Position = UDim2.fromScale(0.5, 1) mArrow.Parent = marker
local mLabel = Instance.new("TextLabel")
mLabel.BackgroundTransparency = 1 mLabel.Size = UDim2.new(1, 0, 0, 30) mLabel.Font = Enum.Font.FredokaOne mLabel.TextSize = 24
mLabel.TextColor3 = Color3.new(1, 1, 1) mLabel.Parent = marker
local mls = Instance.new("UIStroke") mls.Thickness = 3 mls.Color = TEAL mls.Parent = mLabel
local mDist = mLabel:Clone() mDist.Position = UDim2.fromOffset(0, 26) mDist.TextSize = 18 mDist.Parent = marker

local function worldTarget(kind)
	local isl = workspace:FindFirstChild("Island")
	if kind == "tube" then
		local dock = isl and isl:FindFirstChild("MainDock")
		local p = dock and dock:FindFirstChild("LiftPrompt", true)
		return p, "LIFT TUBE"
	elseif kind == "finn" then
		local npc = isl and isl:FindFirstChild("NPCs") and isl.NPCs:FindFirstChild("Finn")
		return npc and npc:FindFirstChild("HumanoidRootPart"), "FINN"
	elseif kind == "gear" then
		local npc = isl and isl:FindFirstChild("NPCs") and isl.NPCs:FindFirstChild("Leilani")
		return npc and npc:FindFirstChild("HumanoidRootPart"), "GEAR SHOP"
	end
end

local current
local function show(stepName)
	current = stepName
	local d = stepName and STEPS[stepName]
	if not d then gui.Enabled = false marker.Enabled = false return end
	gui.Enabled = true
	stepL.Text = d.n and ("STEP " .. d.n .. " OF 6") or ""
	title.Text = d.title
	body.Text = d.text
	cardScale.Scale = 0.6
	TweenService:Create(cardScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local ui = d.ui and UI_TARGETS[d.ui]
	ring.Visible = ui ~= nil arrow.Visible = ui ~= nil
	if ui then ring.Position = ui.pos ring.Size = UDim2.fromOffset(ui.size, ui.size) end
	local s = RS:FindFirstChild("SFX") and RS.SFX:FindFirstChild("Click")
	if s then local c = s:Clone() c.Parent = workspace.CurrentCamera c:Play() game.Debris:AddItem(c, 2) end
end
player:GetAttributeChangedSignal("TutorialStep"):Connect(function() show(player:GetAttribute("TutorialStep")) end)
show(player:GetAttribute("TutorialStep"))

-- has the Gear Shop window been opened?
local function gearOpen()
	for _, d in player.PlayerGui:GetDescendants() do
		if d.Name == "Gear" and d:IsA("Frame") and d.Visible and d:FindFirstChild("UIScale") then return true end
	end
	return false
end

local reported = false
RunService.RenderStepped:Connect(function()
	if not current then return end
	local t = os.clock()
	local d = STEPS[current]
	-- screen pointer
	if ring.Visible then
		local ui = UI_TARGETS[d.ui]
		local s = ui.size + math.sin(t * 5) * 10
		ring.Size = UDim2.fromOffset(s, s)
		arrow.Position = ui.pos + UDim2.fromOffset(0, -ui.size / 2 - 4 - math.abs(math.sin(t * 4)) * 14)
	end
	-- world marker
	local target, label
	if d and d.world then target, label = worldTarget(d.world) end
	if target then
		marker.Adornee = target marker.Enabled = true mLabel.Text = label
		mArrow.Position = UDim2.new(0.5, 0, 1, -math.abs(math.sin(t * 4)) * 16)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		mDist.Text = hrp and (math.floor((hrp.Position - target.Position).Magnitude) .. " m") or ""
	else
		marker.Enabled = false
	end
	-- last step: report when the Gear Shop is opened
	if current == "gear" and not reported and gearOpen() then
		reported = true
		task.spawn(function() TR:InvokeServer("gearOpened") reported = false end)
	end
end)
