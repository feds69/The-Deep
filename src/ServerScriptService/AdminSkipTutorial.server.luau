-- Secret admin skip: hold K (client) -> skips the tutorial and puts you on the dock by the dive spot.
local RS=game.ReplicatedStorage
local R=RS:WaitForChild("Remotes")
local ADMINS={[211117589]=true}
local ev=R:FindFirstChild("AdminSkipTutorial") or Instance.new("RemoteEvent") ev.Name="AdminSkipTutorial" ev.Parent=R
local TR=R:WaitForChild("Tutorial")
ev.OnServerEvent:Connect(function(plr)
	if not ADMINS[plr.UserId] then return end
	local s=plr:GetAttribute("TutorialStep")
	if s and s~="done" then pcall(function() TR.OnServerInvoke(plr,"skip") end) end
	plr:SetAttribute("TutorialDone",true) plr:SetAttribute("TutorialStep","done")
	local isl=workspace.Island.SpawnLocation plr.RespawnLocation=isl
	local dive=workspace.Island.MainDock:FindFirstChild("DiveEntrance",true)
	local p=dive and (dive:IsA("Model") and dive:GetPivot().Position or dive.Position) or Vector3.new(-3,8,175)
	local c=plr.Character if c then c:PivotTo(CFrame.new(p+Vector3.new(0,4,-6))) end
end)
