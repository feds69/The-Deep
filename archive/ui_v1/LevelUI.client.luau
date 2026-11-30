-- @studio: Disabled (Enabled=false in Studio)
-- Level badge + XP bar (under the pearls), +XP popups, level-up and new-title banners
local Players=game:GetService("Players") local TS=game:GetService("TweenService")
local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme")) local L=require(RS:WaitForChild("LevelConfig"))
local R=RS:WaitForChild("Remotes")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui") gui.Name="LevelUI" gui.ResetOnSpawn=false gui.DisplayOrder=6 gui.Parent=player:WaitForChild("PlayerGui")
local function tw(o,t,p,s,d) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
local function corner(p,r) local c=Instance.new("UICorner",p) c.CornerRadius=UDim.new(0,r or 10) return c end
local function stroke(p,th,c) local s=Instance.new("UIStroke",p) s.Thickness=th or 2 s.Color=c or Color3.fromRGB(8,20,44) return s end
local function label(p,txt,size,col,font)
	local l=Instance.new("TextLabel",p) l.BackgroundTransparency=1 l.Text=txt l.TextSize=size l.TextColor3=col or Color3.fromRGB(255,244,224) l.Font=font or Enum.Font.FredokaOne
	stroke(l,2) return l
end
-- ===== badge =====
local card=Instance.new("Frame",gui) card.Name="LevelCard" card.Position=UDim2.fromOffset(16,72) card.Size=UDim2.fromOffset(250,50) card.BackgroundColor3=Color3.new(1,1,1) card.BorderSizePixel=0
corner(card,25) stroke(card,3,T.Brass or Color3.fromRGB(222,178,98))
local g=Instance.new("UIGradient",card) g.Rotation=90 g.Color=ColorSequence.new(Color3.fromRGB(30,64,120),Color3.fromRGB(12,30,64))
local ring=Instance.new("Frame",card) ring.AnchorPoint=Vector2.new(0,0.5) ring.Position=UDim2.new(0,-4,0.5,0) ring.Size=UDim2.fromOffset(58,58) ring.BackgroundColor3=Color3.fromRGB(255,127,107) ring.BorderSizePixel=0 corner(ring,99) stroke(ring,3,T.Brass or Color3.fromRGB(222,178,98))
local lvT=label(ring,"1",24) lvT.Size=UDim2.fromScale(1,0.7) lvT.Position=UDim2.fromScale(0,0.25)
local lvS=label(ring,"LV",11) lvS.Size=UDim2.fromScale(1,0.3) lvS.Position=UDim2.fromScale(0,0.06)
local title=label(card,"Beach Paddler",16) title.TextXAlignment=Enum.TextXAlignment.Left title.Position=UDim2.fromOffset(62,4) title.Size=UDim2.new(1,-70,0,20)
local barBg=Instance.new("Frame",card) barBg.Position=UDim2.fromOffset(62,28) barBg.Size=UDim2.new(1,-74,0,12) barBg.BackgroundColor3=Color3.fromRGB(8,22,48) barBg.BorderSizePixel=0 corner(barBg,99)
local fill=Instance.new("Frame",barBg) fill.Size=UDim2.fromScale(0,1) fill.BackgroundColor3=Color3.new(1,1,1) fill.BorderSizePixel=0 corner(fill,99)
local fg=Instance.new("UIGradient",fill) fg.Color=ColorSequence.new(Color3.fromRGB(110,220,255),Color3.fromRGB(255,214,120))
local xpT=label(barBg,"0 / 100",10) xpT.Size=UDim2.fromScale(1,1) xpT.ZIndex=3
local function refresh(animate)
	local lv=player:GetAttribute("Level") or 1 local xp=player:GetAttribute("XP") or 0 local need=player:GetAttribute("XPNeed") or L.xpFor(lv)
	local ti=L.titleFor(lv)
	lvT.Text=tostring(lv) title.Text=ti.name title.TextColor3=ti.color
	local f=lv>=L.MaxLevel and 1 or math.clamp(xp/need,0,1)
	if animate then tw(fill,0.35,{Size=UDim2.fromScale(f,1)}) else fill.Size=UDim2.fromScale(f,1) end
	xpT.Text=lv>=L.MaxLevel and "MAX" or (xp.." / "..need)
