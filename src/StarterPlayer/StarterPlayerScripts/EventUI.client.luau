-- EventUI: Golden Coral countdown, Coral Arena HUD (Golden Coral, Battle and Ranked), arena combat input and harpoon FX
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local Debris=game:GetService("Debris")
local T=require(RS:WaitForChild("UITheme"))
local R=RS:WaitForChild("Remotes")
local GE=R:WaitForChild("GoldenEvent") local HF=R:WaitForChild("HarpoonFire") local AS=R:WaitForChild("ArenaSwing") local FX=R:WaitForChild("ArenaFX")
local GUN=RS:WaitForChild("ArenaAssets"):WaitForChild("HarpoonGun")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera
local K=require(RS:WaitForChild("ReefKit"))
local GOLD=K.GOLD
local RED=Color3.fromRGB(255,96,96)
local HIT_SFX="rbxassetid://9118612665"
local function now() return workspace:GetServerTimeNow() end

local gui=Instance.new("ScreenGui") gui.Name="EventUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=5 gui.Parent=player:WaitForChild("PlayerGui")
-- same scaling rule as the HUD so phones and big monitors match
local root=Instance.new("Frame",gui) root.BackgroundTransparency=1 root.Size=UDim2.fromScale(1,1) root.ZIndex=2
local rootScale=Instance.new("UIScale",root)
K.onView(function() local v=K.view() local k=math.clamp(math.min(v.X/1500,v.Y/790),0.6,1.25) rootScale.Scale=k root.Size=UDim2.fromOffset(v.X/k,v.Y/k) end)
-- stay hidden while the intro cinematic plays
task.spawn(function() gui.Enabled=false player.PlayerGui:WaitForChild("IntroGui",4) while player.PlayerGui:FindFirstChild("IntroGui") do task.wait(0.25) end gui.Enabled=true end)

local function sfx(id,vol,pitch,parent)
	local s=Instance.new("Sound") s.SoundId=id s.Volume=vol or 0.5 s.PlaybackSpeed=pitch or 1 s.Parent=parent or gui s:Play() Debris:AddItem(s,4) return s
end
local function label(parent,text,size,col,props)
	if K.isPhone() and size<24 then size=math.ceil(size*1.35) end -- readable on a small screen
	local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.FontFace=K.H l.Text=text l.TextSize=size l.TextColor3=col or T.Cream l.Parent=parent
	local st=Instance.new("UIStroke",l) st.Thickness=math.clamp(size/12,1.3,4) st.Color=K.INK
	if props then for k,v in pairs(props) do l[k]=v end end
	return l
end
local function panel(parent,size,pos,anchor,accent)
	local p=Instance.new("Frame") p.Size=size p.Position=pos p.AnchorPoint=anchor or Vector2.new(0.5,0) p.BackgroundColor3=Color3.new(1,1,1) p.BorderSizePixel=0 p.Parent=parent
	T.corner(p,12) T.gradient(p,Color3.fromRGB(28,33,56),K.INK)
	local st=Instance.new("UIStroke",p) st.Thickness=2.5 st.Color=accent or K.LINE st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	return p,st
end
local function fmt(s) s=math.max(0,math.ceil(s)) return string.format("%d:%02d",s//60,s%60) end

-- screen edge glow (used for 'inside the ring' and for taking damage)
local edge=Instance.new("Frame",gui) edge.Size=UDim2.fromScale(1,1) edge.BackgroundTransparency=1 edge.ZIndex=1
local edgeSt=Instance.new("UIStroke",edge) edgeSt.Thickness=26 edgeSt.Color=GOLD edgeSt.Transparency=1
local edgeGrad=Instance.new("UIGradient",edgeSt) edgeGrad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(0.5,0.6),NumberSequenceKeypoint.new(1,0.2)})
local flash=Instance.new("Frame",gui) flash.Size=UDim2.fromScale(1,1) flash.BackgroundColor3=Color3.fromRGB(255,236,180) flash.BackgroundTransparency=1 flash.BorderSizePixel=0 flash.ZIndex=60

local dark=Instance.new("Frame",gui) dark.Name="Dark" dark.Size=UDim2.fromScale(1,1) dark.BackgroundColor3=K.INK dark.BackgroundTransparency=1 dark.BorderSizePixel=0 dark.ZIndex=48 -- while you are knocked out

-- center shout (FIGHT!, bonuses, eliminated)
local shout=label(root,"",64,T.Cream,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.36),Size=UDim2.fromOffset(700,80),ZIndex=50,TextTransparency=1})
local shoutSc=Instance.new("UIScale",shout)
local shoutId,shoutEnds=0,0
local function doShout(text,col,size,hold)
	shoutId+=1 local id=shoutId shoutEnds=os.clock()+(hold or 0.9)+0.3
	shout.Text=text shout.TextColor3=col or T.Cream shout.TextSize=size or 64
	shout.TextTransparency=0 shout.UIStroke.Transparency=0 shoutSc.Scale=1.5
	TS:Create(shoutSc,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Scale=1}):Play()
	task.delay(hold or 0.9,function() if id==shoutId then TS:Create(shout,TweenInfo.new(0.35),{TextTransparency=1}):Play() TS:Create(shout.UIStroke,TweenInfo.new(0.35),{Transparency=1}):Play() end end)
end

