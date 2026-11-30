local tool=script.Parent local h=tool:WaitForChild("Handle")
local light=h:WaitForChild("FX_Head"):WaitForChild("CoralGlow")
local trail=h:WaitForChild("SwingTrail")
local busy=false
tool.Activated:Connect(function()
	if busy then return end busy=true
	if trail:GetAttribute("Allowed")==false then task.delay(0.4,function() busy=false end) return end
	trail.Enabled=true
	light.Brightness=1.6
	task.delay(0.4,function() trail.Enabled=false busy=false end)
end)
task.spawn(function()
	local t=0
	while tool.Parent do
		t+=task.wait(0.05)
		local base=0.6+0.18*math.sin(t*2.2)
		light.Brightness=light.Brightness+(base-light.Brightness)*0.15
	end
end)
