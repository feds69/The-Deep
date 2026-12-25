-- Bag: counting, giving and taking coral on the server. Inventory holds one IntValue per species; CoralMining keeps the bag count right.
local M = {}
local function inv(plr) return plr:FindFirstChild("Inventory") end
function M.count(plr, id)
	local v = inv(plr) and inv(plr):FindFirstChild(id)
	return v and v.Value or 0
end
function M.give(plr, id, n)
	local i = inv(plr)
	if not i or n <= 0 then return end
	local v = i:FindFirstChild(id) or Instance.new("IntValue")
	v.Name = id
	v.Value += n
	v.Parent = i
end
function M.take(plr, id, n)
	local v = inv(plr) and inv(plr):FindFirstChild(id)
	if not v or v.Value < n then return false end
	v.Value -= n
	return true
end
return M
