-- When you arrive on the island (after the film, or after dying) the camera looks down the boardwalk to the sea.
-- Roblox's own camera keeps its old direction, so it is turned once, after the server has placed you.
local plr=game:GetService("Players").LocalPlayer local RunService=game:GetService("RunService") local cam=workspace.CurrentCamera
local pad=workspace:WaitForChild("Island"):WaitForChild("SpawnLocation")
local function face()
	local char=plr.Character local hrp=char and char:WaitForChild("HumanoidRootPart",5) if not hrp then return end
	local t0=os.clock() while os.clock()-t0<3 do
		if (hrp.Position-pad.Position).Magnitude<14 and hrp.CFrame.LookVector.Z>0.9 and cam.CameraType==Enum.CameraType.Custom then
			for _=1,3 do local f=hrp.Position+Vector3.new(0,1.5,0) cam.CFrame=CFrame.lookAt(f+Vector3.new(0,4.5,-12.5),f+Vector3.new(0,1.6,0)) RunService.RenderStepped:Wait() end
			return
		end
		RunService.RenderStepped:Wait()
	end
end
plr:GetAttributeChangedSignal("IntroDone"):Connect(function() if plr:GetAttribute("IntroDone") then face() end end)
plr.CharacterAdded:Connect(function() if plr:GetAttribute("IntroDone") then face() end end)