------------------------------------------------------------------ GOLDEN CORAL COUNTDOWN
local gold={active=false}
local gp,gst=panel(root,UDim2.fromOffset(K.isPhone() and 560 or 440,118),UDim2.new(0.5,0,0,-140),Vector2.new(0.5,0),GOLD) gp.ZIndex=20
local gpSc=Instance.new("UIScale",gp)
local gTitle=label(gp,"Golden Coral",22,GOLD,{Size=UDim2.new(1,0,0,26),Position=UDim2.fromOffset(0,8),ZIndex=21})
local gNum=label(gp,"15",46,T.Cream,{Size=UDim2.new(1,0,0,50),Position=UDim2.fromOffset(0,32),ZIndex=21})
local gNumSc=Instance.new("UIScale",gNum)
local gBarBg=Instance.new("Frame",gp) gBarBg.BackgroundColor3=T.Ink gBarBg.BorderSizePixel=0 gBarBg.Position=UDim2.new(0,18,0,84) gBarBg.Size=UDim2.new(1,-36,0,6) gBarBg.ZIndex=21 T.corner(gBarBg,3)
local gBar=Instance.new("Frame",gBarBg) gBar.BackgroundColor3=GOLD gBar.BorderSizePixel=0 gBar.Size=UDim2.fromScale(1,1) gBar.ZIndex=22 T.corner(gBar,3)
local gSub=label(gp,"",15,T.Muted,{Size=UDim2.new(1,-20,0,20),Position=UDim2.new(0,10,1,-27),ZIndex=21,FontFace=K.F})
local function showGold(on)
	local _,bar=K.topbar() local x,y,k,v=0,K.isTouch() and K.below() or 64,rootScale.Scale,K.view() -- tablets: under the level
	if K.isPhone() then -- between the menu and the depth; on short phones under the menu
		local left,right=306,v.X-156
		if right-left>=gp.Size.X.Offset*k then x,y=((left+right)/2-v.X/2)/k,bar/k+8 else y=(bar+68)/k end
	end
	player:SetAttribute("EventPanel",on or nil) -- on phones the goal bar makes room for it
	if on then gp.Position=UDim2.new(0.5,x,0,-140) end
	K.D.tw(gp,on and 0.45 or 0.35,{Position=UDim2.new(0.5,on and x or gp.Position.X.Offset,0,on and y or -140)},on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,on and Enum.EasingDirection.Out or Enum.EasingDirection.In)
end
-- world marker
local markerPart=Instance.new("Part") markerPart.Anchored=true markerPart.CanCollide=false markerPart.CanQuery=false markerPart.CanTouch=false markerPart.Transparency=1 markerPart.Size=Vector3.one
local marker=Instance.new("BillboardGui") marker.Size=UDim2.fromOffset(90,70) marker.AlwaysOnTop=true marker.LightInfluence=0 marker.Enabled=false marker.Adornee=markerPart marker.Parent=gui
local dia=Instance.new("Frame",marker) dia.AnchorPoint=Vector2.new(0.5,0.5) dia.Position=UDim2.new(0.5,0,0,18) dia.Size=UDim2.fromOffset(20,20) dia.Rotation=45 dia.BackgroundColor3=GOLD dia.BorderSizePixel=0
local ds=Instance.new("UIStroke",dia) ds.Thickness=3 ds.Color=T.Ink
local mDist=label(marker,"",16,T.Cream,{Size=UDim2.new(1,0,0,20),Position=UDim2.fromOffset(0,36)})

local function myRoot() local c=player.Character return c and c:FindFirstChild("HumanoidRootPart") end

RunService.RenderStepped:Connect(function()
	if not gold.active then return end
	local left=gold.endsAt-now()
	local hrp=myRoot()
	local inside=hrp and (hrp.Position-gold.pos).Magnitude<=gold.radius
	local sec=math.max(0,math.ceil(left))
	gNum.Text=tostring(sec)
	gBar.Size=UDim2.fromScale(math.clamp(left/gold.total,0,1),1)
	local urgent=sec<=5
	gNum.TextColor3=urgent and RED or T.Cream gBar.BackgroundColor3=urgent and RED or GOLD
	if sec~=gold.lastSec and left>0 then
		gold.lastSec=sec
		sfx("rbxasset://sounds/clickfast.wav",urgent and 0.8 or 0.45,urgent and 0.8 or 0.6)
		if urgent then sfx("rbxasset://sounds/electronicpingshort.wav",0.25,0.4) end
		gNumSc.Scale=urgent and 1.45 or 1.2 TS:Create(gNumSc,TweenInfo.new(0.3,Enum.EasingStyle.Back),{Scale=1}):Play()
	end
	if hrp then
		local d=math.floor((hrp.Position-gold.pos).Magnitude+0.5)
		mDist.Text=inside and "In range" or (d.." m")
		mDist.TextColor3=inside and Color3.fromRGB(140,255,170) or T.Cream
		gSub.Text=inside and "You're in! Stay inside the ring." or ("Swim into the ring: "..d.." m away, "..gold.depth.." m deep")
		gSub.TextColor3=inside and Color3.fromRGB(140,255,170) or T.Muted
	end
	edgeSt.Color=GOLD
	edgeSt.Transparency=inside and (0.35+0.25*math.sin(os.clock()*6)) or 1
	if left<=0 then gSub.Text="..." end
end)

local function endGold(text,hold)
	gold.active=false marker.Enabled=false edgeSt.Transparency=1
	if text then gSub.Text=text gSub.TextColor3=T.Cream gNum.Text="" end
	task.delay(hold or 2.5,function() if not gold.active then showGold(false) end end)
end

