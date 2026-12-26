-- PassedOut: when you go down it says why, that you lost nothing, and how to avoid it next time.
local RS = game.ReplicatedStorage
local plr = game:GetService("Players").LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local gui = K.new("ScreenGui", plr:WaitForChild("PlayerGui"), {Name = "PassedOut", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 70, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local shade = K.new("CanvasGroup", gui, {BackgroundColor3 = K.INK, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), GroupTransparency = 1})
local root = K.layer(shade)
local function line(size, y, color, font) return K.text(root, "", size, color, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, y), Size = UDim2.fromOffset(900, size + 14), TextXAlignment = K.MID}, font) end
local why, kept, tip = line(56, 0, nil, K.H), line(22, 52, K.GOLD), line(19, 96, K.SOFT)

local bitten, leftArena = -99, -99
plr:GetAttributeChangedSignal("InArena"):Connect(function() if not plr:GetAttribute("InArena") then leftArena = os.clock() end end)
RS:WaitForChild("Remotes"):WaitForChild("SharkFX").OnClientEvent:Connect(function(kind) if kind == "bite" then bitten = os.clock() end end)
local function watch(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	hum.Died:Once(function()
		if plr:GetAttribute("InArena") or os.clock() - leftArena < 1 then return end -- the arena has its own messages
		local air = (plr:GetAttribute("Breath") or 1) <= 0
		local shark = os.clock() - bitten < 4
		why.Text = shark and "The shark got you" or air and "You ran out of air" or "You passed out"
		kept.Text = "You keep all your coral and pearls."
		tip.Text = shark and "It can't follow you into a cave." or (K.isTouch() and "Tap the Air Lift" or "Press F for the Air Lift") .. " while you still have a few seconds left."
		gui.Enabled = true
		K.D.tw(shade, 0.8, {GroupTransparency = 0.06})
		plr.CharacterAdded:Wait()
		task.wait(0.4)
		K.D.tw(shade, 0.7, {GroupTransparency = 1})
		task.wait(0.75)
		gui.Enabled = false
	end)
end
plr.CharacterAdded:Connect(watch)
if plr.Character then watch(plr.Character) end
