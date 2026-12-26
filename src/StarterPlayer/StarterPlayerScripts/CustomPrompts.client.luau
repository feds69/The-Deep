-- CustomPrompts: the card that shows what E (or a tap, or X on a controller) does. Every prompt in the game uses it.
local PPS = game:GetService("ProximityPromptService")
local UIS = game:GetService("UserInputService")
local K = require(game.ReplicatedStorage:WaitForChild("ReefKit"))
local home = game.Players.LocalPlayer:WaitForChild("PlayerGui") -- cards go straight in here: a folder would be wiped with every new character
local tw, off = K.D.tw, UDim2.fromOffset

local function own(p) if p:IsA("ProximityPrompt") then p.Style = Enum.ProximityPromptStyle.Custom end end
for _, d in workspace:GetDescendants() do own(d) end
workspace.DescendantAdded:Connect(own)

local function keyName(prompt, input)
	if input == Enum.ProximityPromptInputType.Touch then return "Tap" end
	if input == Enum.ProximityPromptInputType.Gamepad then return "X" end
	return UIS:GetStringForKeyCode(prompt.KeyboardKeyCode)
end
PPS.PromptShown:Connect(function(prompt, input)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end
	local two = prompt.ObjectText ~= ""
	local bb = K.new("BillboardGui", home, {Name = "PromptCard", ResetOnSpawn = false, AlwaysOnTop = true, Active = true, LightInfluence = 0, Size = off(270, 84), StudsOffset = Vector3.new(0, 2.5, 0), Adornee = prompt.Parent})
	local wrap = K.new("Frame", bb, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = off(256, 68)})
	local scale = K.new("UIScale", wrap, {Scale = 0.6})
	K.plate(wrap, {Size = UDim2.fromScale(1, 1)}, K.SEA_BTN)
	local cap = K.button(wrap, keyName(prompt, input), K.SEA_BTN, {Name = "Key", Position = off(10, 9), Size = off(54, 52), ZIndex = 3}, nil, input == Enum.ProximityPromptInputType.Touch and 17 or 25)
	local fill = K.box(cap.Face, K.WHITE, 10, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundTransparency = 0.45, ZIndex = 3})
	K.text(wrap, prompt.ActionText, 21, nil, {Position = off(76, two and 9 or 0), Size = off(172, two and 28 or 68), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, K.H)
	if two then K.text(wrap, prompt.ObjectText, 15, K.SOFT, {Position = off(76, 36), Size = off(172, 22), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}) end
	K.new("TextButton", wrap, {Name = "Press", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6}, nil).MouseButton1Down:Connect(function() prompt:InputHoldBegin() end)
	wrap.Press.MouseButton1Up:Connect(function() prompt:InputHoldEnd() end)
	tw(scale, 0.22, {Scale = 1}, Enum.EasingStyle.Back)
	local links = {
		prompt.PromptButtonHoldBegan:Connect(function()
			tw(cap.Face, 0.05, {Position = off(0, 7)})
			if prompt.HoldDuration > 0 then fill.Size = UDim2.fromScale(1, 0) tw(fill, prompt.HoldDuration, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Linear) end
		end),
		prompt.PromptButtonHoldEnded:Connect(function() tw(cap.Face, 0.1, {Position = UDim2.new()}) tw(fill, 0.1, {Size = UDim2.fromScale(1, 0)}) end),
	}
	prompt.PromptHidden:Once(function()
		for _, c in links do c:Disconnect() end
		tw(scale, 0.13, {Scale = 0.5})
		task.wait(0.13)
		bb:Destroy()
	end)
end)