------------------------------------------------------------------ ARENA HUD
local ar={active=false,mode="last",startAt=0,endsAt=0,hCd=2.5,pCd=1.5,maxShots=5,localReady=0,pickReadyAt=0,alive=0,me=0,best=0,downTo=0}
local top,topSt=panel(root,UDim2.fromOffset(360,84),UDim2.new(0.5,0,0,16),Vector2.new(0.5,0),GOLD) top.Visible=false top.ZIndex=20
local topLine=label(top,"",44,K.WHITE,{Size=UDim2.new(1,0,0,54),Position=UDim2.fromOffset(0,2),ZIndex=21})
local topSub=label(top,"",16,GOLD,{Size=UDim2.new(1,0,0,22),Position=UDim2.fromOffset(0,53),ZIndex=21,FontFace=K.F})
-- Reef Defence: your coral on the left, theirs on the right
local TEAM={Color3.fromRGB(255,104,96),Color3.fromRGB(60,200,206)}
local hpRow=Instance.new("Frame",top) hpRow.BackgroundTransparency=1 hpRow.Position=UDim2.fromOffset(14,80) hpRow.Size=UDim2.new(1,-28,0,32) hpRow.Visible=false
local setMine,mineBar=K.meter(hpRow,TEAM[1],{Size=UDim2.new(0.5,-5,1,0),ZIndex=21},15)
local setTheirs,theirBar=K.meter(hpRow,TEAM[2],{Position=UDim2.new(0.5,5,0,0),Size=UDim2.new(0.5,-5,1,0),ZIndex=21},15)
local function myTeam() return player:GetAttribute("ArenaTeam") or 1 end
local function paintHP(hp)
	local mine,theirs=myTeam()==1 and hp.a or myTeam()==2 and hp.b,myTeam()==1 and hp.b or myTeam()==2 and hp.a
	mineBar.Visible=mine~=nil theirBar.Position=mine and UDim2.new(0.5,5,0,0) or UDim2.new() theirBar.Size=mine and UDim2.new(0.5,-5,1,0) or UDim2.fromScale(1,1)
	if mine then setMine(mine,"Your coral",TEAM[myTeam()],0.2) end
	if theirs then setTheirs(theirs,mine and "Their coral" or "The coral",TEAM[3-myTeam()],0.2) end
end
-- what to do with which coral, over the corals themselves
local signs={}
local function coralSigns(on)
	for _,b in signs do b:Destroy() end signs={}
	if not on then return end
	for t=1,2 do task.spawn(function()
		local live=workspace:WaitForChild("ArenaLive",3) local m=live and live:WaitForChild("TeamCoral"..t,3) if not m or not ar.active then return end
		local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(200,44) b.StudsOffsetWorldSpace=Vector3.new(0,m:GetExtentsSize().Y/2+2.5,0) b.AlwaysOnTop=true b.LightInfluence=0 b.Adornee=m b.Parent=gui signs[t]=b
		label(b,t==myTeam() and "Protect" or "Smash it",22,TEAM[t],{Size=UDim2.fromScale(1,1)})
	end) end
end

local bar=Instance.new("Frame",root) bar.BackgroundTransparency=1 bar.AnchorPoint=Vector2.new(0.5,1) bar.Position=UDim2.new(0.5,0,1,-24) bar.Size=UDim2.fromOffset(240,110) bar.Visible=false
local slots={}
local function makeSlot(i,x,name)
	local b=Instance.new("TextButton",bar) b.Text="" b.AutoButtonColor=false b.BackgroundTransparency=1 b.AnchorPoint=Vector2.new(0.5,1) b.Position=UDim2.new(0.5,x,1,0) b.Size=UDim2.fromOffset(110,110)
	local sc=Instance.new("UIScale",b)
	local port=K.plate(b,{Size=UDim2.fromScale(1,1)}) port.ClipsDescendants=true K.sprite(port,"glow",i==1 and K.RAR.Legendary[1] or K.RAR.Rare[1],0.35,{Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(1.2,1.2)}) K.ring(b,false)
	local key=label(b,tostring(i),16,T.Cream,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(18,18),Size=UDim2.fromOffset(24,24),BackgroundTransparency=0.25,BackgroundColor3=K.INK,ZIndex=12})
	T.corner(key,6) key.TextSize=13 key.Visible=not K.isTouch()
	local nm=label(b,name,15,T.Cream,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-4),Size=UDim2.fromOffset(150,18),ZIndex=12,TextTransparency=1})
	local cool=Instance.new("Frame",b) cool.AnchorPoint=Vector2.new(0.5,0.5) cool.Position=UDim2.fromScale(0.5,0.5) cool.Size=UDim2.fromScale(1,1) cool.BackgroundColor3=Color3.fromRGB(6,16,34) cool.BackgroundTransparency=0.35 cool.BorderSizePixel=0 cool.ZIndex=10 cool.Visible=false T.corner(cool,34)
	local coolT=label(cool,"",22,T.Cream,{Size=UDim2.fromScale(1,1),ZIndex=11})
	nm.Visible=false slots[i]={btn=b,sc=sc,port=port,nm=nm,cool=cool,coolT=coolT}
	return slots[i]
end
local s1=makeSlot(1,-63,"Harpoon")
local s2=makeSlot(2,63,"Pickaxe")
-- harpoon gun icon (rendered from the Blender model, same style as the other item icons)
do local ic=T.icon(s1.port,"harpoon",84) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.new(0.5,0,0.5,-6) for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=7 end end ic.ZIndex=7 end
local pickIcon
local function setPickIcon()
	if pickIcon then pickIcon:Destroy() end
	local id=player:GetAttribute("Pick") or "coral"
	pickIcon=K.gear(s2.port,id,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(94,94),ZIndex=7},0.94,-35)
