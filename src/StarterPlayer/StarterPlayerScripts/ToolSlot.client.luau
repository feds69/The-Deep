-- Themed tool slot (replaces the stock Roblox hotbar)
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local SG=game:GetService("StarterGui")
local T=require(game.ReplicatedStorage:WaitForChild("UITheme"))
local player=Players.LocalPlayer
task.spawn(function() for i=1,20 do if pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end) then break end task.wait(0.5) end end)

local gui=Instance.new("ScreenGui") gui.Name="ToolSlot" gui.ResetOnSpawn=false gui.DisplayOrder=-1 gui.IgnoreGuiInset=true gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
local K=require(game.ReplicatedStorage:WaitForChild("ReefKit")) local root,rootScale=K.layer(gui)

-- hidden during the island-rise intro; appears once the player is in the water with the pick
gui.Enabled = player:GetAttribute("IntroDone") == true
player:GetAttributeChangedSignal("IntroDone"):Connect(function() gui.Enabled = player:GetAttribute("IntroDone") == true end)
local holder=Instance.new("TextButton",root) holder.Text="" holder.AutoButtonColor=false holder.BackgroundTransparency=1 holder.AnchorPoint=Vector2.new(0.5,1) holder.Position=UDim2.new(0.5,-48,1,-24) holder.Size=UDim2.fromOffset(84,84)
local sc=Instance.new("UIScale",holder)
local U=require(game.ReplicatedStorage:WaitForChild("DeepUI")) game.ReplicatedStorage:WaitForChild("GearModels")
local port=K.plate(holder,{Size=UDim2.fromScale(1,1)}) port.ClipsDescendants=true local glow=K.sprite(port,"glow",K.WHITE,0.35,{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.2,1.2)}) K.ring(holder,false) local ring=holder.Ring
local RARS={"Common","Uncommon","Rare","Epic","Legendary","Mythic"}
local S=require(game.ReplicatedStorage:WaitForChild("ShopConfig"))
local ic
local function setIcon() if ic then ic:Destroy() end local id=player:GetAttribute("Pick") or "coral" ic=K.gear(port,id,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(78,78),ZIndex=5},0.94,-35) for i,it in ipairs(S.Picks) do if it.id==id then glow.ImageColor3=K.RAR[RARS[i] or "Common"][1] end end end
setIcon() player:GetAttributeChangedSignal("Pick"):Connect(setIcon)
if not K.isTouch() then K.tag(port,"1",K.WHITE,{Position=UDim2.fromOffset(5,5),ZIndex=8}) end
local name=U.text(holder,"",17,U.SHELL,{FontFace=K.H,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,-28),Size=UDim2.fromOffset(180,22),ZIndex=8,TextTransparency=1,TextXAlignment=Enum.TextXAlignment.Center})
local ns=Instance.new("UIStroke",name) ns.Thickness=1.5 ns.Color=Color3.fromRGB(5,20,30) ns.Transparency=1

local shownFor,nameId=nil,0
local function showName(key) -- the name shows for two seconds, then gets out of the way
	if key==shownFor then return end
	shownFor=key nameId+=1 local my=nameId
	local function fade(on) TS:Create(name,TweenInfo.new(0.2),{TextTransparency=on and 0 or 1}):Play() TS:Create(ns,TweenInfo.new(0.2),{Transparency=on and 0.3 or 1}):Play() end
	fade(key~=nil)
	if key then task.delay(2,function() if my==nameId then fade(false) end end) end
end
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
	TS:Create(sc,TweenInfo.new(0.18,Enum.EasingStyle.Back),{Scale=1}):Play()
	showName(eq and name.Text or nil)
	ring.Visible=eq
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
-- touch screens: a big button next to Jump. Hold it to keep mining (PickClient listens to MineHold)
local hold=game.ReplicatedStorage:FindFirstChild("MineHold") or Instance.new("BindableEvent") hold.Name="MineHold" hold.Parent=game.ReplicatedStorage
local mine=K.new("TextButton",root,{Name="Mine",Text="",AutoButtonColor=false,BackgroundTransparency=1,AnchorPoint=Vector2.one,Visible=false})
do
	local disc=K.box(mine,K.WHITE,999,{Size=UDim2.fromScale(1,1)}) K.grad(disc,K.HEAD.coral[1],K.HEAD.coral[2]) disc.BackgroundTransparency=0.12 K.edge(disc,K.WHITE,3,0.35)
	local press=K.new("UIScale",disc) local pic
	local function icon() if pic then pic:Destroy() end pic=K.gear(disc,player:GetAttribute("Pick") or "coral",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.74,0.74),ZIndex=2},0.94,-35) end icon() player:GetAttributeChangedSignal("Pick"):Connect(icon)
	local function set(on) hold:Fire(on) K.D.tw(press,0.08,{Scale=on and 0.9 or 1}) end
	mine.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then set(true) end end)
	mine.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then set(false) end end)
	-- Roblox's jump button is 70 px on phones and 120 px on tablets; this sits to its left
	K.onView(function() task.wait() local v=K.view() local small=math.min(v.X,v.Y)<=500 local px,x,y=small and 78 or 120,small and 110 or 188,small and 16 or 84 local k=rootScale.Scale mine.Size=UDim2.fromOffset(px/k,px/k) mine.Position=UDim2.new(1,-x/k,1,-y/k) end)
end
-- the pick comes out by itself when you dive, and when you click under water with empty hands (after a respawn it sits in the backpack)
local wet,byMouse=false,false
local function canMine() return wet and player:GetAttribute("IntroDone")==true and not player:GetAttribute("InArena") end
local function takeOut()
	local tool,eq=currentTool() local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if tool and not eq and hum and hum.Health>0 then hum:EquipTool(tool) end
end
UIS.InputBegan:Connect(function(i,gp) if gp or i.UserInputType~=Enum.UserInputType.MouseButton1 or not canMine() then return end local tool,eq=currentTool() if tool and not eq then byMouse=true hold:Fire(true) end end)
UIS.InputEnded:Connect(function(i) if byMouse and i.UserInputType==Enum.UserInputType.MouseButton1 then byMouse=false hold:Fire(false) end end)
game:GetService("RunService").Heartbeat:Connect(function()
	local h=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	mine.Visible=K.isTouch() and h~=nil and h.Position.Y<-1 and holder.Visible
	local now=h~=nil and h.Position.Y<-2
	if now~=wet then wet=now if canMine() then takeOut() end end
end)
-- hide while the intro plays, and while in the Coral Arena (EventUI shows its own 2-slot bar)
local introDone=false
local function vis() gui.Enabled=introDone and not player:GetAttribute("InArena") end
player:GetAttributeChangedSignal("InArena"):Connect(vis)
task.spawn(function() gui.Enabled=false player.PlayerGui:WaitForChild("IntroGui",4) while player.PlayerGui:FindFirstChild("IntroGui") do gui.Enabled=false task.wait(0.25) end introDone=true vis() end)
