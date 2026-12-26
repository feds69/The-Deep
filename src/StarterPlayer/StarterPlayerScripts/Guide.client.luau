-- Guide: a marker that leads you somewhere. K.guide(part or position, "Gear shop") sets it; it goes away when you arrive, after 2 minutes, or when a new one is set.
local RS = game.ReplicatedStorage
local RunService = game:GetService("RunService")
local plr = game:GetService("Players").LocalPlayer
local K = require(RS:WaitForChild("ReefKit"))
local ev = RS:FindFirstChild("GuideTo") or K.new("BindableEvent", RS, {Name = "GuideTo"})

local spot = K.new("Part", nil, {Name = "GuideSpot", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one})
local gui = K.new("BillboardGui", plr:WaitForChild("PlayerGui"), {Name = "GuideMarker", AlwaysOnTop = true, ResetOnSpawn = false, LightInfluence = 0, Enabled = false, Size = UDim2.fromOffset(220, 130), StudsOffsetWorldSpace = Vector3.new(0, 11, 0), Adornee = spot})
local tag = K.plate(gui, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(200, 58)}, K.HEAD.coral[1])
local name = K.text(tag, "", 20, nil, {Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 28), TextXAlignment = K.MID}, K.H)
local far = K.text(tag, "", 15, K.SOFT, {Position = UDim2.fromOffset(0, 31), Size = UDim2.new(1, 0, 0, 20), TextXAlignment = K.MID})
local tip = K.pointer(gui, 30)

local ends = 0
ev.Event:Connect(function(at, label)
	if not at then ends = 0 return end
	spot.Position = typeof(at) == "Vector3" and at or at:GetPivot().Position
	spot.Parent = workspace
	name.Text, ends = label or "", os.clock() + 120
end)
RunService.Heartbeat:Connect(function()
	local on = os.clock() < ends
	local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if on and h then
		local d = ((h.Position - spot.Position) * Vector3.new(1, 0, 1)).Magnitude
		if d < 13 and math.abs(h.Position.Y - spot.Position.Y) < 14 then ends, on = 0, false end
		far.Text = math.floor(d) .. " m away"
		tip.Position = UDim2.new(0.5, 0, 0, 86 + math.abs(math.sin(os.clock() * 4)) * 12)
	end
	if gui.Enabled ~= on then gui.Enabled = on if not on then spot.Parent = nil end end
end)
