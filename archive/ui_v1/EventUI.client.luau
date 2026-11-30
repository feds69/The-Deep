-- @studio: Disabled (Enabled=false in Studio)
-- EventUI: Golden Coral countdown, Coral Arena HUD, arena combat input and harpoon FX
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
local GOLD=Color3.fromRGB(255,206,92)
local RED=Color3.fromRGB(255,96,96)
local HIT_SFX="rbxassetid://9118612665"
local function now() return workspace:GetServerTimeNow() end

local gui=Instance.new("ScreenGui") gui.Name="EventUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=5 gui.Parent=player:WaitForChild("PlayerGui")
-- same scaling rule as the HUD so phones and big monitors match
local root=Instance.new("Frame",gui) root.BackgroundTransparency=1 root.Size=UDim2.fromScale(1,1) root.ZIndex=2
local rootScale=Instance.new("UIScale",root)
local function rescale() local v=cam.ViewportSize rootScale.Scale=math.clamp(math.min(v.X/1280,v.Y/720),0.62,1.15) end
rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
-- stay hidden while the intro cinematic plays
task.spawn(function() gui.Enabled=false player.PlayerGui:WaitForChild("IntroGui",4) while player.PlayerGui:FindFirstChild("IntroGui") do task.wait(0.25) end gui.Enabled=true end)

local function sfx(id,vol,pitch,parent)
	local s=Instance.new("Sound") s.SoundId=id s.Volume=vol or 0.5 s.PlaybackSpeed=pitch or 1 s.Parent=parent or gui s:Play() Debris:AddItem(s,4) return s
end
local function label(parent,text,size,col,props)
	local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.FontFace=T.Font l.Text=text l.TextSize=size l.TextColor3=col or T.Cream l.Parent=parent
	local st=Instance.new("UIStroke",l) st.Thickness=math.max(2,math.floor(size/9)) st.Color=T.Ink
	if props then for k,v in pairs(props) do l[k]=v end end
	return l
end
local function panel(parent,size,pos,anchor,accent)
	local p=Instance.new("Frame") p.Size=size p.Position=pos p.AnchorPoint=anchor or Vector2.new(0.5,0) p.BackgroundColor3=Color3.new(1,1,1) p.BorderSizePixel=0 p.Parent=parent
	T.corner(p,14) T.gradient(p,Color3.fromRGB(30,64,120),Color3.fromRGB(12,30,64))
	local st=Instance.new("UIStroke",p) st.Thickness=3 st.Color=accent or T.Brass st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	return p,st
end
local function fmt(s) s=math.max(0,math.ceil(s)) return string.format("%d:%02d",s//60,s%60) end

-- screen edge glow (used for 'inside the ring' and for taking damage)
local edge=Instance.new("Frame",gui) edge.Size=UDim2.fromScale(1,1) edge.BackgroundTransparency=1 edge.ZIndex=1
local edgeSt=Instance.new("UIStroke",edge) edgeSt.Thickness=26 edgeSt.Color=GOLD edgeSt.Transparency=1
local edgeGrad=Instance.new("UIGradient",edgeSt) edgeGrad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(0.5,0.6),NumberSequenceKeypoint.new(1,0.2)})
local flash=Instance.new("Frame",gui) flash.Size=UDim2.fromScale(1,1) flash.BackgroundColor3=Color3.fromRGB(255,236,180) flash.BackgroundTransparency=1 flash.BorderSizePixel=0 flash.ZIndex=60

-- center shout (FIGHT!, bonuses, eliminated)
local shout=label(root,"",64,T.Cream,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.36),Size=UDim2.fromOffset(700,80),ZIndex=50,TextTransparency=1})
local shoutSc=Instance.new("UIScale",shout)
local shoutId=0
local function doShout(text,col,size,hold)
	shoutId+=1 local id=shoutId
	shout.Text=text shout.TextColor3=col or T.Cream shout.TextSize=size or 64
	shout.TextTransparency=0 shout.UIStroke.Transparency=0 shoutSc.Scale=1.5
	TS:Create(shoutSc,TweenInfo.new(0.25,Enum.EasingStyle.Back),{Scale=1}):Play()
	task.delay(hold or 0.9,function() if id==shoutId then TS:Create(shout,TweenInfo.new(0.35),{TextTransparency=1}):Play() TS:Create(shout.UIStroke,TweenInfo.new(0.35),{Transparency=1}):Play() end end)
end

