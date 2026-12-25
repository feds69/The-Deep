-- TutorialClient: shows the first-time tutorial. The server (Tutorial) sets the player attribute TutorialStep.
-- Each step has a card with a picture, and a pointer: a pulsing ring on a button, or a bouncing marker in the world.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game.ReplicatedStorage
local plr = Players.LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local T = require(RS:WaitForChild("UITheme"))
local TR = RS:WaitForChild("Remotes"):WaitForChild("Tutorial")
RS:WaitForChild("GearModels") RS:WaitForChild("CoralTemplates")
local new, tw, off, MID = K.new, K.D.tw, UDim2.fromOffset, Vector2.new(0.5, 0.5)
local TOUCH = K.isTouch()
local LIFT_ICON = "rbxassetid://84437635949504"

local function press(what) return TOUCH and "Tap " .. what or "Press E" end
local STEPS = {
	mine = {1, "Break the coral", TOUCH and "Hold the pick button until it breaks." or "Hold the left mouse button until it breaks.", world = "coral", art = function(f, p) K.gear(f, "coral", p, 0.94, -35) end},
	oxygen = {2, "Watch your air", "It runs down under water. At zero you pass out.", ui = "air", art = function(f, p) K.img(f, T.Images.air, p) end},
	airlift = {3, "Go back up", TOUCH and "Tap the Air Lift. It pulls you to the surface." or "Press F. The Air Lift pulls you to the surface.", ui = "lift", art = function(f, p) K.img(f, LIFT_ICON, p) end},
	tube = {4, "Get out of the water", "Swim to the glass tube. " .. press("the card") .. " and it shoots you up.", world = "tube", art = function(f, p) K.scene(f, 1, p, {r = 10, top = 1, bottom = 0.4, dust = 4}) end},
	sell = {5, "Sell your coral", "Stand on the pink pad at the Sell shop. " .. press("the card") .. ".", world = "sell", art = function(f, p) K.pearl(f, 58, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5)}) end},
	gear = {6, "See what pearls can buy", "Stand on the purple pad at the Gear shop. " .. press("the card") .. ".", world = "gear", art = function(f, p) K.gear(f, "shell", p, 0.94, -35) end},
	done = {6, "You're ready", "Mine, sell, buy better gear and go deeper.", art = function(f, p) K.img(f, T.Images.op_chest, p) end},
}

local gui = new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "TutorialUI", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 35, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local root, scale = K.layer(gui)
local card = K.plate(root, {Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Size = off(600, 130)}, K.SEA_BTN)
local pop = new("UIScale", card)
local pic = K.box(card, K.WELL, 10, {Name = "Picture", Position = off(12, 12), Size = off(106, 106)})
K.edge(pic, K.LINE, 1.5, 0.3)
local title = K.text(card, "", 26, nil, {Position = off(134, 10), Size = off(452, 34)}, K.H)
local body = K.text(card, "", 18, K.SOFT, {Position = off(134, 44), Size = off(452, 54), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top})
local bars = {}
for i = 1, 6 do bars[i] = K.box(card, K.LINE, 4, {Position = off(134 + (i - 1) * 76, 106), Size = off(68, 8)}) end
K.onView(function() task.defer(function()
	local _, bar = K.topbar()
	card.Position = UDim2.new(0.5, 0, 0, K.isPhone() and bar / scale.Scale + 106 or math.max(70, bar / scale.Scale + 12))
end) end)

-- the pointers
local ring = new("Frame", root, {AnchorPoint = MID, BackgroundTransparency = 1, Visible = false, ZIndex = 5})
K.corner(ring, 999)
new("UIStroke", ring, {Thickness = 5, Color = K.SEA_BTN:Lerp(K.WHITE, 0.3)})
local uiTip = K.pointer(root, 30)
uiTip.Visible = false
local marker = new("BillboardGui", plr.PlayerGui, {Name = "TutorialMarker", AlwaysOnTop = true, Size = off(220, 130), LightInfluence = 0, Enabled = false, ResetOnSpawn = false})
local tagBox = K.plate(marker, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = off(200, 58)}, K.HEAD.coral[1])
local tagName = K.text(tagBox, "", 20, nil, {Position = off(0, 5), Size = UDim2.new(1, 0, 0, 28), TextXAlignment = K.MID}, K.H)
local tagDist = K.text(tagBox, "", 15, K.SOFT, {Position = off(0, 31), Size = UDim2.new(1, 0, 0, 20), TextXAlignment = K.MID})
local worldTip = K.pointer(marker, 30)

