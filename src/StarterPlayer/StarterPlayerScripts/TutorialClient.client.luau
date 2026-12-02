-- TutorialClient: shows the tutorial as a small parchment note (matches the pirate Coral Book) plus a world marker on the target.
-- The server (ServerScriptService.Tutorial) decides the step via the player attribute "TutorialStep".
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local RS=game.ReplicatedStorage
local A=require(RS:WaitForChild("UIAssets"))
local TR=RS:WaitForChild("Remotes"):WaitForChild("Tutorial")
local player=Players.LocalPlayer
local cam=workspace.CurrentCamera

local C3=Color3.fromRGB
local INK,FADED,WAX,CREAM=C3(52,32,16),C3(110,84,56),C3(150,32,34),C3(250,236,206)
local F_TITLE=Font.new("rbxasset://fonts/families/Fondamento.json")
local F_BODY=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Regular)
local F_BOLD=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)

local STEPS={
	welcome={who="Leilani",text="Welcome to The Deep, diver! Take my old Coral Pick and this mesh pouch. They're yours now. The reef is right under the pier.",button="Next"},
	dive={who="First dive",text="Walk to the end of the pier and dive in. Keep an eye on your air gauge and come up before it runs out."},
	mine={who="Your first coral",text="A Reef Coral is glowing near the pier. Swim up to it and click it with your pick until it breaks."},
	book={who="A Book coral!",text="Press B to open your bag, then press ADD TO BOOK. Every coral you add fills a page of your Coral Book."},
	sell={who="Pearls",text="Plain coral sells for pearls. Mine a few, swim back up and sell them to Finn on the island."},
	goal={who="Leilani",text="Nice haul! Save 180 pearls for the Shell Pick at my stall. It cracks the Twilight Walls. Fill your Coral Book to chart the First Reef.",button="Let's go"},
}
local ORDER={"welcome","dive","mine","book","sell","goal"}

local function tw(o,t,p,s) local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),p) x:Play() return x end
local function new(class,parent,props) local o=Instance.new(class) for k,v in pairs(props or {}) do o[k]=v end o.Parent=parent return o end

local gui=new("ScreenGui",player:WaitForChild("PlayerGui"),{Name="Tutorial",ResetOnSpawn=false,DisplayOrder=1,IgnoreGuiInset=true,Enabled=false})
local note=new("ImageLabel",gui,{BackgroundTransparency=1,Image=A.BookPaper,ImageRectOffset=A.PaperRect.page[1],ImageRectSize=A.PaperRect.page[2],
	AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-20,1,-140),Size=UDim2.fromOffset(470,150)})
local sc=new("UIScale",note)
local function rescale() local v=cam.ViewportSize sc.Scale=math.clamp(math.min(v.X/1280,v.Y/720)*0.68,0.5,0.75) end
rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
local stepL=new("TextLabel",note,{BackgroundTransparency=1,Position=UDim2.fromOffset(28,14),Size=UDim2.fromOffset(200,16),FontFace=F_BOLD,TextSize=11,TextColor3=FADED,TextXAlignment=Enum.TextXAlignment.Left,Text=""})
local whoL=new("TextLabel",note,{BackgroundTransparency=1,Position=UDim2.fromOffset(28,26),Size=UDim2.fromOffset(300,28),FontFace=F_TITLE,TextSize=24,TextColor3=INK,TextXAlignment=Enum.TextXAlignment.Left,Text=""})
local textL=new("TextLabel",note,{BackgroundTransparency=1,Position=UDim2.fromOffset(28,56),Size=UDim2.new(1,-56,0,60),FontFace=F_BODY,TextSize=14,TextColor3=INK,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Text=""})
local nextB=new("TextButton",note,{AutoButtonColor=false,AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-26,1,-14),Size=UDim2.fromOffset(96,28),BackgroundColor3=WAX,Text="Next",FontFace=F_BOLD,TextSize=14,TextColor3=CREAM,BorderSizePixel=0})
new("UICorner",nextB,{CornerRadius=UDim.new(1,0)})
local skipB=new("TextButton",note,{AutoButtonColor=false,AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,28,1,-16),Size=UDim2.fromOffset(110,22),BackgroundTransparency=1,Text="Skip tutorial",FontFace=F_BODY,TextSize=12,TextColor3=FADED})
nextB.MouseButton1Click:Connect(function() TR:InvokeServer("next") end)
skipB.MouseButton1Click:Connect(function() TR:InvokeServer("skip") end)

