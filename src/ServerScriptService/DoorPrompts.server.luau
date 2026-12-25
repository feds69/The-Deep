-- DoorPrompts: the spots inside buildings and the treasure chest. Some open a window; the rest say they aren't open yet.
local RS = game.ReplicatedStorage
local Notify = RS:WaitForChild("Notify")
local Evt = RS:WaitForChild("Remotes"):WaitForChild("DistrictEvt", 20)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, plr)
	local window = prompt:GetAttribute("Window")
	if window and Evt then
		Evt:FireClient(plr, "window", window)
	elseif prompt.Name == "ComingSoonPrompt" then
		Notify:FireClient(plr, prompt.ObjectText, "This one isn't open yet.")
	end
end)
