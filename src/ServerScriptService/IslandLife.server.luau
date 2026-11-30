-- IslandLife: villagers who stroll between the districts so the island never feels empty.
-- They're cosmetic (no prompts), cloned from Finn's rig with different colours, and walk with the R15 walk animation.
local isl=workspace:WaitForChild("Island")
local src=isl:WaitForChild("NPCs"):WaitForChild("Finn")
local folder=isl:FindFirstChild("Villagers") or Instance.new("Folder",isl) folder.Name="Villagers"
folder:ClearAllChildren()

local STOPS={ -- district squares + a few in-between spots
	Vector3.new(-175,0,-40),Vector3.new(-150,0,-200),Vector3.new(0,0,-195),Vector3.new(0,0,-300),
	Vector3.new(150,0,-115),Vector3.new(160,0,40),Vector3.new(12,0,-70),Vector3.new(-60,0,-120),Vector3.new(70,0,-150),Vector3.new(-120,0,40),
}
local SHIRTS={Color3.fromRGB(168,52,44),Color3.fromRGB(40,120,130),Color3.fromRGB(196,150,72),Color3.fromRGB(110,90,150),Color3.fromRGB(80,110,70),Color3.fromRGB(150,110,80),Color3.fromRGB(70,90,140),Color3.fromRGB(190,170,140)}
local SKIN={Color3.fromRGB(234,184,146),Color3.fromRGB(198,140,100),Color3.fromRGB(140,94,64),Color3.fromRGB(96,64,44)}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local function ground(p) local r=workspace:Raycast(Vector3.new(p.X,200,p.Z),Vector3.new(0,-400,0),rp) return Vector3.new(p.X,(r and r.Position.Y or 4)+3,p.Z) end

local WALK="rbxassetid://507777826" local IDLE="rbxassetid://507766388"
local rng=Random.new()
local function spawnVillager(i)
	local v=src:Clone() v.Name="Villager"..i
	for _,d in ipairs(v:GetDescendants()) do
		if d:IsA("LocalScript") or d:IsA("Script") or d:IsA("ProximityPrompt") or d.Name=="TalkPoint" or d:IsA("BillboardGui") then d:Destroy() end
	end
	local bc=v:FindFirstChildOfClass("BodyColors")
	if bc then local s=SKIN[rng:NextInteger(1,#SKIN)] bc.HeadColor3=s bc.LeftArmColor3=s bc.RightArmColor3=s bc.LeftLegColor3=SHIRTS[rng:NextInteger(1,#SHIRTS)] bc.RightLegColor3=bc.LeftLegColor3 bc.TorsoColor3=SHIRTS[rng:NextInteger(1,#SHIRTS)] end
	for _,c in ipairs(v:GetChildren()) do if c:IsA("Shirt") or c:IsA("Pants") then c:Destroy() end end
	local hum=v:FindFirstChildOfClass("Humanoid") hum.WalkSpeed=rng:NextNumber(7,10) hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	for _,p in ipairs(v:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=false p.CanCollide=(p.Name=="HumanoidRootPart") end end
	local start=STOPS[rng:NextInteger(1,#STOPS)]+Vector3.new(rng:NextNumber(-10,10),0,rng:NextNumber(-10,10))
	v:PivotTo(CFrame.new(ground(start)))
	v.Parent=folder
	pcall(function() v.HumanoidRootPart:SetNetworkOwner(nil) end)
	local anim=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
	local wa=Instance.new("Animation") wa.AnimationId=WALK local ia=Instance.new("Animation") ia.AnimationId=IDLE
	local walk=anim:LoadAnimation(wa) walk.Looped=true local idle=anim:LoadAnimation(ia) idle.Looped=true
	task.spawn(function()
		while v.Parent do
			local goal=STOPS[rng:NextInteger(1,#STOPS)]+Vector3.new(rng:NextNumber(-12,12),0,rng:NextNumber(-12,12))
			idle:Stop(0.2) walk:Play(0.2)
			-- walk in 12-stud legs so MoveTo never times out
			local from=v.HumanoidRootPart.Position
			local legs=math.max(1,math.ceil((goal-from).Magnitude/12))
			for k=1,legs do
				if not v.Parent then return end
				hum:MoveTo(ground(from:Lerp(goal,k/legs)))
				local done=false local c=hum.MoveToFinished:Connect(function() done=true end)
				local t0=os.clock() while not done and os.clock()-t0<4 do task.wait(0.1) end c:Disconnect()
			end
			walk:Stop(0.3) idle:Play(0.3)
			task.wait(rng:NextNumber(4,12))
		end
	end)
end
for i=1,8 do spawnVillager(i) task.wait(0.2) end
