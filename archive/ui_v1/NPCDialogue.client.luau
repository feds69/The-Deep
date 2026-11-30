-- @studio: Disabled (Enabled=false in Studio)
-- NPC dialogue: Finn (Pearl Trader) and Leilani (Dive Shop)
local PPS=game:GetService("ProximityPromptService") local TweenService=game:GetService("TweenService") local RunService=game:GetService("RunService") local UIS=game:GetService("UserInputService")
local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme")) local C=require(RS:WaitForChild("CoralConfig"))
local player=game.Players.LocalPlayer

local Cat=require(RS:WaitForChild("CoralCatalog"))
-- plain coral only: Book corals are sold from the bag, one type at a time
local function plainSummary()
	local inv=player:FindFirstChild("Inventory") if not inv then return 0,0,0 end
	local n,val,special=0,0,0
	for _,v in ipairs(inv:GetChildren()) do local sp=Cat.ById[v.Name]
		if sp and not sp.book then n+=v.Value val+=v.Value*sp.value elseif sp then special+=v.Value end end
	return n,val,special
end
local NPCS={
	Finn={title="Finn",role="PEARL TRADER",accent=T.Teal,
		greet={"Finn. I buy coral, you get pearls."},
		options={
			{"Sell plain coral",function()
				local n,val,special=plainSummary()
				if n==0 then return {special>0 and "Only special coral in there. Sell those from your bag if you're sure." or "Bag's empty. Go mine some coral."} end
				local total=RS.Remotes.Sell:InvokeServer()
				if total and total>0 then return {n.." coral. "..total.." pearls. Pleasure!"} end
				return {"Come closer, I can't see your coral."}
			end},
			{"What's down there?",{"Glowing coral grows in the trench caves. The shark can't fit in them, so hide there."}},
			{"See you!",nil},
		}},
	Leilani={title="Leilani",role="DIVE SHOP",accent=T.Coral,
		greet={"Aloha! Picks and goggles, pearls only."},
		options={
			{"Browse gear",{"Take a look."},"Gear"},
			{"Any diving tips?",{"Surface before your air runs out. Deeper coral pays more."}},
			{"Mahalo, bye!",nil},
		}},
}

local gui=Instance.new("ScreenGui") gui.Name="Dialogue" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=20 gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame",gui) root.BackgroundTransparency=1 root.AnchorPoint=Vector2.new(0.5,1) root.Size=UDim2.fromOffset(760,214) root.Position=UDim2.new(0.5,0,1,280)
local holder,card=T.card(root,UDim2.new(1,0,1,-26),UDim2.fromOffset(0,26),nil,T.Navy,24)
-- live 3D portrait
local ph,pc=T.card(root,UDim2.fromOffset(150,150),UDim2.fromOffset(-30,-10),nil,T.Blue,75)
local vp=Instance.new("ViewportFrame",pc) vp.BackgroundTransparency=1 vp.Size=UDim2.new(1,-10,1,-10) vp.Position=UDim2.fromOffset(5,5) vp.Ambient=Color3.fromRGB(200,210,230) vp.LightColor=Color3.fromRGB(255,244,230) vp.LightDirection=Vector3.new(-0.4,-0.6,-1) T.corner(vp,70)
local vpCam=Instance.new("Camera",vp) vp.CurrentCamera=vpCam
local tagH,tag=T.card(root,UDim2.fromOffset(200,48),UDim2.fromOffset(132,0),nil,T.Coral,14)
local nameL=T.title(tag,"",26) nameL.Size=UDim2.fromScale(1,1)
local roleL=T.text(root,"",14,T.Muted,T.Body) roleL.Position=UDim2.fromOffset(344,30) roleL.Size=UDim2.fromOffset(240,20) roleL.TextXAlignment=Enum.TextXAlignment.Left
local body=T.text(card,"",21,Color3.new(1,1,1),T.Body) body.Position=UDim2.fromOffset(136,34) body.Size=UDim2.new(1,-164,0,80) body.TextWrapped=true body.TextXAlignment=Enum.TextXAlignment.Left body.TextYAlignment=Enum.TextYAlignment.Top
local hint=T.text(card,"click to continue",13,T.Muted,T.Body) hint.AnchorPoint=Vector2.new(1,1) hint.Position=UDim2.new(1,-22,1,-14) hint.Size=UDim2.fromOffset(200,18) hint.TextXAlignment=Enum.TextXAlignment.Right
local opts=Instance.new("Frame",card) opts.BackgroundTransparency=1 opts.Position=UDim2.new(0,136,1,-66) opts.Size=UDim2.new(1,-160,0,50)
local ol=Instance.new("UIListLayout",opts) ol.FillDirection=Enum.FillDirection.Horizontal ol.Padding=UDim.new(0,12)
local clicker=Instance.new("TextButton",card) clicker.BackgroundTransparency=1 clicker.Size=UDim2.fromScale(1,1) clicker.Text="" clicker.ZIndex=0
local blip=Instance.new("Sound",gui) blip.SoundId="rbxasset://sounds/electronicpingshort.wav" blip.Volume=0.08
local function setPortrait(id)
	vp:ClearAllChildren() vpCam=Instance.new("Camera",vp) vp.CurrentCamera=vpCam
	local rig=workspace.Island.NPCs:FindFirstChild(id) if not rig then return end
	local wm=Instance.new("WorldModel",vp)
	local clone=rig:Clone() for _,x in ipairs(clone:GetDescendants()) do if x:IsA("BaseScript") or x:IsA("ProximityPrompt") or x:IsA("BillboardGui") then x:Destroy() end end
	clone.Parent=wm
	local head=clone:FindFirstChild("Head")
	if head then vpCam.FieldOfView=30 vpCam.CFrame=CFrame.lookAt((head.CFrame*CFrame.new(0.4,0.05,-5.2)).Position,head.Position-Vector3.new(0,0.35,0)) end
