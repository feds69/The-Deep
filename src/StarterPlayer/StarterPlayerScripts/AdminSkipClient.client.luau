-- Hold K for 1 second to skip the tutorial (admins only; the server checks).
local Players=game:GetService("Players") local UIS=game:GetService("UserInputService")
local plr=Players.LocalPlayer
if plr.UserId~=211117589 then return end
local R=game.ReplicatedStorage:WaitForChild("Remotes")
local held=nil
UIS.InputBegan:Connect(function(i,gp) if gp then return end
	if i.KeyCode==Enum.KeyCode.K then held=os.clock()
		task.delay(1,function()
			if held and os.clock()-held>=0.95 then held=nil
				R:WaitForChild("AdminSkipTutorial"):FireServer()
				local t=game.ReplicatedStorage:FindFirstChild("LocalToast") if t then t:Fire("Tutorial skipped","Admin skip",Color3.fromRGB(120,200,255)) end
			end
		end)
	end end)
UIS.InputEnded:Connect(function(i) if i.KeyCode==Enum.KeyCode.K then held=nil end end)
