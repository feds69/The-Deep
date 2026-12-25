-- Swing trail and head glow, so other players see your swing too. The slow glow pulse was dropped: it sent 20 updates a second for every player.
local tool = script.Parent
local h = tool:WaitForChild("Handle")
local light = h:WaitForChild("FX_Head"):WaitForChild("CoralGlow")
local trail = h:WaitForChild("SwingTrail")
local busy = false
light.Brightness = 0.7
tool.Activated:Connect(function()
	if busy then return end
	busy = true
	if trail:GetAttribute("Allowed") ~= false then
		trail.Enabled = true
		light.Brightness = 1.8
	end
	task.wait(0.4)
	trail.Enabled = false
	light.Brightness = 0.7
	busy = false
end)
