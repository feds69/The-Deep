local F=workspace:WaitForChild("Island"):WaitForChild("NPCs")
for _,rig in ipairs(F:GetChildren()) do
	local hum=rig:FindFirstChildOfClass("Humanoid")
	if hum then
		local an=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
		local a=Instance.new("Animation") a.AnimationId="rbxassetid://507766666"
		local ok,tr=pcall(function() return an:LoadAnimation(a) end)
		if ok then tr.Looped=true tr:Play(0.3,1,0.9+math.random()*0.2) end
	end
end
