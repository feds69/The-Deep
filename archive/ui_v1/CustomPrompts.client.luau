-- @studio: Disabled (Enabled=false in Studio)
local PPS=game:GetService("ProximityPromptService") local TweenService=game:GetService("TweenService") local UIS=game:GetService("UserInputService")
local T=require(game.ReplicatedStorage:WaitForChild("UITheme"))
local player=game.Players.LocalPlayer
local folder=Instance.new("Folder") folder.Name="PromptCards" folder.Parent=player:WaitForChild("PlayerGui")
local function keyText(prompt,input) if input==Enum.ProximityPromptInputType.Touch then return "TAP" end if input==Enum.ProximityPromptInputType.Gamepad then return "X" end return UIS:GetStringForKeyCode(prompt.KeyboardKeyCode) end
PPS.PromptShown:Connect(function(prompt,inputType)
	if prompt.Style~=Enum.ProximityPromptStyle.Custom then return end
	local bb=Instance.new("BillboardGui") bb.Name="Card" bb.AlwaysOnTop=true bb.Size=UDim2.fromOffset(250,74) bb.StudsOffset=Vector3.new(0,2.5,0) bb.LightInfluence=0 bb.Adornee=prompt.Parent bb.Active=true bb.Parent=folder
	local wrap=Instance.new("Frame",bb) wrap.BackgroundTransparency=1 wrap.Size=UDim2.new(1,-10,1,-14) wrap.Position=UDim2.fromOffset(5,2)
	local scale=Instance.new("UIScale",wrap) scale.Scale=0.6
	local h,card=T.card(wrap,UDim2.fromScale(1,1),UDim2.new(),nil,T.Navy,18)
	local kh,kb,kl,kc=T.button(card,keyText(prompt,inputType),UDim2.fromOffset(46,46),UDim2.fromOffset(9,4),T.Coral)
	local fill=Instance.new("Frame",kc) fill.AnchorPoint=Vector2.new(0,1) fill.Position=UDim2.fromScale(0,1) fill.Size=UDim2.fromScale(1,0) fill.BackgroundColor3=T.Sun fill.BackgroundTransparency=0.2 fill.BorderSizePixel=0 fill.ZIndex=8 T.corner(fill,12)
	local a=T.title(card,prompt.ActionText,21) a.Size=UDim2.new(1,-74,0,26) a.Position=UDim2.fromOffset(66,6) a.TextXAlignment=Enum.TextXAlignment.Left
	local o=T.text(card,prompt.ObjectText,13,T.Muted,T.Body) o.Size=UDim2.new(1,-74,0,18) o.Position=UDim2.fromOffset(66,32) o.TextXAlignment=Enum.TextXAlignment.Left
	TweenService:Create(scale,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Scale=1}):Play()
	local holdTw
	local c1=prompt.PromptButtonHoldBegan:Connect(function() fill.Size=UDim2.fromScale(1,0) holdTw=TweenService:Create(fill,TweenInfo.new(prompt.HoldDuration,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(1,1)}) holdTw:Play() end)
	local c2=prompt.PromptButtonHoldEnded:Connect(function() if holdTw then holdTw:Cancel() end fill.Size=UDim2.fromScale(1,0) end)
	kb.MouseButton1Down:Connect(function() prompt:InputHoldBegin() end) kb.MouseButton1Up:Connect(function() prompt:InputHoldEnd() end)
	prompt.PromptHidden:Once(function() c1:Disconnect() c2:Disconnect() local tw=TweenService:Create(scale,TweenInfo.new(0.15),{Scale=0.5}) tw:Play() tw.Completed:Wait() bb:Destroy() end)
end)
