-- @studio: Disabled (Enabled=false in Studio)
local TweenService=game:GetService("TweenService") local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme"))
local player=game.Players.LocalPlayer
local gui=Instance.new("ScreenGui") gui.Name="Toasts" gui.ResetOnSpawn=false gui.DisplayOrder=8 gui.Parent=player:WaitForChild("PlayerGui")
local list=Instance.new("Frame",gui) list.BackgroundTransparency=1 list.AnchorPoint=Vector2.new(1,0) list.Position=UDim2.new(1,-16,0,84) list.Size=UDim2.fromOffset(300,400)
local lay=Instance.new("UIListLayout",list) lay.Padding=UDim.new(0,12) lay.SortOrder=Enum.SortOrder.LayoutOrder lay.HorizontalAlignment=Enum.HorizontalAlignment.Right
local n=0
local function toast(title,body,col)
	n+=1 body=body or ""
	local holder=Instance.new("Frame") holder.BackgroundTransparency=1 holder.Size=UDim2.fromOffset(290,body~="" and 64 or 46) holder.LayoutOrder=-n holder.Parent=list
	local h,card=T.card(holder,UDim2.fromScale(1,1),UDim2.fromOffset(320,0),nil,T.Navy,16)
	local stripe=Instance.new("Frame",card) stripe.Size=UDim2.new(0,10,1,-14) stripe.Position=UDim2.fromOffset(8,7) stripe.BackgroundColor3=col or T.Coral stripe.BorderSizePixel=0 T.corner(stripe,6)
	local t=T.title(card,title,19) t.Size=UDim2.new(1,-36,0,26) t.Position=UDim2.fromOffset(26,body~="" and 7 or 10) t.TextXAlignment=Enum.TextXAlignment.Left
	if body~="" then local b=T.text(card,body,13,T.Muted,T.Body) b.Size=UDim2.new(1,-36,0,20) b.Position=UDim2.fromOffset(26,34) b.TextXAlignment=Enum.TextXAlignment.Left b.TextTruncate=Enum.TextTruncate.AtEnd end
	TweenService:Create(h,TweenInfo.new(0.35,Enum.EasingStyle.Back),{Position=UDim2.fromOffset(0,0)}):Play()
	task.delay(3.2,function() local tw=TweenService:Create(h,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromOffset(330,0)}) tw:Play() tw.Completed:Wait() holder:Destroy() end)
end
RS:WaitForChild("Notify").OnClientEvent:Connect(function(title,body) toast(title,body) end)
RS:WaitForChild("LocalToast").Event:Connect(function(title,body,col) toast(title,body,col) end)
