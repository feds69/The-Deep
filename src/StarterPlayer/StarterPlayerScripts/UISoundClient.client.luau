-- Gives every button in the interface its hover and press sound, including buttons made later. "Can't do that" messages get the fail sound.
local RS=game:GetService("ReplicatedStorage") local UIS=game:GetService("UserInputService") local plr=game:GetService("Players").LocalPlayer
local S=require(RS:WaitForChild("UISound")) local pg=plr:WaitForChild("PlayerGui") local done=setmetatable({},{__mode="k"})
local function real(b) local v=workspace.CurrentCamera.ViewportSize return not (b.AbsoluteSize.X>v.X*0.9 and b.AbsoluteSize.Y>v.Y*0.9) end -- not the dark sheet behind a window
local function bind(b)
	if done[b] or not b:IsA("GuiButton") or b.Name=="Stop" then return end done[b]=true
	b.MouseEnter:Connect(function() if UIS:GetLastInputType()~=Enum.UserInputType.Touch and real(b) then S.play("hover") end end)
	b.SelectionGained:Connect(function() S.play("hover") end)
	b.InputBegan:Connect(function(i) if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch or i.KeyCode==Enum.KeyCode.ButtonA) and real(b) then S.play("press") end end)
end
for _,d in ipairs(pg:GetDescendants()) do bind(d) end pg.DescendantAdded:Connect(bind)
RS:WaitForChild("LocalToast").Event:Connect(function(_,_,col) if S.isFail(col) then S.play("fail") end end)