end
setPickIcon() player:GetAttributeChangedSignal("Pick"):Connect(setPickIcon)
-- ammo pips under the harpoon slot
local pipRow=Instance.new("Frame",s1.port) pipRow.BackgroundTransparency=1 pipRow.AnchorPoint=Vector2.new(0.5,1) pipRow.Position=UDim2.new(0.5,0,1,-7) pipRow.Size=UDim2.fromOffset(100,8) pipRow.ZIndex=9
local pl=Instance.new("UIListLayout",pipRow) pl.FillDirection=Enum.FillDirection.Horizontal pl.HorizontalAlignment=Enum.HorizontalAlignment.Center pl.Padding=UDim.new(0,4)
local pips={}
for i=1,5 do local p=Instance.new("Frame",pipRow) p.Size=UDim2.fromOffset(14,8) p.BorderSizePixel=0 p.BackgroundColor3=GOLD p.ZIndex=9 T.corner(p,3) local st=Instance.new("UIStroke",p) st.Color=K.INK st.Thickness=1.5 pips[i]=p end
local hint=label(bar,"",16,K.WHITE,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-74),Size=UDim2.fromOffset(460,22),FontFace=K.F})
local lastAmmo=nil
local function refreshAmmo()
	local n=player:GetAttribute("Harpoons") or 0
	for i,p in ipairs(pips) do
		p.BackgroundColor3=i<=n and GOLD or Color3.fromRGB(46,52,80)
	end
	if lastAmmo and n>lastAmmo then for i=lastAmmo+1,n do local p=pips[i] if p then p.Size=UDim2.fromOffset(18,14) TS:Create(p,TweenInfo.new(0.35,Enum.EasingStyle.Back),{Size=UDim2.fromOffset(14,8)}):Play() end end end
	lastAmmo=n
end
player:GetAttributeChangedSignal("Harpoons"):Connect(refreshAmmo)

-- kill feed
local feed=Instance.new("Frame",root) feed.BackgroundTransparency=1 feed.AnchorPoint=Vector2.new(1,0) feed.Position=UDim2.new(1,-24,0,62) feed.Size=UDim2.fromOffset(330,200)
local fl=Instance.new("UIListLayout",feed) fl.Padding=UDim.new(0,6) fl.HorizontalAlignment=Enum.HorizontalAlignment.Right fl.SortOrder=Enum.SortOrder.LayoutOrder
local feedN=0
local function addFeed(rich)
	feedN+=1
	local f,st=panel(feed,UDim2.fromOffset(0,42),UDim2.new(),Vector2.zero,K.LINE) f.LayoutOrder=feedN st.Thickness=2 f.AutomaticSize=Enum.AutomaticSize.X -- as wide as its words
	local side=Instance.new("UIPadding",f) side.PaddingLeft=UDim.new(0,16) side.PaddingRight=UDim.new(0,16)
	local l=label(f,rich,15,T.Cream,{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,RichText=true})
	local kids={} for _,c in ipairs(feed:GetChildren()) do if c:IsA("Frame") then table.insert(kids,c) end end
	if #kids>5 then table.sort(kids,function(a,b) return a.LayoutOrder<b.LayoutOrder end) kids[1]:Destroy() end
	task.delay(6,function() if f.Parent then TS:Create(f,TweenInfo.new(0.4),{BackgroundTransparency=1}):Play() TS:Create(l,TweenInfo.new(0.4),{TextTransparency=1}):Play() TS:Create(st,TweenInfo.new(0.4),{Transparency=1}):Play() Debris:AddItem(f,0.5) end end)
end

-- hit marker
local hm=Instance.new("Frame",gui) hm.AnchorPoint=Vector2.new(0.5,0.5) hm.Size=UDim2.fromOffset(28,28) hm.BackgroundTransparency=1 hm.ZIndex=55 hm.Visible=false
for i=0,3 do local s=Instance.new("Frame",hm) s.AnchorPoint=Vector2.new(0.5,0.5) s.BorderSizePixel=0 s.BackgroundColor3=Color3.new(1,1,1) s.Size=UDim2.fromOffset(4,10)
	local a=math.rad(45+i*90) s.Position=UDim2.new(0.5,math.cos(a)*9,0.5,math.sin(a)*9) s.Rotation=45+i*90+90 end
local hmId=0
local function showHit(kill)
	hmId+=1 local id=hmId
	local m=UIS:GetMouseLocation()
	if UIS.MouseBehavior==Enum.MouseBehavior.LockCenter then m=cam.ViewportSize/2 end
	hm.Position=UDim2.fromOffset(m.X,m.Y) hm.Visible=true
	for _,s in ipairs(hm:GetChildren()) do s.BackgroundColor3=kill and RED or Color3.new(1,1,1) end
	task.delay(0.22,function() if id==hmId then hm.Visible=false end end)
end

-- results banner
local big=K.isPhone() -- the words are bigger on a phone, so they get more room
local res,resSt=panel(root,UDim2.fromOffset(big and 530 or 420,big and 166 or 150),UDim2.fromScale(0.5,0.3),Vector2.new(0.5,0.5),GOLD) res.Visible=false res.ZIndex=45
local resSc=Instance.new("UIScale",res)
local resHead=Instance.new("ImageLabel",res) resHead.BackgroundColor3=Color3.fromRGB(12,30,64) resHead.Size=UDim2.fromOffset(96,96) resHead.Position=UDim2.fromOffset(22,27) resHead.ZIndex=46 T.corner(resHead,48) local rhs=Instance.new("UIStroke",resHead) rhs.Color=GOLD rhs.Thickness=3
local resCoral -- a coral in the frame when nobody won
local resTitle=label(res,"Winner",18,GOLD,{Size=UDim2.new(1,-140,0,22),Position=UDim2.fromOffset(130,24),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=46})
local resName=label(res,"",32,T.Cream,{Size=UDim2.new(1,-140,0,40),Position=UDim2.fromOffset(130,46),TextXAlignment=Enum.TextXAlignment.Left,TextScaled=true,ZIndex=46})
local resSub=label(res,"",16,T.Muted,{Size=UDim2.new(1,-140,0,big and 60 or 42),Position=UDim2.fromOffset(130,90),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=46})