-- world marker: a glowing ring + label that floats over the target
local marker=new("BillboardGui",player.PlayerGui,{Name="TutorialMarker",ResetOnSpawn=false,AlwaysOnTop=true,Size=UDim2.fromOffset(90,90),LightInfluence=0,Enabled=false,StudsOffsetWorldSpace=Vector3.new(0,3,0)})
local ringI=new("ImageLabel",marker,{BackgroundTransparency=1,Image=A.UI,ImageRectOffset=A.Rect.ring[1],ImageRectSize=A.Rect.ring[2],ImageColor3=C3(255,214,120),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.42),Size=UDim2.fromOffset(46,46)})
local glowI=new("ImageLabel",marker,{BackgroundTransparency=1,Image=A.UI,ImageRectOffset=A.Rect.glow[1],ImageRectSize=A.Rect.glow[2],ImageColor3=C3(255,214,120),ImageTransparency=0.5,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.42),Size=UDim2.fromOffset(70,70)})
local distL=new("TextLabel",marker,{BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0),Position=UDim2.fromScale(0.5,0.72),Size=UDim2.fromOffset(120,18),FontFace=F_BOLD,TextSize=13,TextColor3=CREAM,Text=""})
new("UIStroke",distL,{Color=INK,Thickness=1.5})

local function targetFor(step)
	local isl=workspace:FindFirstChild("Island")
	if step=="welcome" or step=="goal" then return isl and isl.NPCs:FindFirstChild("Leilani")
	elseif step=="dive" then return isl and isl:FindFirstChild("MainDock") and isl.MainDock:FindFirstChild("DiveEntrance")
	elseif step=="sell" then
		-- only point at Finn once you're carrying coral back up
		local hrp=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if (player:GetAttribute("BagCount") or 0)>0 and hrp and hrp.Position.Y>-4 then return isl and isl.NPCs:FindFirstChild("Finn") end
	elseif step=="mine" then
		local reef=workspace:FindFirstChild("Ocean") and workspace.Ocean:FindFirstChild("Reef")
		if reef then for _,m in ipairs(reef:GetChildren()) do if m:GetAttribute("TutorialFor")==player.UserId and not m:GetAttribute("Broken") then return m end end end
	end
end

local current
local function show(step)
	current=step
	local d=step and STEPS[step]
	if not d then
		if gui.Enabled then tw(note,0.25,{Position=UDim2.new(1,-20,1,-116)}).Completed:Connect(function() if not current then gui.Enabled=false end end) end
		marker.Enabled=false return
	end
	stepL.Text=string.upper("Step "..table.find(ORDER,step).." of "..#ORDER)
	whoL.Text=d.who textL.Text=d.text
	nextB.Visible=d.button~=nil nextB.Text=d.button or ""
	gui.Enabled=true
	note.Position=UDim2.new(1,-20,1,-116) tw(note,0.4,{Position=UDim2.new(1,-20,1,-140)},Enum.EasingStyle.Back)
	local s=RS:FindFirstChild("SFX") and RS.SFX:FindFirstChild("Click") if s then local c=s:Clone() c.PlaybackSpeed=0.8 c.Parent=cam c:Play() game.Debris:AddItem(c,2) end
end
player:GetAttributeChangedSignal("TutorialStep"):Connect(function() show(player:GetAttribute("TutorialStep")) end)

local t=0
RunService.RenderStepped:Connect(function(dt)
	if not current then return end
	local myRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart") local wr=workspace:FindFirstChild("WelcomeReef") local onReef=wr and myRoot and (myRoot.Position-wr:GetPivot().Position).Magnitude<120
	if onReef or player:GetAttribute("IntroDone") or player.PlayerGui:FindFirstChild("IntroGui") or player.PlayerGui:FindFirstChild("DiveCinematic") and player.PlayerGui.DiveCinematic:GetAttribute("Playing") then note.Visible=false else note.Visible=true end
	t+=dt
	local tgt=targetFor(current)
	if tgt then
		marker.Adornee=tgt:IsA("Model") and (tgt.PrimaryPart or tgt:FindFirstChildWhichIsA("BasePart",true)) or tgt
		marker.Enabled=marker.Adornee~=nil
		ringI.Size=UDim2.fromOffset(46+math.sin(t*3)*6,46+math.sin(t*3)*6) glowI.ImageTransparency=0.45+math.sin(t*3)*0.15
		local hrp=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local pos=tgt:IsA("Model") and tgt:GetPivot().Position or tgt.Position
		distL.Text=hrp and (math.floor((hrp.Position-pos).Magnitude).." m") or ""
	else marker.Enabled=false end
end)
show(player:GetAttribute("TutorialStep"))
