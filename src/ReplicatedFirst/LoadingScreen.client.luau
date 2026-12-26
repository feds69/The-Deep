-- LoadingScreen: replaces Roblox's loading screen. THE DEEP half under water (like the title screen), rising bubbles, a pearl bar and a tip.
-- It runs before anything else has arrived, so it draws everything itself instead of using ReefKit.
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local plr = game:GetService("Players").LocalPlayer
game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()

local C3, off, MID = Color3.fromRGB, UDim2.fromOffset, Vector2.new(0.5, 0.5)
local INK, SOFT, GOLD = C3(8, 10, 20), C3(168, 196, 214), C3(255, 200, 72)
local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BOLD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local function new(class, parent, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) new("UICorner", o, {CornerRadius = r or UDim.new(1, 0)}) return o end

local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "LoadingScreen", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local page = new("CanvasGroup", gui, {Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1)})
new("UIGradient", page, {Rotation = 90, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C3(30, 122, 150)), ColorSequenceKeypoint.new(0.45, C3(12, 52, 96)), ColorSequenceKeypoint.new(1, INK)})})
for i = 1, 4 do -- light from the surface
	local ray = new("Frame", page, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.14 + i * 0.17, -0.1), Size = UDim2.fromScale(0.05 + (i % 2) * 0.04, 0.95), Rotation = 14, BackgroundColor3 = C3(196, 240, 250)})
	new("UIGradient", ray, {Rotation = 90, Transparency = NumberSequence.new(0.86, 1)})
end
local rnd, running = Random.new(), true
for _ = 1, 16 do
	local b = round(new("Frame", page, {AnchorPoint = MID, BackgroundTransparency = 1}))
	new("UIStroke", b, {Color = C3(206, 240, 250), Thickness = 1.5, Transparency = rnd:NextNumber(0.35, 0.75)})
	task.spawn(function()
		task.wait(rnd:NextNumber(0, 5))
		while running do
			local x, size, t = rnd:NextNumber(0.03, 0.97), rnd:NextInteger(5, 18), rnd:NextNumber(5, 9)
			b.Size, b.Position = off(size, size), UDim2.fromScale(x, 1.06)
			TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Position = UDim2.fromScale(x + rnd:NextNumber(-0.05, 0.05), -0.06)}):Play()
			task.wait(t)
		end
	end)
end

local middle = new("Frame", page, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = off(900, 420), BackgroundTransparency = 1})
local scale = new("UIScale", middle, {})
local cam = workspace.CurrentCamera
local function fit() local v = cam.ViewportSize scale.Scale = math.clamp(math.min(v.X / 1100, v.Y / 640), 0.45, 1.25) end
fit()
cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

-- the name, cut by the waterline: white above, sea blue and slightly shifted below
local CUT = 0.56
for _, part in {{0, CUT, Color3.new(1, 1, 1), 0}, {CUT, 1 - CUT, C3(98, 200, 222), 5}} do
	local clip = new("Frame", middle, {BackgroundTransparency = 1, ClipsDescendants = true, Position = off(0, 70 + 150 * part[1]), Size = UDim2.new(1, 0, 0, 150 * part[2])})
	local t = new("TextLabel", clip, {BackgroundTransparency = 1, Position = off(part[4], -150 * part[1]), Size = UDim2.new(1, 0, 0, 150), Text = "THE DEEP", FontFace = HEAVY, TextSize = 138, TextColor3 = part[3]})
	new("UIStroke", t, {Color = INK, Thickness = 5, Transparency = 0.1, LineJoinMode = Enum.LineJoinMode.Round})
end
new("Frame", middle, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 70 + 150 * CUT), Size = off(760, 3), BackgroundColor3 = C3(224, 248, 252), BackgroundTransparency = 0.25})