------------------------------------------------------------------ arena state
local function equipped() local c=player.Character return c and c:FindFirstChildOfClass("Tool") end
local function findTool(isGun)
	local c=player.Character local bp=player:FindFirstChildOfClass("Backpack")
	for _,cont in ipairs({c,bp}) do if cont then for _,t in ipairs(cont:GetChildren()) do if t:IsA("Tool") and ((t.Name=="HarpoonGun")==isGun) then return t end end end end
end
local function equipSlot(i)
	if not ar.active or ar.mode=="rush" then return end
	local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid") if not hum or hum.Health<=0 then return end
	local t=findTool(i==1) if not t then return end
	if t.Parent==player.Character then hum:UnequipTools() else hum:EquipTool(t) end
	sfx("rbxasset://sounds/clickfast.wav",0.3,1.2)
end
s1.btn.MouseButton1Click:Connect(function() equipSlot(1) end)
s2.btn.MouseButton1Click:Connect(function() equipSlot(2) end)
UIS.InputBegan:Connect(function(i,gp)
	if gp or not ar.active then return end
	if i.KeyCode==Enum.KeyCode.One then equipSlot(1)
	elseif i.KeyCode==Enum.KeyCode.Two then equipSlot(2)
	elseif i.KeyCode==Enum.KeyCode.Q or i.KeyCode==Enum.KeyCode.ButtonL1 then local e=equipped() equipSlot((e and e.Name=="HarpoonGun") and 2 or 1) end
end)

local mouse=player:GetMouse()
local function aimPoint()
	local char=player.Character
	local ex={char,workspace:FindFirstChild("ArenaProjectiles"),cam}
	local arena=workspace:FindFirstChild("Arena") if arena then table.insert(ex,arena:FindFirstChild("Decor")) table.insert(ex,arena:FindFirstChild("Ambience")) end
	local p=RaycastParams.new() p.FilterType=Enum.RaycastFilterType.Exclude p.FilterDescendantsInstances=ex
	local ray
	if UIS.MouseBehavior==Enum.MouseBehavior.LockCenter then local v=cam.ViewportSize/2 ray=cam:ViewportPointToRay(v.X,v.Y)
	elseif UIS.TouchEnabled and not UIS.MouseEnabled then ray=cam:ScreenPointToRay(mouse.X,mouse.Y)
	else local m=UIS:GetMouseLocation() ray=cam:ViewportPointToRay(m.X,m.Y) end
	local r=workspace:Raycast(ray.Origin,ray.Direction*400,p)
	return r and r.Position or ray.Origin+ray.Direction*400
end

local hooked=setmetatable({},{__mode="k"})
local function hookTool(tool)
	if hooked[tool] or not tool:IsA("Tool") then return end hooked[tool]=true
	tool.Activated:Connect(function()
		if not ar.active or not player:GetAttribute("InArena") then return end
		if now()<ar.startAt or now()<ar.downTo then return end
		if tool.Name=="HarpoonGun" then
			local ammo=player:GetAttribute("Harpoons") or 0
			if ammo<=0 then sfx("rbxasset://sounds/clickfast.wav",0.6,0.5) hint.Text=K.isTouch() and "Out of harpoons. Tap your pickaxe" or "Out of harpoons. Press 2 for your pickaxe" hint.TextColor3=RED return end
			local ready=math.max(player:GetAttribute("HarpoonReadyAt") or 0,ar.localReady)
			if now()<ready-0.05 then return end
			ar.localReady=now()+ar.hCd
			HF:FireServer(aimPoint())
			sfx("rbxasset://sounds/swoosh.wav",0.7,0.55)
			cam.FieldOfView+=3 TS:Create(cam,TweenInfo.new(0.25),{FieldOfView=cam.FieldOfView-3}):Play()
		else
			if now()<ar.pickReadyAt then return end
			ar.pickReadyAt=now()+ar.pCd
			local c=player.Character if c then c:SetAttribute("SwingT",os.clock()) end
			sfx("rbxasset://sounds/swoosh.wav",0.45,1.25)
			AS:FireServer()
		end
	end)
end
local function hookChar(c)
	for _,t in ipairs(c:GetChildren()) do hookTool(t) end
	c.ChildAdded:Connect(hookTool)
end
if player.Character then hookChar(player.Character) end
player.CharacterAdded:Connect(hookChar)

local function stopArena()
	ar.active=false top.Visible=false bar.Visible=false hint.Text="" coralSigns(false)
	mouse.Icon=""
	for _,s in ipairs(slots) do s.cool.Visible=false end
end

