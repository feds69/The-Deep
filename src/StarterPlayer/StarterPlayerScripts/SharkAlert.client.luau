-- SharkAlert: the shark warning, the red edge when it is close, and the bite.
local RS=game.ReplicatedStorage local R=RS:WaitForChild("Remotes") local TweenService=game:GetService("TweenService") local RunService=game:GetService("RunService")
local T=require(RS:WaitForChild("UITheme"))
local player=game.Players.LocalPlayer
local gui=Instance.new("ScreenGui") gui.Name="SharkFX" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=3 gui.Parent=player:WaitForChild("PlayerGui")
local edges={}
for i,rot in ipairs({0,90,180,270}) do
	local f=Instance.new("Frame",gui) f.BorderSizePixel=0 f.BackgroundColor3=Color3.fromRGB(190,20,40) f.AnchorPoint=Vector2.new(0.5,0.5)
	if rot==0 or rot==180 then f.Size=UDim2.new(1,0,0.22,0) f.Position=(rot==0) and UDim2.fromScale(0.5,0.11) or UDim2.fromScale(0.5,0.89)
	else f.Size=UDim2.new(0.16,0,1,0) f.Position=(rot==90) and UDim2.fromScale(0.92,0.5) or UDim2.fromScale(0.08,0.5) end
	local g=Instance.new("UIGradient",f) g.Rotation=({90,180,270,0})[i] g.Transparency=NumberSequence.new(0,1)
	table.insert(edges,f) f.BackgroundTransparency=1
end
local vig={} setmetatable(vig,{__newindex=function(_,k,v) if k=="ImageTransparency" then for _,e in ipairs(edges) do e.BackgroundTransparency=v end end end})
local flash=Instance.new("Frame",gui) flash.Size=UDim2.fromScale(1,1) flash.BackgroundColor3=Color3.fromRGB(220,30,50) flash.BackgroundTransparency=1 flash.BorderSizePixel=0
local function shake(dur,mag)
	local cam=workspace.CurrentCamera local t0=os.clock()
	local c c=RunService.RenderStepped:Connect(function()
		local t=os.clock()-t0 if t>dur then c:Disconnect() return end
		local k=(1-t/dur)*mag cam.CFrame=cam.CFrame*CFrame.Angles(math.sin(t*60)*k,math.cos(t*50)*k,0)
	end)
end
R.SharkFX.OnClientEvent:Connect(function(kind)
	if kind=="chase" then
		RS.LocalToast:Fire("Shark!","It's coming for you, hide in a cave!",T.Health)
		local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/electronicpingshort.wav" s.PlaybackSpeed=0.5 s.Volume=0.6 s.Parent=gui s:Play() game.Debris:AddItem(s,2)
	elseif kind=="bite" then
		flash.BackgroundTransparency=0.45 TweenService:Create(flash,TweenInfo.new(0.5),{BackgroundTransparency=1}):Play()
		if player:GetAttribute("SetShake")~=false then shake(0.4,0.04) end
		local s=RS.SFX:FindFirstChild("Break") if s then local c=s:Clone() c.PlaybackSpeed=0.6 c.Parent=gui c:Play() game.Debris:AddItem(c,3) end
	end
end)
-- red edge glow when the shark is close
local shark=workspace:WaitForChild("Ocean"):WaitForChild("Shark")
RunService.Heartbeat:Connect(function()
	local char=player.Character local hrp=char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local d=(shark:GetPivot().Position-hrp.Position).Magnitude
	local k=math.clamp(1-(d-10)/30,0,1)
	vig.ImageTransparency=1-k*0.55
end)
