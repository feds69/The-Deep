-- Themed tool slot (replaces the stock Roblox hotbar)
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local SG=game:GetService("StarterGui")
local T=require(game.ReplicatedStorage:WaitForChild("UITheme"))
local player=Players.LocalPlayer
task.spawn(function() for i=1,20 do if pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end) then break end task.wait(0.5) end end)

local gui=Instance.new("ScreenGui") gui.Name="ToolSlot" gui.ResetOnSpawn=false gui.DisplayOrder=-1 gui.Parent=player:WaitForChild("PlayerGui")

-- hidden during the island-rise intro; appears once the player is in the water with the pick
gui.Enabled = player:GetAttribute("IntroDone") == true
player:GetAttributeChangedSignal("IntroDone"):Connect(function() gui.Enabled = player:GetAttribute("IntroDone") == true end)
local holder=Instance.new("TextButton",gui) holder.Text="" holder.AutoButtonColor=false holder.BackgroundTransparency=1 holder.AnchorPoint=Vector2.new(0.5,1) holder.Position=UDim2.new(0.5,0,1,-18) holder.Size=UDim2.fromOffset(84,84)
local sc=Instance.new("UIScale",holder)
local port=T.porthole(holder,T.Aqua,84)
local S=require(game.ReplicatedStorage:WaitForChild("ShopConfig"))
local ic
local function setIcon()
	if ic then ic:Destroy() end
	local id=player:GetAttribute("Pick") or "coral"
	local kind=T.Images["pick_"..id] and ("pick_"..id) or "pick"
	ic=T.icon(port,kind,58) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.5)
	for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=7 end end ic.ZIndex=7
end
setIcon() player:GetAttributeChangedSignal("Pick"):Connect(setIcon)
local key=Instance.new("TextLabel",holder) key.AnchorPoint=Vector2.new(0.5,0.5) key.Position=UDim2.new(0,8,0,8) key.Size=UDim2.fromOffset(26,26) key.BackgroundColor3=Color3.fromRGB(12,30,64) key.Font=Enum.Font.FredokaOne key.TextSize=16 key.Text="1" key.TextColor3=Color3.fromRGB(255,244,224) key.ZIndex=8
Instance.new("UICorner",key).CornerRadius=UDim.new(1,0) local ks=Instance.new("UIStroke",key) ks.Color=T.Brass ks.Thickness=2
local name=Instance.new("TextLabel",holder) name.AnchorPoint=Vector2.new(0.5,0) name.Position=UDim2.new(0.5,0,0,-24) name.Size=UDim2.fromOffset(180,22) name.BackgroundTransparency=1 name.Font=Enum.Font.FredokaOne name.TextSize=18 name.TextColor3=Color3.fromRGB(255,244,224) name.ZIndex=8 name.TextTransparency=1
local ns=Instance.new("UIStroke",name) ns.Thickness=2 ns.Color=Color3.fromRGB(8,20,44) ns.Transparency=1

local function currentTool()
	local c=player.Character
	local eq=c and c:FindFirstChildOfClass("Tool")
	if eq then return eq,true end
	local bp=player:FindFirstChildOfClass("Backpack")
	return bp and bp:FindFirstChildOfClass("Tool"),false
end
local function refresh()
	local tool,eq=currentTool()
	holder.Visible=tool~=nil
	if not tool then return end
	local it=S.ById and S.ById[player:GetAttribute("Pick") or "coral"] name.Text=it and it.name or tool.Name
	TS:Create(sc,TweenInfo.new(0.18,Enum.EasingStyle.Back),{Scale=eq and 1.08 or 1}):Play()
	for _,o in ipairs({name}) do TS:Create(o,TweenInfo.new(0.2),{TextTransparency=eq and 0 or 1}):Play() end
	TS:Create(ns,TweenInfo.new(0.2),{Transparency=eq and 0 or 1}):Play()
	local w=port:FindFirstChild("Water") if w then w.BackgroundColor3=eq and Color3.fromRGB(255,200,190) or Color3.new(1,1,1) end
end
local function toggle()
	if player:GetAttribute("InArena") then return end
	local tool,eq=currentTool() local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not tool or not hum then return end
	if eq then hum:UnequipTools() else hum:EquipTool(tool) end
end
holder.MouseButton1Click:Connect(toggle)
UIS.InputBegan:Connect(function(i,gp) if gp then return end if i.KeyCode==Enum.KeyCode.One then toggle() end end)
local function hook(c)
	c.ChildAdded:Connect(function() task.defer(refresh) end) c.ChildRemoved:Connect(function() task.defer(refresh) end)
end
player.CharacterAdded:Connect(function(c) hook(c) task.wait(0.2) local bp=player:WaitForChild("Backpack") bp.ChildAdded:Connect(function() task.defer(refresh) end) refresh() end)
if player.Character then hook(player.Character) end
local bp=player:WaitForChild("Backpack") bp.ChildAdded:Connect(function() task.defer(refresh) end) bp.ChildRemoved:Connect(function() task.defer(refresh) end)
refresh()
-- hide while the intro plays, and while in the Coral Arena (EventUI shows its own 2-slot bar)
local introDone=false
local function vis() gui.Enabled=introDone and not player:GetAttribute("InArena") end
player:GetAttributeChangedSignal("InArena"):Connect(vis)
task.spawn(function() gui.Enabled=false player.PlayerGui:WaitForChild("IntroGui",4) while player.PlayerGui:FindFirstChild("IntroGui") do gui.Enabled=false task.wait(0.25) end introDone=true vis() end)
