local cam=workspace.CurrentCamera
local rays=workspace:WaitForChild("Ocean"):WaitForChild("LightRays")
local beams={} for _,d in ipairs(rays:GetDescendants()) do if d:IsA("Beam") then table.insert(beams,d) end end
local state=nil
game:GetService("RunService").Heartbeat:Connect(function()
	local under=cam.CFrame.Position.Y<-0.5
	if under~=state then state=under for _,b in ipairs(beams) do b.Enabled=under end end
end)
