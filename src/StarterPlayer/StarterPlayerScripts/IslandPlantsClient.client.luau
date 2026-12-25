-- Keeps the island plants cheap to draw. Every plant is one light mesh (50 to 1,300 triangles), so on a computer they can all stay.
--   Shells, coconuts and leaf litter are only there when you are close enough to see them.
--   Phones and Low graphics: no plant shadows, about half the small plants, and the small ones go when you are far away.
local UIS = game:GetService("UserInputService")
local plr = game:GetService("Players").LocalPlayer
if not game:IsLoaded() then game.Loaded:Wait() end
local plants = workspace:WaitForChild("Island"):WaitForChild("IslandPlants")

local list, shade = {}, {}
for _, d in plants:GetDescendants() do
	if d:IsA("BasePart") then
		local tiny = d.Name:match("^Shells") or d.Name == "Nuts" or d.Name:match("^flecks") or d.Name:match("^dry")
		local small = d.Parent.Name ~= "Palms"
		-- how far away it can still be seen: on a computer, and on a phone (nil = always, 0 = never)
		list[#list + 1] = {part = d, home = d.Parent, pos = d.Position, there = true, far = tiny and 140 or nil, near = d:GetAttribute("Extra") == true and 0 or tiny and 60 or small and 190 or nil}
		if d.CastShadow then shade[#shade + 1] = d end
	end
end

local light
local function check()
	local v = plr:GetAttribute("SetLowGfx") == true or (UIS.TouchEnabled and not UIS.MouseEnabled)
	if v == light then return end
	light = v
	for _, d in shade do d.CastShadow = not v end
end
check()
plr:GetAttributeChangedSignal("SetLowGfx"):Connect(check)

local i = 0
while true do
	local cam = workspace.CurrentCamera.CFrame.Position
	for _ = 1, 60 do
		i = i % #list + 1
		local e = list[i]
		local limit
		if light then limit = e.near else limit = e.far end
		local show = limit == nil or (e.pos - cam).Magnitude < (e.there and limit * 1.12 or limit) -- a little slack, so nothing flickers on the line
		if show ~= e.there then
			e.there = show
			e.part.Parent = show and e.home or nil
		end
	end
	task.wait()
end
