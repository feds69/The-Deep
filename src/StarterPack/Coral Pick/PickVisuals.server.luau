-- PickVisuals: the pick in your hand is the same model as in the shop (fitted by GearFit).
-- Its glow, sparkle and swing trail take the pick's colour and get stronger with every better pick.
local tool = script.Parent
local h = tool:WaitForChild("Handle")
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local Fit = require(RS:WaitForChild("GearFit"))
local S = require(RS:WaitForChild("ShopConfig"))
local head, top, low, knob = h:WaitForChild("FX_Head"), h:WaitForChild("FX_TipA"), h:WaitForChild("FX_TipB"), h:WaitForChild("FX_Knob")
local light, trail = head:WaitForChild("CoralGlow"), h:WaitForChild("SwingTrail")
local shown

local function build(id)
	local tier = 1
	for i, p in S.Picks do if p.id == id then tier = i end end
	local item = S.Picks[tier]
	if shown == item.id then return end
	local m, reach = Fit.pick(item.id, h)
	if not m then return end
	shown = item.id
	local old = tool:FindFirstChild("Look")
	if old then old:Destroy() end
	m.Name = "Look"
	m.Parent = tool
	head.Position, top.Position, low.Position = Vector3.new(0, 0, reach - 0.8), Vector3.new(0, 0, reach), Vector3.new(0, 0, reach - 1.7)
	knob.Position = Vector3.new(0, 0, reach - Fit.Picks[item.id].long)
	local pale = ColorSequence.new(item.color:Lerp(Color3.new(1, 1, 1), 0.35))
	light.Color, trail.Color = item.color, pale
	light:SetAttribute("Rest", 0.25 + tier * 0.15)
	light.Brightness, light.Range = 0.25 + tier * 0.15, 5 + tier
	head.Motes.Color, head.Motes.Rate = pale, 1 + tier * 2
	top.TipGlint.Color, top.TipGlint.Rate = pale, tier
	knob.KnobMotes.Enabled = tier >= 4
	knob.KnobMotes.Color = pale
end

local link
local function bind()
	local p = tool.Parent
	local plr = p and p:IsA("Backpack") and p.Parent or Players:GetPlayerFromCharacter(p)
	if not plr or not plr:IsA("Player") then return end
	if link then link:Disconnect() end
	link = plr:GetAttributeChangedSignal("Pick"):Connect(function() build(plr:GetAttribute("Pick")) end)
	build(plr:GetAttribute("Pick"))
end
tool.AncestryChanged:Connect(bind)
bind()
