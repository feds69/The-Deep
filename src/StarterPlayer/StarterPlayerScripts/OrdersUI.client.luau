-- OrdersUI: the order tracker in the top-right corner (Dave the Diver style quest box, pirate-log look).
-- Shows the Daily order + 3 customer orders with progress; Deliver when you have the corals and are on the island.
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local TS=game:GetService("TweenService")
local player=Players.LocalPlayer
local T=require(RS:WaitForChild("UITheme"))
local Fn=RS:WaitForChild("Remotes"):WaitForChild("Orders")
local TITLE=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Bold)
local BODY=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)
local NUM=Font.new("rbxasset://fonts/families/SpecialElite.json")
local cam=workspace.CurrentCamera

local gui=Instance.new("ScreenGui") gui.Name="OrdersUI" gui.ResetOnSpawn=false gui.DisplayOrder=3 gui.Parent=player:WaitForChild("PlayerGui")
local box=Instance.new("Frame") box.AnchorPoint=Vector2.new(1,0) box.Position=UDim2.new(1,-16,0,16) box.Size=UDim2.fromOffset(300,60)
box.AutomaticSize=Enum.AutomaticSize.Y box.BackgroundColor3=T.Deep box.BackgroundTransparency=0.12 box.Parent=gui
Instance.new("UICorner",box).CornerRadius=UDim.new(0,10)
do local s=Instance.new("UIStroke",box) s.Color=T.Brass s.Thickness=2 s.Transparency=0.15 end
local pad=Instance.new("UIPadding",box) pad.PaddingTop=UDim.new(0,8) pad.PaddingBottom=UDim.new(0,10) pad.PaddingLeft=UDim.new(0,12) pad.PaddingRight=UDim.new(0,12)
local list=Instance.new("UIListLayout",box) list.Padding=UDim.new(0,6) list.SortOrder=Enum.SortOrder.LayoutOrder
local sc=Instance.new("UIScale",box) local function rescale() local v=cam.ViewportSize sc.Scale=math.clamp(math.min(v.X/1400,v.Y/800),0.62,1.1) end rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
local head=Instance.new("TextButton") head.BackgroundTransparency=1 head.Size=UDim2.new(1,0,0,26) head.Text="" head.LayoutOrder=0 head.Parent=box
local ht=Instance.new("TextLabel",head) ht.BackgroundTransparency=1 ht.Size=UDim2.fromScale(1,1) ht.FontFace=TITLE ht.TextSize=22 ht.TextColor3=T.Cream ht.TextXAlignment=Enum.TextXAlignment.Left ht.Text="Orders"
local streakL=Instance.new("TextLabel",head) streakL.BackgroundTransparency=1 streakL.Size=UDim2.fromScale(1,1) streakL.FontFace=NUM streakL.TextSize=14 streakL.TextColor3=T.Sun streakL.TextXAlignment=Enum.TextXAlignment.Right
local collapsed=false
local rows={}

local function toast(t)
	local l=Instance.new("TextLabel") l.AnchorPoint=Vector2.new(0.5,0) l.Position=UDim2.new(0.5,0,0,150) l.Size=UDim2.fromOffset(520,36) l.BackgroundColor3=T.Deep l.BackgroundTransparency=0.1
	l.FontFace=TITLE l.TextSize=19 l.TextColor3=T.Cream l.Text=t l.Parent=gui Instance.new("UICorner",l).CornerRadius=UDim.new(0,8)
	local s=Instance.new("UIStroke",l) s.Color=T.Sun s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border task.delay(3,function() l:Destroy() end)
end

