-- ComingSoon: feature spots inside buildings that aren't built yet show a friendly note when you press E.
local Notify=game.ReplicatedStorage:WaitForChild("Notify")
local PPS=game:GetService("ProximityPromptService")
PPS.PromptTriggered:Connect(function(prompt,plr)
	if prompt.Name=="ComingSoonPrompt" then Notify:FireClient(plr,prompt.ObjectText,"Coming soon! This shop opens in a future update.") end
end)