------------------------------------------------------------------ GOLDEN CORAL COUNTDOWN
local gold={active=false}
local gp,gst=panel(root,UDim2.fromOffset(380,118),UDim2.new(0.5,0,0,-140),Vector2.new(0.5,0),GOLD) gp.ZIndex=20
local gpSc=Instance.new("UIScale",gp)
local gTitle=label(gp,"GOLDEN CORAL",22,GOLD,{Size=UDim2.new(1,0,0,26),Position=UDim2.fromOffset(0,8),ZIndex=21})
local gNum=label(gp,"15",46,T.Cream,{Size=UDim2.new(1,0,0,50),Position=UDim2.fromOffset(0,32),ZIndex=21})
local gNumSc=Instance.new("UIScale",gNum)
local gBarBg=Instance.new("Frame",gp) gBarBg.BackgroundColor3=T.Ink gBarBg.BorderSizePixel=0 gBarBg.Position=UDim2.new(0,18,0,84) gBarBg.Size=UDim2.new(1,-36,0,6) gBarBg.ZIndex=21 T.corner(gBarBg,3)
local gBar=Instance.new("Frame",gBarBg) gBar.BackgroundColor3=GOLD gBar.BorderSizePixel=0 gBar.Size=UDim2.fromScale(1,1) gBar.ZIndex=22 T.corner(gBar,3)
local gSub=label(gp,"",15,T.Muted,{Size=UDim2.new(1,-20,0,20),Position=UDim2.new(0,10,1,-26),ZIndex=21})
local function showGold(on)
	TS:Create(gp,TweenInfo.new(on and 0.45 or 0.35,on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,on and Enum.EasingDirection.Out or Enum.EasingDirection.In),{Position=UDim2.new(0.5,0,0,on and 64 or -140)}):Play()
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
		mDist.Text=inside and "IN RANGE" or (d.."m")
		mDist.TextColor3=inside and Color3.fromRGB(140,255,170) or T.Cream
		gSub.Text=inside and "YOU'RE IN! Stay inside the ring..." or ("Swim into the ring  ·  "..d.."m away  ·  "..gold.depth.."m deep")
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
local ar={active=false,startAt=0,endsAt=0,hCd=2.5,pCd=1.5,maxShots=5,localReady=0,pickReadyAt=0,alive=0}
local top,topSt=panel(root,UDim2.fromOffset(300,66),UDim2.new(0.5,0,0,14),Vector2.new(0.5,0),T.Coral) top.Visible=false top.ZIndex=20
label(top,"CORAL ARENA",16,T.Coral,{Size=UDim2.new(1,0,0,20),Position=UDim2.fromOffset(0,6),ZIndex=21})
local topLine=label(top,"",24,T.Cream,{Size=UDim2.new(1,0,0,30),Position=UDim2.fromOffset(0,28),ZIndex=21})

local bar=Instance.new("Frame",root) bar.BackgroundTransparency=1 bar.AnchorPoint=Vector2.new(0.5,1) bar.Position=UDim2.new(0.5,0,1,-22) bar.Size=UDim2.fromOffset(220,130) bar.Visible=false
local slots={}
local function makeSlot(i,x,name)
	local b=Instance.new("TextButton",bar) b.Text="" b.AutoButtonColor=false b.BackgroundTransparency=1 b.AnchorPoint=Vector2.new(0.5,1) b.Position=UDim2.new(0.5,x,1,-24) b.Size=UDim2.fromOffset(84,84)
	local sc=Instance.new("UIScale",b)
	local port=T.porthole(b,i==1 and T.Coral or T.Aqua,84)
	local key=label(b,tostring(i),16,T.Cream,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(26,26),BackgroundTransparency=0,BackgroundColor3=Color3.fromRGB(12,30,64),ZIndex=12})
	T.corner(key,13) local ks=Instance.new("UIStroke",key) ks.Color=T.Brass ks.Thickness=2 ks.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	local nm=label(b,name,15,T.Cream,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-4),Size=UDim2.fromOffset(150,18),ZIndex=12,TextTransparency=1})
	local cool=Instance.new("Frame",b) cool.AnchorPoint=Vector2.new(0.5,0.5) cool.Position=UDim2.fromScale(0.5,0.5) cool.Size=UDim2.fromOffset(68,68) cool.BackgroundColor3=Color3.fromRGB(6,16,34) cool.BackgroundTransparency=0.35 cool.BorderSizePixel=0 cool.ZIndex=10 cool.Visible=false T.corner(cool,34)
	local coolT=label(cool,"",22,T.Cream,{Size=UDim2.fromScale(1,1),ZIndex=11})
	slots[i]={btn=b,sc=sc,port=port,nm=nm,cool=cool,coolT=coolT}
	return slots[i]
