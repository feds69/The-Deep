-- When you arrive (after the film, or after passing out) the camera is turned the way you should look:
-- on the island down the boardwalk to the sea, in the tutorial at the first coral.
-- Roblox's own camera keeps its old direction, so it is turned once, after the server has placed you.
local RunService = game:GetService("RunService")
local plr, cam = game:GetService("Players").LocalPlayer, workspace.CurrentCamera
local pad = workspace:WaitForChild("Island"):WaitForChild("SpawnLocation")
local ocean = workspace:WaitForChild("Ocean")

local function face()
	local char = plr.Character
	local hrp = char and char:WaitForChild("HumanoidRootPart", 5)
	if not hrp then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and cam.CameraSubject ~= hum then cam.CameraSubject = hum end -- follow the new body, whatever the camera was doing before
	local t0 = os.clock()
	while os.clock() - t0 < 3 do
		local from, to
		local look, first = hrp.CFrame.LookVector.Z, ocean:FindFirstChild("TutorialSpawn")
		if look > 0.9 and (hrp.Position - pad.Position).Magnitude < 14 then
			from, to = Vector3.new(0, 6, -12.5), Vector3.new(0, 3.1, 0)
		elseif look < -0.9 and first and (hrp.Position - first.Position).Magnitude < 14 then
			from, to = Vector3.new(0.6, 4.6, 12), Vector3.new(0, 1, -6) -- straight ahead, with the coral to the right of the diver
		end
		if from and cam.CameraType == Enum.CameraType.Custom then
			for _ = 1, 3 do
				cam.CFrame = CFrame.lookAt(hrp.Position + from, hrp.Position + to)
				RunService.RenderStepped:Wait()
			end
			return
		end
		RunService.RenderStepped:Wait()
	end
end
plr:GetAttributeChangedSignal("IntroDone"):Connect(function() if plr:GetAttribute("IntroDone") then face() end end)
plr.CharacterAdded:Connect(function() if plr:GetAttribute("IntroDone") then face() end end)