RunService.RenderStepped:Connect(function()
	if not ar.active then return end
	if not player:GetAttribute("InArena") and now()>ar.startAt+1 then stopArena() return end
	local t=now()
	topLine.Text=t<ar.startAt and "Get ready" or fmt(ar.endsAt-t)
	if ar.mode=="last" then topSub.Text=ar.alive..(ar.alive==1 and " diver left" or " divers left")
	elseif ar.mode=="teams" then topSub.Text=ar.solo and "Smash the coral" or "You are "..(myTeam()==1 and "red" or "blue")
	else local what=ar.mode=="rush" and (ar.me==1 and " coral" or " corals") or ar.solo and " fish" or (ar.me==1 and " knock-out" or " knock-outs") topSub.Text=ar.solo and ar.me..what or "You: "..ar.me..what.."     Best: "..ar.best end
	if ar.mode=="rush" then mouse.Icon="" return end
	local e=equipped()
	local gunEq=e and e.Name=="HarpoonGun" local pickEq=e and not gunEq
	for i,s in ipairs(slots) do local on=(i==1 and gunEq) or (i==2 and pickEq)
		s.btn.Ring.Visible=on==true
	end
	local ammo=player:GetAttribute("Harpoons") or 0
	local hLeft=math.max(player:GetAttribute("HarpoonReadyAt") or 0,ar.localReady)-t
	s1.cool.Visible=hLeft>0 or ammo<=0
	s1.coolT.Text=ammo<=0 and "Empty" or string.format("%.1f",math.max(hLeft,0)) s1.coolT.TextSize=ammo<=0 and 15 or 22
	local pLeft=ar.pickReadyAt-t
	s2.cool.Visible=pLeft>0 s2.coolT.Text=string.format("%.1f",math.max(pLeft,0))
	if gunEq then mouse.Icon=(hLeft>0 or ammo<=0) and "rbxasset://textures/GunWaitCursor.png" or "rbxasset://textures/GunCursor.png" else mouse.Icon="" end
	if ammo>0 then hint.Text=gunEq and (K.isTouch() and "Tap" or "Click")..(ar.mode=="teams" and (ar.solo and " to fire at the coral" or " to fire at their coral or at a diver") or ar.mode=="kos" and ar.solo and " to fire at the fish" or " to fire. 2 hits knock a diver out") or pickEq and ar.mode=="teams" and "Get close and swing at their coral" or (pickEq and "Knock someone out to win a harpoon" or K.isTouch() and "Tap the harpoon or the pickaxe" or "Press 1 for harpoon, 2 for pickaxe") hint.TextColor3=K.WHITE end
end)

------------------------------------------------------------------ jumps between the reef, the arena and the island
local function clearFlash() if flash.BackgroundTransparency<1 then TS:Create(flash,TweenInfo.new(0.7),{BackgroundTransparency=1}):Play() end end
-- a short dark screen on the way home: the far land still draws roughly for a second after the jump
local veilGui=Instance.new("ScreenGui") veilGui.Name="ArenaVeil" veilGui.ResetOnSpawn=false veilGui.IgnoreGuiInset=true veilGui.DisplayOrder=65 veilGui.Enabled=false veilGui.Parent=player.PlayerGui
local veil=Instance.new("Frame",veilGui) veil.Size=UDim2.fromScale(1,1) veil.BackgroundColor3=K.INK veil.BorderSizePixel=0 veil.BackgroundTransparency=1
local veilId=0
local function goHome(after)
	veilId+=1 local my=veilId
	task.wait(after) if my~=veilId then return end
	veilGui.Enabled=true K.D.tw(veil,0.3,{BackgroundTransparency=0})
	local back=false local c=player.CharacterAdded:Connect(function() back=true end)
	local t=os.clock() while not back and os.clock()-t<5 do task.wait(0.05) end c:Disconnect()
	task.wait(1) K.D.tw(veil,0.5,{BackgroundTransparency=1})
	task.wait(0.5) if my==veilId then veilGui.Enabled=false end
end

-- wherever you land in the arena, the camera looks over your shoulder to the middle of it
local function faceArena()
	task.spawn(function()
		local A,t=workspace.Arena:GetAttribute("Center"),os.clock()
		local h repeat h=myRoot() RunService.RenderStepped:Wait() until h and (h.Position-A).Magnitude<150 or os.clock()-t>2
		if not h or cam.CameraType~=Enum.CameraType.Custom then return end
		task.wait(0.05) h=myRoot() if not h then return end
		local to=(A-h.Position)*Vector3.new(1,0,1) to=to.Magnitude>1 and to.Unit or h.CFrame.LookVector
		for _=1,3 do cam.CFrame=CFrame.lookAt(h.Position-to*12+Vector3.new(0,5.5,0),h.Position+to*8+Vector3.new(0,1.5,0)) RunService.RenderStepped:Wait() end
	end)
end