local bar = round(new("Frame", middle, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 262), Size = off(420, 24), BackgroundColor3 = INK, BackgroundTransparency = 0.25}))
new("UIStroke", bar, {Color = C3(120, 190, 214), Thickness = 2, Transparency = 0.5})
local fill = round(new("Frame", bar, {Position = off(4, 4), Size = UDim2.new(0, 16, 1, -8), BackgroundColor3 = GOLD}))
local pearl = round(new("Frame", bar, {AnchorPoint = MID, Position = UDim2.new(0, 12, 0.5, 0), Size = off(34, 34), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3}))
local shine = new("UIGradient", pearl, {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C3(255, 95, 140)), ColorSequenceKeypoint.new(0.25, C3(255, 170, 110)), ColorSequenceKeypoint.new(0.5, C3(175, 120, 255)), ColorSequenceKeypoint.new(0.75, C3(80, 225, 235)), ColorSequenceKeypoint.new(1, C3(255, 225, 140))})})
new("UIStroke", pearl, {Color = C3(255, 240, 250), Thickness = 2})
round(new("Frame", pearl, {Position = UDim2.fromScale(0.2, 0.16), Size = UDim2.fromScale(0.3, 0.22), Rotation = -30, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 4}))

local touch = UIS.TouchEnabled and not UIS.MouseEnabled
local TIPS = {
	touch and "Hold the pick button to keep mining." or "Hold the mouse button to keep mining.",
	"Every goggle upgrade lets you dive one zone deeper.",
	"The shark hunts below 100 metres. It can't follow you into a cave.",
	"A friend in the same server gives you 10% more pearls.",
	"When a golden coral rises, be inside its ring at zero.",
	"Battles come about every 20 minutes. You can join alone, too.",
	"Ranked battles open at level 10.",
	"A Life Potion turns one of your corals into a pet.",
	"Two corals of the same rarity can grow a rarer one.",
	"Play 15 minutes a day to build a streak.",
}
local tip = new("TextLabel", middle, {BackgroundTransparency = 1, Position = off(0, 312), Size = UDim2.new(1, 0, 0, 34), FontFace = BOLD, TextSize = 22, TextColor3 = SOFT, Text = TIPS[rnd:NextInteger(1, #TIPS)]})
new("UIStroke", tip, {Color = INK, Thickness = 1.6, Transparency = 0.3})

-- progress: the asset queue shrinking, held below full until the game has really loaded
local first = math.max(ContentProvider.RequestQueueSize, 1)
local shown, finished = 0, false
local function draw(k) fill.Size = UDim2.new(k, 16 - 24 * k, 1, -8) pearl.Position = UDim2.new(k, 12 - 24 * k, 0.5, 0) end
task.spawn(function()
	while running do
		local goal = finished and 1 or math.clamp(1 - ContentProvider.RequestQueueSize / first, 0, 0.92)
		if game:IsLoaded() and not finished then goal = math.max(goal, 0.85) end
		shown += (goal - shown) * (finished and 0.25 or 0.12)
		draw(shown)
		shine.Rotation = os.clock() * 40 % 360
		task.wait()
	end
end)
if not game:IsLoaded() then game.Loaded:Wait() end
if not plr.Character then plr.CharacterAdded:Wait() end
local t0 = os.clock()
while ContentProvider.RequestQueueSize > 0 and os.clock() - t0 < 8 do task.wait(0.1) end
task.wait(0.4)
finished = true
task.wait(0.7)
TweenService:Create(page, TweenInfo.new(1, Enum.EasingStyle.Quad), {GroupTransparency = 1}):Play()
task.wait(1.1)
running = false
plr:SetAttribute("LoadingDone", true)
gui:Destroy()

-- while the title and the film play: fetch the models and pictures of the menus, so nothing in them is empty at first sight
local RS = game.ReplicatedStorage
local list, ids = {}, {require(RS:WaitForChild("UIAssets")).UI}
for _, id in require(RS:WaitForChild("UITheme")).Images do ids[#ids + 1] = id end
for _, id in ids do list[#list + 1] = new("ImageLabel", nil, {Image = id}) end -- plain ids are not enough, PreloadAsync wants the label
for _, n in {"GearModels", "CoralTemplates"} do list[#list + 1] = RS:WaitForChild(n, 30) end
ContentProvider:PreloadAsync(list)
