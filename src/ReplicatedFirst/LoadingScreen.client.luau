-- LoadingScreen: replaces Roblox's default loading screen.
-- Shows THE DEEP in the coral colour scheme (same palette as the villas) with a pearl loading bar,
-- then fades out once the game and the character are loaded (player spawns on the Welcome Reef).
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
ReplicatedFirst:RemoveDefaultLoadingScreen()

local C3 = Color3.fromRGB
local CORAL = { pink = C3(226, 142, 188), salmon = C3(226, 170, 154), peach = C3(255, 214, 188), coral = C3(213, 132, 132) }
local TEAL, CYAN, DEEP = C3(28, 92, 104), C3(96, 212, 218), C3(6, 22, 38)
local MONT = "rbxasset://fonts/families/Montserrat.json"

local gui = Instance.new("ScreenGui")
gui.Name = "LoadingScreen"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = DEEP
bg.BorderSizePixel = 0
bg.Parent = gui
local bgGrad = Instance.new("UIGradient")
bgGrad.Rotation = 90
bgGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C3(18, 92, 112)),
	ColorSequenceKeypoint.new(0.55, C3(8, 38, 62)),
	ColorSequenceKeypoint.new(1, C3(4, 14, 26)),
})
bgGrad.Parent = bg

local function makeTitle(name, z, color)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0.42)
	t.Size = UDim2.new(1, 0, 0, 110)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.Text = "THE DEEP"
	t.TextScaled = false
	t.TextSize = 104
	t.TextColor3 = color
	t.ZIndex = z
	t.Parent = bg
	return t
end
-- cyan drop shadow (like the villa trims), then the coral title on top
local shadow = makeTitle("Shadow", 2, CYAN)
shadow.Position = UDim2.new(0.5, 0, 0.42, 8)
local shStroke = Instance.new("UIStroke")
shStroke.Thickness = 7
shStroke.Color = TEAL
shStroke.LineJoinMode = Enum.LineJoinMode.Round
shStroke.Parent = shadow

local title = makeTitle("Title", 3, Color3.new(1, 1, 1))
local tGrad = Instance.new("UIGradient")
tGrad.Rotation = 90
tGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CORAL.peach),
	ColorSequenceKeypoint.new(0.5, CORAL.salmon),
	ColorSequenceKeypoint.new(1, CORAL.pink),
})
tGrad.Parent = title
local tStroke = Instance.new("UIStroke")
tStroke.Thickness = 7
tStroke.Color = TEAL
tStroke.LineJoinMode = Enum.LineJoinMode.Round
tStroke.Parent = title

-- pearl loading bar
local barBack = Instance.new("Frame")
barBack.AnchorPoint = Vector2.new(0.5, 0.5)
barBack.Position = UDim2.fromScale(0.5, 0.58)
barBack.Size = UDim2.fromOffset(320, 14)
barBack.BackgroundColor3 = C3(10, 40, 58)
barBack.BorderSizePixel = 0
barBack.Parent = bg
Instance.new("UICorner", barBack).CornerRadius = UDim.new(1, 0)
local bbStroke = Instance.new("UIStroke")
bbStroke.Thickness = 2
bbStroke.Color = TEAL
bbStroke.Parent = barBack

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = Color3.new(1, 1, 1)
fill.BorderSizePixel = 0
fill.Parent = barBack
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
local fGrad = Instance.new("UIGradient")
fGrad.Color = ColorSequence.new(C3(255, 246, 236), CORAL.peach)
fGrad.Parent = fill

local pearl = Instance.new("Frame")
pearl.AnchorPoint = Vector2.new(0.5, 0.5)
pearl.Position = UDim2.fromScale(0, 0.5)
pearl.Size = UDim2.fromOffset(22, 22)
pearl.BackgroundColor3 = C3(255, 250, 244)
pearl.BorderSizePixel = 0
pearl.ZIndex = 3
pearl.Parent = barBack
Instance.new("UICorner", pearl).CornerRadius = UDim.new(1, 0)
local pStroke = Instance.new("UIStroke")
pStroke.Thickness = 2
pStroke.Color = CORAL.coral
pStroke.Parent = pearl

local status = Instance.new("TextLabel")
status.AnchorPoint = Vector2.new(0.5, 0.5)
status.Position = UDim2.fromScale(0.5, 0.63)
status.Size = UDim2.fromOffset(400, 24)
status.BackgroundTransparency = 1
status.FontFace = Font.new(MONT, Enum.FontWeight.SemiBold)
status.TextSize = 16
status.TextColor3 = CORAL.peach
status.Text = "Diving in..."
status.Parent = bg

-- progress: asset queue shrinking, capped so it never looks finished early
local startQueue = math.max(ContentProvider.RequestQueueSize, 1)
local shown = 0
local done = false
task.spawn(function()
	while not done do
		local target = math.clamp(1 - ContentProvider.RequestQueueSize / startQueue, 0, 0.92)
		if game:IsLoaded() then target = math.max(target, 0.85) end
		shown = shown + (target - shown) * 0.15
		fill.Size = UDim2.fromScale(shown, 1)
		pearl.Position = UDim2.fromScale(shown, 0.5)
		task.wait(1 / 30)
	end
end)

if not game:IsLoaded() then game.Loaded:Wait() end
if not player.Character then player.CharacterAdded:Wait() end
local t0 = os.clock()
while ContentProvider.RequestQueueSize > 0 and os.clock() - t0 < 8 do task.wait(0.1) end
task.wait(0.6)
done = true
TweenService:Create(fill, TweenInfo.new(0.35), { Size = UDim2.fromScale(1, 1) }):Play()
TweenService:Create(pearl, TweenInfo.new(0.35), { Position = UDim2.fromScale(1, 0.5) }):Play()
status.Text = "Ready"
task.wait(0.7)

local fadeInfo = TweenInfo.new(1.2, Enum.EasingStyle.Quad)
TweenService:Create(bg, fadeInfo, { BackgroundTransparency = 1 }):Play()
for _, o in { title, shadow, status } do TweenService:Create(o, fadeInfo, { TextTransparency = 1 }):Play() end
for _, s in { tStroke, shStroke, bbStroke, pStroke } do TweenService:Create(s, fadeInfo, { Transparency = 1 }):Play() end
for _, f in { barBack, fill, pearl } do TweenService:Create(f, fadeInfo, { BackgroundTransparency = 1 }):Play() end
task.wait(1.3)
player:SetAttribute("LoadingDone", true)
gui:Destroy()
