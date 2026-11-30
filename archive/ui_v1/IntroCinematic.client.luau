-- @studio: Disabled (Enabled=false in Studio)
-- Intro flyover shown once when the player joins
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local SoundService=game:GetService("SoundService")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera

-- ambience
local function loop(id,vol,name)
	local s=Instance.new("Sound") s.Name=name s.SoundId=id s.Looped=true s.Volume=vol s.Parent=SoundService s:Play() return s
end
loop("rbxassetid://93281700241946",0.45,"Waves")
loop("rbxassetid://9112738041",0.2,"IslandAir")

-- title UI
local MONT="rbxasset://fonts/families/Montserrat.json"
local BOD="rbxasset://fonts/families/Merriweather.json"
local gui=Instance.new("ScreenGui") gui.Name="IntroGui" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=player:WaitForChild("PlayerGui")
local fade=Instance.new("Frame",gui) fade.Size=UDim2.fromScale(1,1) fade.BackgroundColor3=Color3.fromRGB(6,14,24) fade.BorderSizePixel=0
local bars={}
for i,y in ipairs({0,0.9}) do local b=Instance.new("Frame",gui) b.Size=UDim2.fromScale(1,0.1) b.Position=UDim2.fromScale(0,y) b.BackgroundColor3=Color3.new(0,0,0) b.BorderSizePixel=0 bars[i]=b end
local title=Instance.new("TextLabel",gui) title.AnchorPoint=Vector2.new(0.5,0.5) title.Position=UDim2.fromScale(0.5,0.42) title.Size=UDim2.new(1,0,0,90) title.BackgroundTransparency=1 title.Font=Enum.Font.FredokaOne title.TextSize=112 title.Text="THE DEEP" title.TextColor3=Color3.fromRGB(255,246,228) title.TextTransparency=1
local tgrad=Instance.new("UIGradient",title) tgrad.Rotation=90 tgrad.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(255,214,188))
local ts=Instance.new("UIStroke",title) ts.Thickness=6 ts.Color=Color3.fromRGB(12,34,70) ts.Transparency=1 ts.LineJoinMode=Enum.LineJoinMode.Round
local shadow=title:Clone() shadow.Name="Shadow" shadow.ZIndex=0 shadow.TextColor3=Color3.fromRGB(255,127,107) shadow.Position=UDim2.new(0.5,0,0.42,7) shadow.Parent=gui
shadow:FindFirstChildOfClass("UIGradient"):Destroy() title.ZIndex=2
local line=Instance.new("Frame",gui) line.AnchorPoint=Vector2.new(0.5,0.5) line.Position=UDim2.fromScale(0.5,0.5) line.Size=UDim2.fromOffset(0,2) line.BackgroundColor3=Color3.fromRGB(255,127,107) line.BorderSizePixel=0
local sub=Instance.new("TextLabel",gui) sub.AnchorPoint=Vector2.new(0.5,0.5) sub.Position=UDim2.fromScale(0.5,0.555) sub.Size=UDim2.new(1,0,0,40) sub.BackgroundTransparency=1 sub.FontFace=Font.new(MONT,Enum.FontWeight.Bold) sub.TextSize=24 sub.Text="Dive for coral. Trade it for pearls. Watch for the fin." sub.TextColor3=Color3.fromRGB(232,236,240) sub.TextTransparency=1
local ss=Instance.new("UIStroke",sub) ss.Thickness=1 ss.Color=Color3.fromRGB(10,20,35) ss.Transparency=1
local skip=Instance.new("TextButton",gui) skip.AnchorPoint=Vector2.new(1,0.5) skip.Position=UDim2.new(1,-40,0.95,0) skip.Size=UDim2.fromOffset(120,32) skip.BackgroundTransparency=1 skip.FontFace=Font.new(MONT,Enum.FontWeight.SemiBold) skip.TextSize=16 skip.Text="SKIP  ›" skip.TextColor3=Color3.fromRGB(200,210,220)
task.defer(function() end)
local shots={
	{CFrame.lookAt(Vector3.new(-300,130,420),Vector3.new(0,10,0)),0},
	{CFrame.lookAt(Vector3.new(-120,70,250),Vector3.new(30,10,60)),4},
	{CFrame.lookAt(Vector3.new(150,55,170),Vector3.new(90,40,90)),4},
	{CFrame.lookAt(Vector3.new(60,22,240),Vector3.new(0,8,60)),3.5},
	{CFrame.lookAt(Vector3.new(0,22,-2),Vector3.new(0,16,22)),3.5},
}
local skipped=false
local hudGui=player.PlayerGui:WaitForChild("HUD",5)
local function setHud(on) local h=player.PlayerGui:FindFirstChild("HUD") if h then h.Enabled=on end game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,on) end
task.defer(setHud,false)
local current
local function finish()
	if skipped then return end
	skipped=true
	if current then current:Cancel() end
	cam.CameraType=Enum.CameraType.Custom
	for _,o in ipairs({title,sub,shadow}) do TweenService:Create(o,TweenInfo.new(0.6),{TextTransparency=1}):Play() end TweenService:Create(line,TweenInfo.new(0.6),{BackgroundTransparency=1}):Play()
	TweenService:Create(ts,TweenInfo.new(0.6),{Transparency=1}):Play() TweenService:Create(ss,TweenInfo.new(0.6),{Transparency=1}):Play()
	TweenService:Create(bars[1],TweenInfo.new(0.8,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(0,-0.1)}):Play()
	TweenService:Create(bars[2],TweenInfo.new(0.8,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(0,1)}):Play()
	skip.Visible=false
	task.delay(0.5,setHud,true)
	task.delay(1,function() gui:Destroy() end)
end
skip.MouseButton1Click:Connect(finish)

if not game:IsLoaded() then game.Loaded:Wait() end
if not player.Character then player.CharacterAdded:Wait() end
task.wait(0.3)
cam.CameraType=Enum.CameraType.Scriptable
cam.CFrame=shots[1][1]
TweenService:Create(fade,TweenInfo.new(1.5),{BackgroundTransparency=1}):Play()
task.wait(0.6)
TweenService:Create(title,TweenInfo.new(1.4),{TextTransparency=0}):Play() TweenService:Create(shadow,TweenInfo.new(1.4),{TextTransparency=0}):Play() TweenService:Create(line,TweenInfo.new(1.2,Enum.EasingStyle.Quint),{Size=UDim2.fromOffset(120,2)}):Play()
TweenService:Create(ts,TweenInfo.new(1.2),{Transparency=0}):Play()
task.delay(0.8,function() TweenService:Create(sub,TweenInfo.new(1.2),{TextTransparency=0}):Play() TweenService:Create(ss,TweenInfo.new(1.2),{Transparency=0}):Play() end)
for i=2,#shots do
	if skipped then return end
	if i==4 then
		for _,o in ipairs({title,sub}) do TweenService:Create(o,TweenInfo.new(1),{TextTransparency=1}):Play() end TweenService:Create(line,TweenInfo.new(0.8),{BackgroundTransparency=1}):Play()
		TweenService:Create(ts,TweenInfo.new(1),{Transparency=1}):Play() TweenService:Create(ss,TweenInfo.new(1),{Transparency=1}):Play()
	end
	current=TweenService:Create(cam,TweenInfo.new(shots[i][2],Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=shots[i][1]})
	current:Play() current.Completed:Wait()
end
finish()
