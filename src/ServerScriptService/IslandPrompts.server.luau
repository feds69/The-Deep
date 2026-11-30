-- Placeholder interactions until the game systems are built
local ProximityPromptService=game:GetService("ProximityPromptService")
local Notify=game.ReplicatedStorage.Notify
local msgs={
	sell={"Nothing to sell yet","Dive in and bring back treasure."},
	upgrade={"Dive Shop","Tanks, lights and fins arrive soon."},
	daily={"Daily Reward","Unlocks after your first dive."},
	pod={"Pod Sanctuary","Help a creature in the ocean to start your pod."},
}
ProximityPromptService.PromptTriggered:Connect(function(prompt,player)
	local k=prompt:GetAttribute("Key")
	if k and msgs[k] then Notify:FireClient(player,msgs[k][1],msgs[k][2]) end
end)