end
local s1=makeSlot(1,-50,"HARPOON GUN")
local s2=makeSlot(2,50,"PICKAXE")
-- harpoon gun icon (rendered from the Blender model, same style as the other item icons)
do local ic=T.icon(s1.port,"harpoon",62) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.5) for _,d in ipairs(ic:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=7 end end ic.ZIndex=7 end
local pickIcon
local function setPickIcon()
	if pickIcon then pickIcon:Destroy() end
	local id=player:GetAttribute("Pick") or "coral"
	local kind=T.Images["pick_"..id] and ("pick_"..id) or "pick"
	pickIcon=T.icon(s2.port,kind,58) pickIcon.AnchorPoint=Vector2.new(0.5,0.5) pickIcon.Position=UDim2.fromScale(0.5,0.5)
	for _,d in ipairs(pickIcon:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex=7 end end pickIcon.ZIndex=7
end
setPickIcon() player:GetAttributeChangedSignal("Pick"):Connect(setPickIcon)
-- ammo pips under the harpoon slot
local pipRow=Instance.new("Frame",bar) pipRow.BackgroundTransparency=1 pipRow.AnchorPoint=Vector2.new(0.5,1) pipRow.Position=UDim2.new(0.5,-50,1,-2) pipRow.Size=UDim2.fromOffset(100,16)
local pl=Instance.new("UIListLayout",pipRow) pl.FillDirection=Enum.FillDirection.Horizontal pl.HorizontalAlignment=Enum.HorizontalAlignment.Center pl.Padding=UDim.new(0,4)
local pips={}
for i=1,5 do local p=Instance.new("Frame",pipRow) p.Size=UDim2.fromOffset(14,14) p.BorderSizePixel=0 p.BackgroundColor3=T.Coral T.corner(p,7) local st=Instance.new("UIStroke",p) st.Color=T.Ink st.Thickness=2 pips[i]=p end
local hint=label(bar,"",14,T.Muted,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,-6),Size=UDim2.fromOffset(320,18)})
local lastAmmo=nil
local function refreshAmmo()
	local n=player:GetAttribute("Harpoons") or 0
	for i,p in ipairs(pips) do
		p.BackgroundColor3=i<=n and T.Coral or Color3.fromRGB(26,44,74)
		p.UIStroke.Color=i<=n and T.Ink or Color3.fromRGB(70,92,128)
	end
	if lastAmmo and n>lastAmmo then for i=lastAmmo+1,n do local p=pips[i] if p then p.Size=UDim2.fromOffset(22,22) TS:Create(p,TweenInfo.new(0.35,Enum.EasingStyle.Back),{Size=UDim2.fromOffset(14,14)}):Play() end end end
	lastAmmo=n
end
player:GetAttributeChangedSignal("Harpoons"):Connect(refreshAmmo)

-- kill feed
local feed=Instance.new("Frame",root) feed.BackgroundTransparency=1 feed.AnchorPoint=Vector2.new(1,0) feed.Position=UDim2.new(1,-16,0,150) feed.Size=UDim2.fromOffset(330,200)
local fl=Instance.new("UIListLayout",feed) fl.Padding=UDim.new(0,6) fl.HorizontalAlignment=Enum.HorizontalAlignment.Right fl.SortOrder=Enum.SortOrder.LayoutOrder
local feedN=0
local function addFeed(rich)
	feedN+=1
	local f,st=panel(feed,UDim2.fromOffset(330,32),UDim2.new(),Vector2.zero,T.Brass) f.LayoutOrder=feedN st.Thickness=2
	local l=label(f,rich,15,T.Cream,{Size=UDim2.new(1,-16,1,0),Position=UDim2.fromOffset(8,0),RichText=true,TextXAlignment=Enum.TextXAlignment.Right})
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
local res,resSt=panel(root,UDim2.fromOffset(420,150),UDim2.fromScale(0.5,0.3),Vector2.new(0.5,0.5),GOLD) res.Visible=false res.ZIndex=45
local resSc=Instance.new("UIScale",res)
local resHead=Instance.new("ImageLabel",res) resHead.BackgroundColor3=Color3.fromRGB(12,30,64) resHead.Size=UDim2.fromOffset(96,96) resHead.Position=UDim2.fromOffset(22,27) resHead.ZIndex=46 T.corner(resHead,48) local rhs=Instance.new("UIStroke",resHead) rhs.Color=GOLD rhs.Thickness=3
local resTitle=label(res,"WINNER",18,GOLD,{Size=UDim2.new(1,-140,0,22),Position=UDim2.fromOffset(130,24),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=46})
local resName=label(res,"",32,T.Cream,{Size=UDim2.new(1,-140,0,40),Position=UDim2.fromOffset(130,46),TextXAlignment=Enum.TextXAlignment.Left,TextScaled=true,ZIndex=46})
local resSub=label(res,"",16,T.Muted,{Size=UDim2.new(1,-140,0,40),Position=UDim2.fromOffset(130,90),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=46})

