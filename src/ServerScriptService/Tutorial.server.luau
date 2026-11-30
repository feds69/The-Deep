-- Tutorial (first 5 minutes): Leilani's welcome -> dive -> mine your first coral -> add it to the Book -> sell to Finn -> the Shell Pick goal.
-- Server owns the steps (player attribute "TutorialStep"); the client (TutorialClient) only shows notes and markers.
-- Runs once per player: CoralMining saves/loads TutorialDone. Veterans (any pearls, Book corals or level > 1 on load) skip it.
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local R=RS:WaitForChild("Remotes")
local Spawner=require(script.Parent:WaitForChild("CoralSpawner"))

local STEPS={"welcome","dive","mine","book","sell","goal"}
local TR=R:FindFirstChild("Tutorial") or Instance.new("RemoteFunction") TR.Name="Tutorial" TR.Parent=R
local DIVE=workspace:WaitForChild("Island"):WaitForChild("DivePier"):WaitForChild("DiveEntrance")
local divePos=(DIVE:IsA("Model") and DIVE:GetPivot() or DIVE.CFrame).Position

local function setStep(plr,name)
	if not plr.Parent then return end
	plr:SetAttribute("TutorialStep",name)
end
local function finish(plr)
	plr:SetAttribute("TutorialStep",nil) plr:SetAttribute("TutorialDone",true)
	plr:SetAttribute("TutorialCoral",nil)
end

-- a guaranteed Book coral (Reef Coral, Common) on the spot nearest the dive pier, tagged for this player
local function spawnFirstCoral(plr)
	local best,bd
	for _,v in ipairs(game.ServerStorage:WaitForChild("CoralSpots"):GetChildren()) do
		if v:GetAttribute("Zone")=="Shallows" and not v:GetAttribute("Cave") then
			local d=(v.Value.Position-divePos).Magnitude
			if not bd or d<bd then best,bd=v.Value.Position,d end
		end
	end
	local m=Spawner.Spawn("Shallows","reef_common",function(sp) return best and (sp.cf.Position-best).Magnitude<40 end)
		or Spawner.Spawn("Shallows","reef_common")
	if m then
		m.Name="Reef Coral ("..plr.UserId..")"
		m:SetAttribute("TutorialFor",plr.UserId)
		plr:SetAttribute("TutorialCoral",m.Name)
	end
end

local function run(plr)
	-- wait for CoralMining to load the save
	local t0=os.clock()
	while plr.Parent and not plr:GetAttribute("Loaded") and os.clock()-t0<30 do task.wait(0.5) end
	if not plr.Parent or plr:GetAttribute("TutorialDone") then return end
	local pearls=plr.leaderstats.Pearls
	if pearls.Value>0 or #plr.Book:GetChildren()>0 or (plr:GetAttribute("Level") or 1)>1 then plr:SetAttribute("TutorialDone",true) return end

	-- 1. welcome (client shows Leilani's lines, then asks the server to move on)
	setStep(plr,"welcome")
	while plr.Parent and plr:GetAttribute("TutorialStep")=="welcome" do task.wait(0.3) end
	-- 2. dive: below 6 m
	setStep(plr,"dive")
	while plr.Parent and plr:GetAttribute("TutorialStep")=="dive" do
		local h=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if h and h.Position.Y<-6 then break end task.wait(0.4)
	end
	if not plr.Parent or plr:GetAttribute("TutorialDone") then return end
	-- 3. mine the guaranteed coral (or any Book coral)
	spawnFirstCoral(plr)
	setStep(plr,"mine")
	local function hasBookCoral() for _,v in ipairs(plr.Inventory:GetChildren()) do if v.Value>0 and not v.Name:find("^plain") then return true end end end
	while plr.Parent and plr:GetAttribute("TutorialStep")=="mine" and not hasBookCoral() and #plr.Book:GetChildren()==0 do task.wait(0.4) end
	if not plr.Parent or plr:GetAttribute("TutorialDone") then return end
	-- 4. add it to the Book
	setStep(plr,"book")
	while plr.Parent and plr:GetAttribute("TutorialStep")=="book" and #plr.Book:GetChildren()==0 do task.wait(0.4) end
	if not plr.Parent or plr:GetAttribute("TutorialDone") then return end
	-- 5. sell to Finn (pearls go up). If the bag has no plain coral yet, mining more is the hint.
	setStep(plr,"sell")
	local start=pearls.Value
	while plr.Parent and plr:GetAttribute("TutorialStep")=="sell" and pearls.Value<=start do task.wait(0.4) end
	if not plr.Parent or plr:GetAttribute("TutorialDone") then return end
	-- 6. the goal: Shell Pick (180 pearls). Client closes it.
	setStep(plr,"goal")
	while plr.Parent and plr:GetAttribute("TutorialStep")=="goal" do task.wait(0.4) end
	if plr.Parent then finish(plr) end
end

TR.OnServerInvoke=function(plr,action)
	local step=plr:GetAttribute("TutorialStep")
	if action=="next" and (step=="welcome" or step=="goal") then setStep(plr,step=="welcome" and "dive" or "done") return true end
	if action=="skip" and step then finish(plr) return true end
	return false
end
-- admin test: restart the tutorial for yourself
do local be=game.ServerStorage:FindFirstChild("RestartTutorial") or Instance.new("BindableEvent") be.Name="RestartTutorial" be.Parent=game.ServerStorage
	be.Event:Connect(function(plr) plr:SetAttribute("TutorialDone",nil) plr:SetAttribute("TutorialStep",nil) task.spawn(function()
		-- run() normally skips veterans; for the admin test go straight through the steps
		local b=plr.Book:FindFirstChild("reef_common") if b then b:Destroy() plr:SetAttribute("BookCount",#plr.Book:GetChildren()) end
		local pearls=plr.leaderstats.Pearls
		setStep(plr,"welcome")
		while plr.Parent and plr:GetAttribute("TutorialStep")=="welcome" do task.wait(0.3) end
		if plr:GetAttribute("TutorialDone") then return end
		setStep(plr,"dive")
		while plr.Parent and plr:GetAttribute("TutorialStep")=="dive" do local h=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") if h and h.Position.Y<-6 then break end task.wait(0.4) end
		if plr:GetAttribute("TutorialDone") then return end
		spawnFirstCoral(plr) setStep(plr,"mine")
		local inv0=plr.Inventory:FindFirstChild("reef_common") and plr.Inventory.reef_common.Value or 0
		while plr.Parent and plr:GetAttribute("TutorialStep")=="mine" and (plr.Inventory:FindFirstChild("reef_common") and plr.Inventory.reef_common.Value or 0)<=inv0 do task.wait(0.4) end
		if plr:GetAttribute("TutorialDone") then return end
		setStep(plr,"book") local b0=#plr.Book:GetChildren()
		while plr.Parent and plr:GetAttribute("TutorialStep")=="book" and #plr.Book:GetChildren()<=b0 do task.wait(0.4) end
		if plr:GetAttribute("TutorialDone") then return end
		setStep(plr,"sell") local p0=pearls.Value
		while plr.Parent and plr:GetAttribute("TutorialStep")=="sell" and pearls.Value<=p0 do task.wait(0.4) end
		if plr:GetAttribute("TutorialDone") then return end
		setStep(plr,"goal")
		while plr.Parent and plr:GetAttribute("TutorialStep")=="goal" do task.wait(0.4) end
		if plr.Parent then finish(plr) end
	end) end)
end

Players.PlayerAdded:Connect(function(plr) task.spawn(run,plr) end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(run,p) end