local refresh
local function row(o,order,daily)
	local f=Instance.new("Frame") f.BackgroundColor3=daily and Color3.fromRGB(70,48,20) or T.Navy f.BackgroundTransparency=0.2 f.Size=UDim2.new(1,0,0,58) f.LayoutOrder=order f.Parent=box
	Instance.new("UICorner",f).CornerRadius=UDim.new(0,7)
	if daily then local s=Instance.new("UIStroke",f) s.Color=T.Sun s.Thickness=1.5 end
	local done=o.have>=o.qty
	local tick=Instance.new("TextLabel",f) tick.BackgroundTransparency=1 tick.Position=UDim2.fromOffset(8,6) tick.Size=UDim2.fromOffset(18,18) tick.FontFace=BODY tick.TextSize=16
	tick.TextColor3=done and Color3.fromRGB(120,230,140) or T.Muted tick.Text=(o.done and "✓") or (done and "■" or "□")
	local who=Instance.new("TextLabel",f) who.BackgroundTransparency=1 who.Position=UDim2.fromOffset(30,4) who.Size=UDim2.new(1,-110,0,20) who.FontFace=TITLE who.TextSize=16
	who.TextColor3=daily and T.Sun or T.Cream who.TextXAlignment=Enum.TextXAlignment.Left who.Text=(daily and "Daily · " or "")..o.who
	local what=Instance.new("TextLabel",f) what.BackgroundTransparency=1 what.Position=UDim2.fromOffset(30,24) what.Size=UDim2.new(1,-110,0,30) what.FontFace=BODY what.TextSize=13 what.TextWrapped=true
	what.TextColor3=T.Muted what.TextXAlignment=Enum.TextXAlignment.Left what.TextYAlignment=Enum.TextYAlignment.Top
	what.Text=o.done and "Done for today. Back tomorrow!" or (o.qty.." "..o.name.."  ("..math.min(o.have,o.qty).."/"..o.qty..")")
	local rew=Instance.new("TextLabel",f) rew.BackgroundTransparency=1 rew.AnchorPoint=Vector2.new(1,0) rew.Position=UDim2.new(1,-8,0,4) rew.Size=UDim2.fromOffset(80,18) rew.FontFace=NUM rew.TextSize=13 rew.TextColor3=T.Sun rew.TextXAlignment=Enum.TextXAlignment.Right rew.Text="+"..o.pearls
	if not o.done then
		local b=Instance.new("TextButton",f) b.AnchorPoint=Vector2.new(1,1) b.Position=UDim2.new(1,-8,1,-6) b.Size=UDim2.fromOffset(72,24) b.FontFace=TITLE b.TextSize=14 b.TextColor3=T.Cream
		b.BackgroundColor3=done and Color3.fromRGB(56,130,76) or T.Blue b.Text=done and "Deliver" or "Swap" b.AutoButtonColor=true
		Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
		b.Activated:Connect(function()
			if done then
				local ok,res=Fn:InvokeServer("deliver",o.id)
				if ok then toast(res.who.." paid you "..res.pearls.." pearls + "..res.xp.." XP"..(res.streak and ("  ·  "..res.streak.."-day streak!") or "")) else toast(res) end
			else
				if daily then toast("The Daily order can't be swapped") return end
				local ok,err=Fn:InvokeServer("reroll",o.id) if not ok then toast(err) end
			end
			refresh()
		end)
	end
	table.insert(rows,f)
end
refresh=function()
	local ok,data=Fn:InvokeServer("get") if not ok then return end
	for _,r in ipairs(rows) do r:Destroy() end rows={}
	streakL.Text=(data.streak or 0)>0 and ("🔥 "..data.streak.." day streak") or ""
	if collapsed then return end
	if data.daily then row(data.daily,1,true) end
	for i,o in ipairs(data.list) do row(o,1+i,false) end
end
head.Activated:Connect(function() collapsed=not collapsed refresh() end)

-- refresh when the bag changes (debounced) and every 20s
local pending=false
local function soon() if pending then return end pending=true task.delay(0.6,function() pending=false refresh() end) end
task.spawn(function()
	repeat task.wait(0.5) until player:GetAttribute("Loaded")
	local inv=player:WaitForChild("Inventory")
	inv.ChildAdded:Connect(function(c) c.Changed:Connect(soon) soon() end)
	for _,c in ipairs(inv:GetChildren()) do c.Changed:Connect(soon) end
	refresh()
	while true do task.wait(20) refresh() end
end)