------------------------------------------------------------------ arena state
local function equipped() local c=player.Character return c and c:FindFirstChildOfClass("Tool") end
local function findTool(isGun)
	local c=player.Character local bp=player:FindFirstChildOfClass("Backpack")
	for _,cont in ipairs({c,bp}) do if cont then for _,t in ipairs(cont:GetChildren()) do if t:IsA("Tool") and ((t.Name=="HarpoonGun")==isGun) then return t end end end end
end
local function equipSlot(i)
	if not ar.active then return end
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
		if now()<ar.startAt then return end
		if tool.Name=="HarpoonGun" then
			local ammo=player:GetAttribute("Harpoons") or 0
			if ammo<=0 then sfx("rbxasset://sounds/clickfast.wav",0.6,0.5) hint.Text="OUT OF HARPOONS  ·  press 2 for your pickaxe" hint.TextColor3=RED return end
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
	ar.active=false top.Visible=false bar.Visible=false hint.Text=""
	mouse.Icon=""
	for _,s in ipairs(slots) do s.cool.Visible=false end
end

RunService.RenderStepped:Connect(function()
	if not ar.active then return end
	if not player:GetAttribute("InArena") and now()>ar.startAt+1 then stopArena() return end
	local t=now()
	if t<ar.startAt then topLine.Text="GET READY" else topLine.Text=fmt(ar.endsAt-t).."   ·   "..ar.alive..(ar.alive==1 and " DIVER LEFT" or " DIVERS LEFT") end
	local e=equipped()
	local gunEq=e and e.Name=="HarpoonGun" local pickEq=e and not gunEq
	for i,s in ipairs(slots) do local on=(i==1 and gunEq) or (i==2 and pickEq)
		s.sc.Scale=s.sc.Scale+((on and 1.1 or 1)-s.sc.Scale)*0.25
		s.nm.TextTransparency=on and 0 or 1 s.nm.UIStroke.Transparency=on and 0 or 1
	end
	local ammo=player:GetAttribute("Harpoons") or 0
	local hLeft=math.max(player:GetAttribute("HarpoonReadyAt") or 0,ar.localReady)-t
	s1.cool.Visible=hLeft>0 or ammo<=0
	s1.coolT.Text=ammo<=0 and "EMPTY" or string.format("%.1f",math.max(hLeft,0)) s1.coolT.TextSize=ammo<=0 and 15 or 22
	local pLeft=ar.pickReadyAt-t
	s2.cool.Visible=pLeft>0 s2.coolT.Text=string.format("%.1f",math.max(pLeft,0))
	if gunEq then mouse.Icon=(hLeft>0 or ammo<=0) and "rbxasset://textures/GunWaitCursor.png" or "rbxasset://textures/GunCursor.png" else mouse.Icon="" end
	if ammo>0 then hint.Text=gunEq and "Click to fire  ·  2 hits kill" or (pickEq and "Pickaxe kill = +1 harpoon" or "Press 1 for harpoon, 2 for pickaxe") hint.TextColor3=T.Muted end
end)