end
local open=false local token=0 local talkingTo=nil
local function typeText(text)
	token+=1 local my=token
	body.Text=text body.MaxVisibleGraphemes=0
	for i=1,#text,2 do if token~=my then return end body.MaxVisibleGraphemes=i if i%4==1 then blip.PlaybackSpeed=1.5+math.random()*0.3 blip:Play() end task.wait(0.016) end
	body.MaxVisibleGraphemes=-1
end
local function waitClick()
	local ev=Instance.new("BindableEvent")
	local c=clicker.MouseButton1Click:Connect(function() ev:Fire() end)
	local c2=UIS.InputBegan:Connect(function(i,gp) if i.KeyCode==Enum.KeyCode.E or i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.ButtonA then ev:Fire() end end)
	ev.Event:Wait() c:Disconnect() c2:Disconnect() ev:Destroy()
end
local function say(lines) for _,l in ipairs(lines) do hint.Visible=false typeText(l) hint.Visible=true waitClick() end end
local function showOptions(def)
	for _,c in ipairs(opts:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	hint.Visible=false
	local chosen=Instance.new("BindableEvent") local pick
	for i,o in ipairs(def.options) do
		local last=(i==#def.options)
		local h,b=T.button(opts,o[1],UDim2.fromOffset(176,44),UDim2.new(),last and Color3.fromRGB(40,80,140) or def.accent)
		h.LayoutOrder=i
		
		b.MouseButton1Click:Connect(function() pick=o chosen:Fire() end)
	end
	chosen.Event:Wait() chosen:Destroy()
	for _,c in ipairs(opts:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
	return pick
end
local function close()
	open=false talkingTo=nil
	local t=TweenService:Create(root,TweenInfo.new(0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.In),{Position=UDim2.new(0.5,40,1,280)}) t:Play()
end
local waveAnim=Instance.new("Animation") waveAnim.AnimationId="rbxassetid://507770239"
local function talk(id)
	local def=NPCS[id] if not def or open then return end
	open=true talkingTo=id
	nameL.Text=def.title roleL.Text=def.role setPortrait(id)
	TweenService:Create(root,TweenInfo.new(0.4,Enum.EasingStyle.Back),{Position=UDim2.new(0.5,40,1,-24)}):Play()
	local rig=workspace.Island.NPCs:FindFirstChild(id)
	local an=rig and rig:FindFirstChildOfClass("Humanoid") and rig.Humanoid:FindFirstChildOfClass("Animator")
	if an then pcall(function() an:LoadAnimation(waveAnim):Play() end) end
	say(def.greet)
	while open do
		typeText("Need anything?")
		local o=showOptions(def)
		if not o[2] then break end
		local lines=o[2] if type(lines)=="function" then lines=lines() end
		say(lines)
		if o[3] then close() task.wait(0.15) local ev=RS:FindFirstChild("OpenWindow") if ev then ev:Fire(o[3]) end return end
	end
	close()
end
PPS.PromptTriggered:Connect(function(prompt) local id=prompt:GetAttribute("NPC") if id then task.spawn(talk,id) end end)

-- NPCs turn to face you (client-side, smooth)
local F=workspace:WaitForChild("Island"):WaitForChild("NPCs")
local actors={}
for _,n in ipairs({"Finn","Leilani"}) do local m=F:WaitForChild(n) local hrp=m:WaitForChild("HumanoidRootPart") table.insert(actors,{hrp=hrp,base=hrp.CFrame,yaw=0}) end
RunService.Heartbeat:Connect(function(dt)
	local char=player.Character local me=char and char:FindFirstChild("HumanoidRootPart")
	for _,a in ipairs(actors) do
		local target=0
		if me and (me.Position-a.base.Position).Magnitude<24 then
			local rel=a.base:PointToObjectSpace(me.Position)
			target=math.clamp(math.atan2(-rel.X,-rel.Z),-1.1,1.1)
		end
		a.yaw+=(target-a.yaw)*math.min(1,dt*4)
		a.hrp.CFrame=a.base*CFrame.Angles(0,a.yaw,0)
	end
end)
