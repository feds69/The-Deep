-- GearFit: puts the shop's own models (RS.GearModels) on a diver, so what you buy is what everybody sees.
-- For a new design, swap its model in GearModels. If it then sits wrong, change its line here.
local RS = game:GetService("ReplicatedStorage")
local GEAR = require(RS:WaitForChild("DeepUI")).GEAR -- gear id -> model name
local M = {}

-- long: studs. hold: where the hand is (0 = bottom end, 1 = top end). turn: degrees round the handle, so the blade goes first in the swing.
M.Picks = {
	coral = {long = 4.1, hold = 0.13, turn = 180},
	shell = {long = 4.2, hold = 0.13, turn = 180},
	pearl = {long = 4.0, hold = 0.13, turn = 180},
	abyss = {long = 4.4, hold = 0.13, turn = 0},
	song = {long = 4.6, hold = 0.13, turn = 0},
	trident = {long = 5.4, hold = 0.3, turn = 0},
}
-- wide: against the width of the head. Helmets: room = the head that fits inside at the model's own size, mid = where that head's middle is.
M.Goggles = {
	basic = {wide = 1.12}, clear = {wide = 1.12}, reef = {wide = 1.12}, glow = {wide = 1.12},
	abyssal = {room = Vector3.new(1.25, 1.35, 1.35), mid = Vector3.new(0, -0.11, -0.13)},
	abyssal2 = {room = Vector3.new(1.25, 1.4, 1.5), mid = Vector3.new(0, 0.05, 0.1)},
}
-- high: against the height of the upper body. turn: degrees, so the straps face the back.
M.Bags = {
	pouch = {high = 0.75, turn = 0}, net = {high = 0.85, turn = 0}, satchel = {high = 0.8, turn = 0},
	brass = {high = 1.05, turn = 180}, hauler = {high = 1.2, turn = 180},
}

local function copy(id)
	local src = GEAR[id] and RS:WaitForChild("GearModels"):FindFirstChild(GEAR[id][1])
	if not src then return end
	local m = src:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true end
	end
	return m
end
local function grow(m, k) m:ScaleTo(m:GetScale() * k) end
-- the middle of the model goes to cf (seen from the part) and stays there
local function put(m, part, cf)
	m:PivotTo(part.CFrame * cf * m:GetBoundingBox():ToObjectSpace(m:GetPivot()))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = part, d, part.CFrame:ToObjectSpace(d.CFrame)
			w.Parent = d
		end
	end
	return m
end

local UPRIGHT = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0) -- the models stand up; the tool's handle points along Z
function M.pick(id, handle) -- also returns how far the top end is from the middle of the handle
	local f, m = M.Picks[id], copy(id)
	if not f or not m then return end
	grow(m, f.long / m:GetExtentsSize().Y)
	local mid = f.long * (0.5 - f.hold) - 1 -- the hand is 1 stud below the middle of the handle
	return put(m, handle, CFrame.new(0, 0, mid) * CFrame.Angles(0, 0, math.rad(f.turn)) * UPRIGHT), mid + f.long / 2
end
function M.goggles(id, head)
	local f, m = M.Goggles[id], copy(id)
	if not f or not m then return end
	local h = head.Size
	h = Vector3.new(math.min(h.X, h.Y * 1.2), h.Y, h.Z) -- an R6 head part is much wider than the head you see
	if f.room then
		local k = math.clamp(math.max(h.X / f.room.X, h.Y / f.room.Y, h.Z / f.room.Z), 0.7, 1.25)
		grow(m, k)
		return put(m, head, CFrame.new(-f.mid * k))
	end
	grow(m, h.X * f.wide / m:GetExtentsSize().X)
	local deep = m:GetExtentsSize().Z
	return put(m, head, CFrame.new(0, h.Y * 0.08, -math.max(h.Z * 0.3, math.min(h.Z / 2, 0.6) + 0.12 - deep / 2))) -- the glass just in front of the face
end
function M.bag(id, torso)
	local f, m = M.Bags[id], copy(id)
	if not f or not m then return end
	grow(m, math.clamp(torso.Size.Y, 1.2, 2.6) * f.high / m:GetExtentsSize().Y)
	return put(m, torso, CFrame.new(0, 0, torso.Size.Z / 2 + m:GetExtentsSize().Z / 2 - 0.15) * CFrame.Angles(0, math.rad(f.turn), 0))
end
return M
