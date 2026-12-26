-- PickFX: the swing's trail and flash, so other players see your swing too. PickVisuals sets the colours.
local tool = script.Parent
local h = tool:WaitForChild("Handle")
local light = h:WaitForChild("FX_Head"):WaitForChild("CoralGlow")
local trail = h:WaitForChild("SwingTrail")
local busy = false
tool.Activated:Connect(function()
	if busy then return end
	busy = true
	local rest = light:GetAttribute("Rest") or 0.4
	trail.Enabled, light.Brightness = true, rest + 1.1
	task.wait(0.4)
	trail.Enabled, light.Brightness = false, rest
	busy = false
end)