end
for _,a in ipairs({"Level","XP","XPNeed"}) do player:GetAttributeChangedSignal(a):Connect(function() refresh(true) end) end
refresh(false)
-- hide during the intro, like the HUD
task.spawn(function() gui.Enabled=false player.PlayerGui:WaitForChild("IntroGui",4) while player.PlayerGui:FindFirstChild("IntroGui") do gui.Enabled=false task.wait(0.25) end gui.Enabled=true end)
-- ===== +XP popups =====
R.XPGain.OnClientEvent:Connect(function(amount)
	local t=label(gui,"+"..amount.." XP",18,Color3.fromRGB(140,230,255)) t.AnchorPoint=Vector2.new(0,0.5)
	t.Position=UDim2.fromOffset(270,100) t.Size=UDim2.fromOffset(120,24) t.TextXAlignment=Enum.TextXAlignment.Left
	tw(t,0.9,{Position=UDim2.fromOffset(270,78),TextTransparency=1}) tw(t:FindFirstChildOfClass("UIStroke"),0.9,{Transparency=1})
	game.Debris:AddItem(t,1)
	local sc=card:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",card)
	sc.Scale=1.05 tw(sc,0.25,{Scale=1},Enum.EasingStyle.Back)
end)
-- ===== level up / new title =====
local queue={} local showing=false
local function play(id,vol,pitch) local s=Instance.new("Sound") s.SoundId=id s.Volume=vol s.PlaybackSpeed=pitch or 1 s.Parent=workspace.CurrentCamera s:Play() game.Debris:AddItem(s,4) end
local function show(lv,milestone,reward)
	showing=true
	local ti=L.titleFor(lv)
	local box=Instance.new("Frame",gui) box.AnchorPoint=Vector2.new(0.5,0.5) box.Position=UDim2.fromScale(0.5,0.3) box.Size=UDim2.fromOffset(milestone and 460 or 300,milestone and 150 or 86)
	box.BackgroundColor3=Color3.new(1,1,1) box.BorderSizePixel=0 corner(box,18) stroke(box,4,milestone and ti.color or (T.Brass or Color3.fromRGB(222,178,98)))
	local bg=Instance.new("UIGradient",box) bg.Rotation=90 bg.Color=ColorSequence.new(Color3.fromRGB(30,64,120),Color3.fromRGB(10,26,56))
	local sc=Instance.new("UIScale",box) sc.Scale=0.4
	local top=label(box,milestone and "NEW TITLE" or "LEVEL UP",milestone and 18 or 16,Color3.fromRGB(255,214,120)) top.Size=UDim2.new(1,0,0,22) top.Position=UDim2.fromOffset(0,8)
	local big=label(box,milestone and ti.name or ("Level "..lv),milestone and 38 or 34,milestone and ti.color or Color3.fromRGB(255,244,224)) big.Size=UDim2.new(1,0,0,44) big.Position=UDim2.fromOffset(0,30)
	if milestone then
		local line=label(box,ti.line,16,Color3.fromRGB(210,226,240),Enum.Font.GothamMedium) line.Size=UDim2.new(1,-30,0,20) line.Position=UDim2.fromOffset(15,80)
		local rw=label(box,"Level "..lv.."  ·  +"..reward.." pearls",16,Color3.fromRGB(140,230,255)) rw.Size=UDim2.new(1,0,0,22) rw.Position=UDim2.fromOffset(0,112)
		play("rbxasset://sounds/electronicpingshort.wav",0.6,0.8) task.delay(0.15,function() play("rbxasset://sounds/electronicpingshort.wav",0.6,1.2) end)
	else
		play("rbxasset://sounds/electronicpingshort.wav",0.5,1.2)
	end
	tw(sc,0.35,{Scale=1},Enum.EasingStyle.Back)
	task.wait(milestone and 3.2 or 1.6)
	tw(sc,0.25,{Scale=0.6}) for _,d in ipairs(box:GetDescendants()) do if d:IsA("TextLabel") then tw(d,0.25,{TextTransparency=1}) elseif d:IsA("UIStroke") then tw(d,0.25,{Transparency=1}) end end
	tw(box,0.25,{BackgroundTransparency=1}).Completed:Wait() box:Destroy()
	showing=false
	if #queue>0 then local n=table.remove(queue,1) task.spawn(show,table.unpack(n)) end
end
R.LevelUp.OnClientEvent:Connect(function(lv,milestone,reward)
	if showing then
		-- collapse plain level-ups in a burst, always keep milestones
		table.insert(queue,{lv,milestone,reward})
	else task.spawn(show,lv,milestone,reward) end
end)