local function uiTarget(kind) -- the highlighted part, wherever it is on this screen
	local pg = plr.PlayerGui
	local hud, lift = pg:FindFirstChild("HUDReef"), pg:FindFirstChild("AirLiftUI")
	local o = kind == "air" and hud and hud.Root:FindFirstChild("Air") or kind == "lift" and lift and lift:FindFirstChild("AirLiftButton", true)
	if kind == "air" and o then o = o:FindFirstChild("Icon") or o end
	if not o then return nil end
	local c = (o.AbsolutePosition + o.AbsoluteSize / 2 - root.AbsolutePosition) / scale.Scale
	return c, math.max(o.AbsoluteSize.X, o.AbsoluteSize.Y) / scale.Scale + 34
end
local function worldTarget(kind)
	local island, ocean = workspace:FindFirstChild("Island"), workspace:FindFirstChild("Ocean")
	if kind == "coral" then
		local c = ocean and ocean:FindFirstChild("Reef") and ocean.Reef:FindFirstChild("TutorialCoral")
		return c and not c:GetAttribute("Broken") and (c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart")), "Coral", 9
	elseif kind == "tube" then
		return island and island:FindFirstChild("MainDock") and island.MainDock:FindFirstChild("LiftPrompt", true), "Glass tube", 10
	end
	local shop = island and island:FindFirstChild("Shops") and island.Shops:FindFirstChild(kind == "sell" and "Shop_Sell" or "Shop_Gear")
	return shop and shop:FindFirstChild("Pad", true), kind == "sell" and "Sell shop" or "Gear shop", 13
end

local current
local function show(name)
	local s = name and STEPS[name]
	if name == current then return end
	current = name
	gui.Enabled = s ~= nil
	ring.Visible, uiTip.Visible, marker.Enabled = false, false, false
	if not s then return end
	title.Text, body.Text = s[2], s[3]
	for _, c in pic:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
	s.art(pic, {AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), ZIndex = 2})
	for i, b in bars do b.BackgroundColor3 = (i < s[1] or name == "done") and K.GREEN or i == s[1] and K.GOLD or K.LINE end
	pop.Scale = 0.7
	tw(pop, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
	K.D.ui(name == "mine" and "open" or "success")
end
local function update() show(not plr:GetAttribute("InArena") and plr:GetAttribute("TutorialStep") or nil) end
plr:GetAttributeChangedSignal("TutorialStep"):Connect(update)
plr:GetAttributeChangedSignal("InArena"):Connect(update)
update()

local reported = false
RunService.RenderStepped:Connect(function()
	local s = current and STEPS[current]
	if not s then return end
	local t = os.clock()
	local c, size = nil, nil
	if s.ui then c, size = uiTarget(s.ui) end
	ring.Visible, uiTip.Visible = c ~= nil, c ~= nil and (TOUCH or s.ui ~= "lift") -- on a computer the diamond would cover the air bar
	if c then
		local d = size + math.sin(t * 5) * 8
		ring.Position, ring.Size = off(c.X, c.Y), off(d, d)
		uiTip.Position = off(c.X, c.Y - size / 2 - 26 - math.abs(math.sin(t * 4)) * 14)
	end
	local target, name, up
	if s.world then target, name, up = worldTarget(s.world) end
	marker.Enabled = target ~= nil and target ~= false
	if marker.Enabled then
		marker.Adornee, marker.StudsOffsetWorldSpace, tagName.Text = target, Vector3.new(0, up, 0), name
		worldTip.Position = UDim2.new(0.5, 0, 0, 86 + math.abs(math.sin(t * 4)) * 12)
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		tagDist.Text = hrp and math.floor((hrp.Position - target.Position).Magnitude) .. " m away" or ""
	end
	if current == "gear" and not reported and K.windows.Gear and K.windows.Gear.isOpen() then
		reported = true
		task.spawn(function() TR:InvokeServer("gearOpened") reported = false end)
	end
end)
