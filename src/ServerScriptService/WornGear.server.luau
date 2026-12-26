-- WornGear: the goggles or helmet on your head and the bag on your back, for everybody to see. The pick looks after itself (PickVisuals in the tool).
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local Fit = require(RS:WaitForChild("GearFit"))
local S = require(RS:WaitForChild("ShopConfig"))
local ON_HEAD = {[Enum.AccessoryType.Hat] = true, [Enum.AccessoryType.Hair] = true, [Enum.AccessoryType.Face] = true}

local function swap(char, name, m)
	local old = char:FindFirstChild(name)
	if old then old:Destroy() end
	if m then m.Name = name m.Parent = char end
end
local function hats(char, hide) -- hair and hats would stick out of a helmet
	for _, a in char:GetChildren() do
		local h = a:IsA("Accessory") and ON_HEAD[a.AccessoryType] and a:FindFirstChild("Handle")
		if h then
			if hide and not h:GetAttribute("Was") then h:SetAttribute("Was", h.Transparency) h.Transparency = 1
			elseif not hide and h:GetAttribute("Was") then h.Transparency = h:GetAttribute("Was") h:SetAttribute("Was", nil) end
		end
	end
end
local function goggles(plr)
	local char = plr.Character
	local head = char and char:FindFirstChild("Head")
	if not head then return end
	local id = plr:GetAttribute("Goggles") or "basic"
	local helmet = id == "abyssal"
	if helmet and plr:GetAttribute("S_Helmet") == 2 then id = "abyssal2" end
	swap(char, "GoggleModel", Fit.goggles(id, head))
	hats(char, helmet)
end
local function bag(plr, again)
	local char, owned = plr.Character, plr:FindFirstChild("Owned")
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	if not torso then return end
	local best = S.Bags[1]
	for _, b in S.Bags do if b.cap > best.cap and owned and owned:FindFirstChild(b.id) then best = b end end
	local now = char:FindFirstChild("BagModel")
	if now and now:GetAttribute("Id") == best.id and not again then return end
	local m = Fit.bag(best.id, torso)
	if m then m:SetAttribute("Id", best.id) end
	swap(char, "BagModel", m)
end
local function hook(plr)
	local function dress(char)
		if not char:WaitForChild("Head", 10) then return end
		task.wait(0.2)
		if plr.Character == char then goggles(plr) bag(plr, true) end
	end
	plr.CharacterAdded:Connect(dress)
	plr.CharacterAppearanceLoaded:Connect(dress) -- the avatar's own head and body can arrive a little later
	plr:GetAttributeChangedSignal("Goggles"):Connect(function() goggles(plr) end)
	plr:GetAttributeChangedSignal("S_Helmet"):Connect(function() goggles(plr) end)
	plr:GetAttributeChangedSignal("BagCap"):Connect(function() bag(plr) end)
	if plr.Character then dress(plr.Character) end
end
Players.PlayerAdded:Connect(hook)
for _, p in Players:GetPlayers() do task.spawn(hook, p) end
