-- IntroSpawn: everyone joins on the Welcome Reef and watches the island rise. When they press PLAY the
-- client fires IntroFinished:
--   * first time (no saved TutorialDone) -> dropped halfway down the reef pit, facing the Tutorial Coral,
--     pick in hand, and the tutorial starts (ServerScriptService.Tutorial runs the steps)
--   * returning players -> the normal island spawn point
-- Dying during the tutorial puts you back in front of the Tutorial Coral; afterwards you respawn on the island.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local ev = RS:FindFirstChild("IntroFinished") or Instance.new("RemoteEvent")
ev.Name = "IntroFinished"
ev.Parent = RS

local welcome = workspace:WaitForChild("WelcomeReef"):WaitForChild("WelcomeSpawn")
local islandSpawn = workspace:WaitForChild("Island"):WaitForChild("SpawnLocation")

-- the Tutorial Coral: a plain Shallow Coral (sellable to Finn) on a ledge halfway down the pit wall,
-- right below the exit lift. It has no Zone, so the mining script regrows it in place.
local Cat = require(RS:WaitForChild("CoralCatalog"))
local reef = workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local ledge = workspace:WaitForChild("Ocean"):WaitForChild("TutorialLedge")
local CORAL_POS = ledge.Position + Vector3.new(0, ledge.Size.Y / 2, 0)
local SPAWN_POS = CORAL_POS + Vector3.new(0, 3, 9) -- in open water in front of the coral, facing it
do
	local sp = Cat.ById.plain_shallows
	local tpl
	for _, t in RS:WaitForChild("CoralTemplates"):GetChildren() do if t:GetAttribute("Species") == "plain_shallows" then tpl = t break end end
	if tpl and sp then
		local m = tpl:Clone()
		m.Name = "TutorialCoral"
		m:PivotTo(CFrame.new(CORAL_POS))
		m:SetAttribute("Species", sp.id) m:SetAttribute("Rarity", sp.rarity)
		m:SetAttribute("Mineable", true) m:SetAttribute("MinPower", sp.minPower)
		m:SetAttribute("HP", sp.hp) m:SetAttribute("MaxHP", sp.hp)
		m:SetAttribute("Tier", 1) m:SetAttribute("Starter", true) m:SetAttribute("TutorialCoral", true)
		m.Parent = reef
	else
		warn("IntroSpawn: no plain_shallows template for the Tutorial Coral")
	end
end

local tutSpawn = Instance.new("SpawnLocation")
tutSpawn.Name = "TutorialSpawn"
tutSpawn.Anchored = true tutSpawn.CanCollide = false tutSpawn.CanQuery = false tutSpawn.Transparency = 1
tutSpawn.Size = Vector3.new(4, 1, 4) tutSpawn.Neutral = true tutSpawn.Duration = 0
tutSpawn.CFrame = CFrame.new(SPAWN_POS)
local dec = tutSpawn:FindFirstChildOfClass("Decal") if dec then dec:Destroy() end
tutSpawn.Parent = workspace.Ocean

local function faceCoral(plr, char)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hrp or not hum then return end
	hrp.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(CFrame.lookAt(SPAWN_POS, CORAL_POS + Vector3.new(0, 2, 0)))
	local pick = plr:WaitForChild("Backpack"):WaitForChild("Coral Pick", 5)
	if pick and hum.Health > 0 then hum:EquipTool(pick) end
end

local function inTutorial(plr) local s = plr:GetAttribute("TutorialStep") return s ~= nil and s ~= "done" end

local started = {}
local function watch(plr)
	plr.RespawnLocation = welcome
	plr:GetAttributeChangedSignal("TutorialDone"):Connect(function()
		if plr:GetAttribute("TutorialDone") then plr.RespawnLocation = islandSpawn end
	end)
	plr.CharacterAdded:Connect(function(char)
		if started[plr] and inTutorial(plr) then task.defer(faceCoral, plr, char) end
	end)
end
Players.PlayerAdded:Connect(watch)
for _, plr in Players:GetPlayers() do watch(plr) end
Players.PlayerRemoving:Connect(function(plr) started[plr] = nil end)

ev.OnServerEvent:Connect(function(plr)
	if started[plr] then return end
	started[plr] = true
	-- wait for the save to load so we know if they've done the tutorial
	local t0 = os.clock()
	while plr.Parent and not plr:GetAttribute("Loaded") and os.clock() - t0 < 15 do task.wait(0.2) end
	if not plr.Parent then return end
	local char = plr.Character
	if plr:GetAttribute("TutorialDone") then
		plr.RespawnLocation = islandSpawn
		if char then char:PivotTo(islandSpawn.CFrame * CFrame.new(0, 4, 0)) end
		return
	end
	plr.RespawnLocation = tutSpawn
	plr:SetAttribute("TutorialStep", "mine")
	if char then faceCoral(plr, char) end
end)