------------------------------------------------------------------ messages
GE.OnClientEvent:Connect(function(m)
	if type(m)~="table" then return end
	if m.t=="spawn" then
		gold={active=true,pos=m.pos,radius=m.radius,endsAt=m.endsAt,total=math.max(m.endsAt-now(),1),depth=m.depth or 0}
		gTitle.Text="GOLDEN CORAL HAS APPEARED" gst.Color=GOLD
		markerPart.Position=m.pos markerPart.Parent=cam marker.Enabled=true
		showGold(true) gpSc.Scale=1.2 TS:Create(gpSc,TweenInfo.new(0.5,Enum.EasingStyle.Back),{Scale=1}):Play()
		sfx("rbxasset://sounds/electronicpingshort.wav",0.7,0.5) task.delay(0.15,function() sfx("rbxasset://sounds/electronicpingshort.wav",0.6,0.75) end)
	elseif m.t=="claimed" then
		endGold(m.n.." divers pulled into the Coral Arena!",2.5)
	elseif m.t=="pulled" then
		flash.BackgroundTransparency=1 TS:Create(flash,TweenInfo.new(0.5),{BackgroundTransparency=0}):Play()
		sfx("rbxasset://sounds/electronicpingshort.wav",0.6,0.35)
		task.delay(1.1,function() TS:Create(flash,TweenInfo.new(0.8),{BackgroundTransparency=1}):Play() end)
	elseif m.t=="solo" then
		local me=m.userId==player.UserId
		endGold(me and ("It's yours! +"..m.pearls.." pearls, +"..m.xp.." XP") or (m.name.." claimed the Golden Coral alone"),3.5)
		if me then sfx("rbxasset://sounds/electronicpingshort.wav",0.7,1) end
	elseif m.t=="fade" then
		endGold("Nobody reached it. The Golden Coral sank away...",2.5)
	elseif m.t=="arena" then
		ar.active=true ar.startAt=m.startAt ar.endsAt=m.endsAt ar.alive=m.alive ar.hCd=m.hCd or 2.5 ar.pCd=m.pCd or 1.5 ar.localReady=0 ar.pickReadyAt=0
		top.Visible=true bar.Visible=true lastAmmo=nil refreshAmmo()
		task.spawn(function()
			task.wait(0.6)
			for i=3,1,-1 do
				local w=(ar.startAt-i)-now() if w>0 then task.wait(w) end
				if not ar.active then return end
				doShout(tostring(i),T.Cream,84,0.7) sfx("rbxasset://sounds/clickfast.wav",0.7,0.7)
			end
			local w=ar.startAt-now() if w>0 then task.wait(w) end
			if not ar.active then return end
			doShout("FIGHT!",T.Coral,92,1) sfx("rbxasset://sounds/electronicpingshort.wav",0.8,0.6)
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
		if m.victim==player.DisplayName then doShout("ELIMINATED",RED,64,2) stopArena() end
	elseif m.t=="hit" then
		showHit(m.kill) sfx(HIT_SFX,m.kill and 0.9 or 0.6,m.kill and 0.7 or 1.1)
		if m.kill then doShout("KO!",RED,72,0.7) end
	elseif m.t=="hurt" then
		edgeSt.Color=RED edgeSt.Transparency=0.1 TS:Create(edgeSt,TweenInfo.new(0.6),{Transparency=1}):Play()
		sfx(HIT_SFX,0.7,0.8)
	elseif m.t=="bonus" then
		doShout("+1 HARPOON",T.Aqua,56,1.1) sfx("rbxasset://sounds/electronicpingshort.wav",0.6,1.3)
	elseif m.t=="result" then
		local wasIn=ar.active stopArena()
		if m.winner then
			resTitle.Text=wasIn and "CORAL ARENA WINNER" or "CORAL ARENA"
			resName.Text=m.winner
			resSub.Text=(m.winnerId==player.UserId) and ("+"..m.pearls.." pearls  ·  +"..m.xp.." XP  ·  "..m.kills.." KOs") or (m.kills.." KOs  ·  won "..m.pearls.." pearls")
			resHead.Image=""
			task.spawn(function() local ok,img=pcall(function() return Players:GetUserThumbnailAsync(m.winnerId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end) if ok then resHead.Image=img end end)
		else
			resTitle.Text="CORAL ARENA" resName.Text="No winner" resSub.Text="Everyone sank. The arena keeps its gold." resHead.Image=""
		end
		res.Visible=true resSc.Scale=0.6 TS:Create(resSc,TweenInfo.new(0.45,Enum.EasingStyle.Back),{Scale=1}):Play()
		if m.winnerId==player.UserId then sfx("rbxasset://sounds/electronicpingshort.wav",0.8,0.8) task.delay(0.18,function() sfx("rbxasset://sounds/electronicpingshort.wav",0.8,1.2) end) end
		task.delay(wasIn and 4.5 or 3.5,function() res.Visible=false end)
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
