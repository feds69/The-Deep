-- AdminUI: the owner's test panel (Settings > Admin), and the OpenWindow event that opens any menu by name.
-- The server (AdminTools) checks every request, so this window is useless to anyone else.
local RS = game.ReplicatedStorage
local plr = game:GetService("Players").LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local S = require(RS:WaitForChild("ShopConfig"))
local R = RS:WaitForChild("Remotes")
RS:WaitForChild("GearModels")
local off = UDim2.fromOffset
local RED = K.RAR.Mythic[1]
local RARITY = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}

local TOOLS = {
	{"Pearls and gear", {{"An hour of pearls", "pearls"}, {"Refill air and health", "air"}, {"Air Lift now", "airlift"}, {"All corals", "materials"}, {"All upgrades", "craftall"}, {"All potions", "brewall"}, {"Reset upgrades", "resetcraft"}}},
	{"Events", {{"Golden Coral", "golden"}, {"Golden Coral, alone", "golden_solo"}, {"Battle", "battle"}, {"100 trophies", "trophies"}, {"Night Tide", "nighttide"}, {"Coral Rush", "rush"}}},
	{"Progress", {{"Finish page 1", "page1"}, {"Restart tutorial", "tutorial"}, {"Ready the wheel", "spinreset"}, {"Finish 15 minutes", "dayready"}, {"Finish breeding", "breedready"}, {"Unlock the ferry", "ferryunlock"}}},
	{"Go to", {{"The Lagoon", "reef2"}, {"Sunken Ruins", "ruins"}, {"Island", "island"}}},
}
K.win("Admin", "AdminUI", "Admin", "slate", 960, 600, function(W)
	local p = W.panel
	local gear = K.scroll(p, {Position = off(20, 98), Size = off(420, 486)})
	K.new("UIGridLayout", gear, {CellSize = off(126, 150), CellPadding = off(8, 8), SortOrder = Enum.SortOrder.LayoutOrder})
	K.new("UIPadding", gear, {PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 10)})
	local list = K.scroll(p, {Position = off(456, 98), Size = off(492, 486)})
	K.new("UIListLayout", list, {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})
	K.new("UIPadding", list, {PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 6)})
	for i, group in TOOLS do
		K.text(list, group[1], 19, nil, {LayoutOrder = i * 10, Size = UDim2.new(1, 0, 0, 30)}, K.H)
		local g = K.new("Frame", list, {LayoutOrder = i * 10 + 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, math.ceil(#group[2] / 2) * 58)})
		for n, t in group[2] do
			K.button(g, t[1], K.QUIET, {Position = UDim2.new((n - 1) % 2 * 0.5, 0, 0, (n - 1) // 2 * 58), Size = UDim2.new(0.5, -8, 0, 50)}, function()
				local ok, msg = R.AdminAction:InvokeServer(t[2])
				K.toast(ok and "Done" or "Didn't work", tostring(msg), ok and K.GREEN or RED)
			end, 16)
		end
	end
	local function refresh()
		K.wipe(gear)
		for s, set in {{S.Picks, "Pick", -35}, {S.Goggles, "Goggles", 0}} do
			for i, it in set[1] do
				local b = K.card(gear, RARITY[math.min(i, 6)], it.name, function(b, pr) return K.gear(b, it.id, pr, 0.94, set[3]) end, {ns = 14, vy = 0.36, vh = 0.6, sub = it.robux and "Robux" or nil, props = {LayoutOrder = s * 10 + i}, cb = function()
					local ok, msg = R.AdminEquip:InvokeServer(it.id)
					K.toast(ok and "Equipped" or "Didn't work", tostring(msg), ok and K.GREEN or RED)
					task.wait(0.1)
					refresh()
				end})
				K.ring(b, plr:GetAttribute(set[2]) == it.id)
			end
		end
	end
	return refresh
end)

local open = RS:FindFirstChild("OpenWindow") or K.new("BindableEvent", RS, {Name = "OpenWindow"})
open.Event:Connect(function(name, page) -- page: which tab to show, e.g. "Inventory", "Pets"
	if name == "Admin" and not plr:GetAttribute("IsAdmin") then return end
	if page then K.open(name, page) else K.toggle(name) end
end)