------------------------------------------------------------------ messages
GE.OnClientEvent:Connect(function(m)
	if type(m)~="table" then return end
	if m.t=="spawn" then
		local ts=player:GetAttribute("TutorialStep") if ts and ts~="done" then return end -- first learn to mine; the next one comes soon enough
		gold={active=true,pos=m.pos,radius=m.radius,endsAt=m.endsAt,total=math.max(m.endsAt-now(),1),depth=m.depth or 0}
		gTitle.Text="The Golden Coral is here" gst.Color=GOLD
		markerPart.Position=m.pos markerPart.Parent=cam marker.Enabled=true
		showGold(true) gpSc.Scale=1.2 TS:Create(gpSc,TweenInfo.new(0.5,Enum.EasingStyle.Back),{Scale=1}):Play()
		sfx("rbxasset://sounds/electronicpingshort.wav",0.7,0.5) task.delay(0.15,function() sfx("rbxasset://sounds/electronicpingshort.wav",0.6,0.75) end)
	elseif m.t=="claimed" then
		endGold(m.n==1 and "Into the Coral Arena you go!" or m.n.." divers go to the Coral Arena!",2.5)
	elseif m.t=="pulled" then
		flash.BackgroundTransparency=1 TS:Create(flash,TweenInfo.new(0.5),{BackgroundTransparency=0}):Play()
		sfx("rbxasset://sounds/electronicpingshort.wav",0.6,0.35)
		task.delay(3.5,clearFlash) -- in case no battle starts
	elseif m.t=="solo" then
		local me=m.userId==player.UserId
		endGold(me and ("It's yours! +"..K.fmt(m.pearls).." pearls, +"..m.xp.." XP") or (m.name.." claimed it alone"),3.5)
		if me then sfx("rbxasset://sounds/electronicpingshort.wav",0.7,1) end
	elseif m.t=="fade" then
		endGold("Nobody reached it. It sank back down.",2.5)
	elseif m.t=="arena" then
		ar.active=true ar.mode=m.mode or "last" ar.solo=m.solo ar.startAt=m.startAt ar.endsAt=m.endsAt ar.alive=m.alive ar.hCd=m.hCd or 2.5 ar.pCd=m.pCd or 1.5 ar.localReady=0 ar.pickReadyAt=0 ar.me=0 ar.best=0 ar.downTo=0
		local begin=ar.startAt
		top.Size=ar.mode=="teams" and UDim2.fromOffset(460,122) or UDim2.fromOffset(ar.mode=="last" and 360 or 420,84) hpRow.Visible=ar.mode=="teams"
		if ar.mode=="teams" then paintHP(ar.solo and {b=1} or {a=1,b=1}) coralSigns(true) end
		top.Visible=true bar.Visible=ar.mode~="rush" lastAmmo=nil refreshAmmo() faceArena()
		player:SetAttribute("ArenaGame",ar.mode)
		task.delay(1,clearFlash) -- the islands need a moment to draw after the jump
		task.spawn(function()
			task.wait(0.6)
			for i=3,1,-1 do
				local w=(ar.startAt-i)-now() if w>0 then task.wait(w) end
				if not ar.active or ar.startAt~=begin then return end
				doShout(tostring(i),T.Cream,84,0.7) sfx("rbxasset://sounds/clickfast.wav",0.7,0.7)
			end
			local w=ar.startAt-now() if w>0 then task.wait(w) end
			if not ar.active or ar.startAt~=begin then return end
			doShout(ar.mode=="rush" and "Grab them!" or ar.mode=="teams" and "Smash it!" or ar.solo and ar.mode=="kos" and "Go!" or "Fight!",T.Coral,92,1) sfx("rbxasset://sounds/electronicpingshort.wav",0.8,0.6)
			equipSlot(1)
		end)
	elseif m.t=="feed" then
		ar.alive=m.alive or ar.alive
		local v="<font color='#FF8A80'>"..(m.victim or "?").."</font>"
		local k=m.killer and ("<font color='#FFE08A'>"..m.killer.."</font>") or nil
		if m.weapon=="harpoon" then addFeed(k.." harpooned "..v)
		elseif m.weapon=="pick" then addFeed(k.." smashed "..v.." <font color='#7FE3F0'>(+1 harpoon)</font>")
		elseif m.weapon=="left" then addFeed(v.." left the arena")
		else addFeed(k and (k.." knocked "..v.." into the abyss") or (v.." fell into the abyss")) end
		if m.id==player.UserId and ar.mode=="last" then doShout("Knocked out",RED,64,2) stopArena() task.spawn(goHome,Players.RespawnTime-0.6) end
	elseif m.t=="tally" then
		ar.best=0 for id,n in m.n do if id==tostring(player.UserId) then ar.me=n end ar.best=math.max(ar.best,n) end
		if m.hp and ar.mode=="teams" then paintHP(m.hp) end
	elseif m.t=="down" then -- out for a moment, then back in at another spot
		local begin=ar.startAt ar.downTo=now()+m.back
		K.D.tw(dark,0.1,{BackgroundTransparency=0.1}) task.delay(0.5,function() if ar.downTo>now()+0.5 then K.D.tw(dark,0.5,{BackgroundTransparency=0.5}) end end)
		doShout("Knocked out",RED,64,0.8)
		for i=math.floor(m.back)-1,1,-1 do task.delay(m.back-i,function() if ar.active and ar.startAt==begin then doShout("Back in "..i,T.Cream,52,0.6) end end) end
		task.delay(m.back,function() if now()<ar.downTo-0.1 then return end K.D.tw(dark,0.25,{BackgroundTransparency=1}) if ar.active and ar.startAt==begin and not equipped() then equipSlot(1) end end)
		task.delay(0.3,faceArena)
	elseif m.t=="over" then
		stopArena() doShout(m.lost and "Coral smashed!" or "Time's up!",GOLD,72,0.7) sfx("rbxasset://sounds/electronicpingshort.wav",0.7,0.5)
 ar.downTo=0 K.D.tw(dark,0.2,{BackgroundTransparency=1})
	elseif m.t=="home" then
		goHome(0)
	elseif m.t=="hit" then
		showHit(m.kill) sfx(HIT_SFX,m.kill and 0.9 or 0.6,m.kill and 0.7 or 1.1)
		if m.kill then doShout("KO!",RED,72,0.7) end
	elseif m.t=="hurt" then
		edgeSt.Color=RED edgeSt.Transparency=0.1 TS:Create(edgeSt,TweenInfo.new(0.6),{Transparency=1}):Play()
		sfx(HIT_SFX,0.7,0.8)
	elseif m.t=="bonus" then
		doShout("+1 harpoon",T.Aqua,56,1.1) sfx("rbxasset://sounds/electronicpingshort.wav",0.6,1.3)
	elseif m.t=="result" then
		local wasIn=ar.active stopArena()
		if not m.winner and not resCoral then resCoral=K.coral(resHead,"reef_legendary",{Size=UDim2.fromScale(1,1),ZIndex=47},0.86) end
		if resCoral then resCoral.Visible=m.winner==nil end
		if m.winner then
			resTitle.Text="Coral Arena winner"
			resName.Text=m.winner
			resSub.Text=(m.winnerId==player.UserId) and ("+"..K.fmt(m.pearls).." pearls, +"..m.xp.." XP and "..m.kills..(m.kills==1 and " KO" or " KOs")) or m.you and "You get +"..K.fmt(m.you).." pearls" or (m.kills..(m.kills==1 and " KO" or " KOs")..", won "..K.fmt(m.pearls).." pearls")
			resHead.Image=""
			task.spawn(function() local ok,img=pcall(function() return Players:GetUserThumbnailAsync(m.winnerId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end) if ok then resHead.Image=img end end)
		else
			resTitle.Text="Coral Arena" resName.Text="It's a draw" resSub.Text="The last divers fell together."..(m.you and " You get +"..K.fmt(m.you).." pearls" or "") resHead.Image=""
		end
		local waits=math.clamp(shoutEnds-os.clock(),0,1.5) if waits>0 then task.wait(waits) if shoutEnds>os.clock() then shoutId+=1 shout.TextTransparency=1 shout.UIStroke.Transparency=1 end end -- "Knocked out" first, then the result: they share the middle of the screen
		res.Visible=true resSc.Scale=0.6 TS:Create(resSc,TweenInfo.new(0.45,Enum.EasingStyle.Back),{Scale=1}):Play()
		if m.winnerId==player.UserId then sfx("rbxasset://sounds/electronicpingshort.wav",0.8,0.8) task.delay(0.18,function() sfx("rbxasset://sounds/electronicpingshort.wav",0.8,1.2) end) end
		task.delay((wasIn and 4.5 or 3.8)-waits,function() res.Visible=false end)
	end
end)

------------------------------------------------------------------ harpoon + impact FX
local function spearModel()
	local m=Instance.new("Model")
	local shaft=Instance.new("Part") shaft.Name="Shaft" shaft.Shape=Enum.PartType.Cylinder shaft.Size=Vector3.new(3.6,0.14,0.14) shaft.Color=Color3.fromRGB(200,206,214) shaft.Material=Enum.Material.Metal
	local tip=Instance.new("Part") tip.Name="Tip" tip.Size=Vector3.new(0.3,0.3,0.6) tip.Color=T.Coral tip.Material=Enum.Material.Neon
	for _,p in ipairs({shaft,tip}) do p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Parent=m end
	local a0=Instance.new("Attachment",shaft) a0.Position=Vector3.new(0,0.08,0) local a1=Instance.new("Attachment",shaft) a1.Position=Vector3.new(0,-0.08,0)
	local tr=Instance.new("Trail") tr.Attachment0=a0 tr.Attachment1=a1 tr.Lifetime=0.18 tr.Color=ColorSequence.new(Color3.fromRGB(210,240,255)) tr.Transparency=NumberSequence.new(0.3,1) tr.LightEmission=0.6 tr.Parent=shaft
	return m,shaft,tip
end
local function place(shaft,tip,pos,dir)
	local cf=CFrame.lookAt(pos,pos+dir)
	shaft.CFrame=cf*CFrame.new(0,0,1.8)*CFrame.Angles(0,math.rad(90),0)
	tip.CFrame=cf*CFrame.new(0,0,-0.2)*CFrame.Angles(0,0,math.rad(45))
end
FX.OnClientEvent:Connect(function(m)
	if type(m)~="table" then return end
	if m.t=="harpoon" and typeof(m.from)=="Vector3" and typeof(m.to)=="Vector3" then
		local model,shaft,tip=spearModel() model.Parent=cam
		local dir=(m.to-m.from) if dir.Magnitude<0.1 then dir=Vector3.new(0,0,-1) end dir=dir.Unit
		place(shaft,tip,m.from,dir)
		-- rope back to the shooter's gun
		local beam
		local sc=m.shooter and m.shooter.Character local gun=sc and sc:FindFirstChild("HarpoonGun")
		local ma=gun and gun:FindFirstChild("Handle") and gun.Handle:FindFirstChild("MuzzleAtt")
		if ma then
			local tail=Instance.new("Attachment",shaft) tail.Position=Vector3.new(-1.8,0,0)
			beam=Instance.new("Beam") beam.Attachment0=ma beam.Attachment1=tail beam.Width0=0.08 beam.Width1=0.08 beam.Color=ColorSequence.new(Color3.fromRGB(232,214,170)) beam.FaceCamera=true beam.CurveSize0=0 beam.Segments=6 beam.Parent=shaft
		end
		local t0=os.clock() local travel=math.max(m.travel or 0.1,0.03)
		local conn conn=RunService.RenderStepped:Connect(function()
			local a=math.clamp((os.clock()-t0)/travel,0,1)
			place(shaft,tip,m.from:Lerp(m.to,a),dir)
			if a>=1 then
				conn:Disconnect()
				if beam then task.delay(0.15,function() if beam then beam:Destroy() end end) end
				if m.stick then
					sfx(HIT_SFX,0.5,1.4,shaft)
					task.delay(2.5,function() for _,p in ipairs({shaft,tip}) do TS:Create(p,TweenInfo.new(0.6),{Transparency=1}):Play() end Debris:AddItem(model,0.7) end)
				else model:Destroy() end
			end
		end)
		Debris:AddItem(model,8)
	elseif m.t=="impact" and typeof(m.pos)=="Vector3" then
		local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=Vector3.one p.Position=m.pos p.Parent=cam
		local pe=Instance.new("ParticleEmitter") pe.Texture="rbxassetid://109857987178165" pe.Rate=0 pe.Speed=NumberRange.new(8,16) pe.SpreadAngle=Vector2.new(180,180) pe.Lifetime=NumberRange.new(0.3,0.6)
		pe.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.6),NumberSequenceKeypoint.new(1,0)}) pe.Color=ColorSequence.new(m.weapon=="pick" and T.Aqua or T.Coral) pe.LightEmission=0.8 pe.Parent=p
		pe:Emit(18) Debris:AddItem(p,1)
	end
end)
