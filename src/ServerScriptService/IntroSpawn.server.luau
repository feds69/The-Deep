-- IntroSpawn: new joins spawn on the Welcome Reef (island rise intro). When the intro finishes the
-- client fires IntroFinished; the player is dropped into the water right next to the Starter Coral
-- (a Pebble Brain on the sand below the dive pier) with the Coral Pick in hand, so they can mine at once.
-- After that, if they die (e.g. run out of air) they respawn back beside the Starter Coral, pick in hand.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local ev = RS:FindFirstChild("IntroFinished") or Instance.new("RemoteEvent")
ev.Name = "IntroFinished"
ev.Parent = RS

local welcome = workspace:WaitForChild("WelcomeReef"):WaitForChild("WelcomeSpawn")
local islandSpawn = workspace:WaitForChild("Island"):WaitForChild("SpawnLocation")

local done = {}
Players.PlayerAdded:Connect(function(plr)
	plr.RespawnLocation = welcome
end)
for _, plr in Players:GetPlayers() do plr.RespawnLocation = plr.RespawnLocation or welcome end
Players.PlayerRemoving:Connect(function(plr) done[plr] = nil end)

-- the Starter Coral: always one Pebble Brain on the sand beside the main dock
local Cat = require(RS:WaitForChild("CoralCatalog"))
local reef = workspace:WaitForChild("Ocean"):WaitForChild("Reef")
local CORAL_POS = Vector3.new(-17, 0, 166) -- x/z, just off the right side of the main dock; y comes from the seabed
local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = { workspace.Terrain }
terrainOnly.IgnoreWater = true
local bed = workspace:Raycast(CORAL_POS + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), terrainOnly)
local BED_Y = bed and bed.Position.Y or -10
local starter
do
	local sp = Cat.ById.pebble_brain
	local templates = RS:WaitForChild("CoralTemplates")
	local tpl
	for _, t in templates:GetChildren() do if t:GetAttribute("Species") == "pebble_brain" then tpl = t break end end
	if tpl and sp then
		starter = tpl:Clone()
		starter.Name = "StarterCoral"
		starter:PivotTo(CFrame.new(CORAL_POS.X, BED_Y, CORAL_POS.Z))
		starter:SetAttribute("Species", sp.id) starter:SetAttribute("Rarity", sp.rarity)
		starter:SetAttribute("Mineable", true) starter:SetAttribute("MinPower", sp.minPower)
		starter:SetAttribute("HP", sp.hp) starter:SetAttribute("MaxHP", sp.hp)
		starter:SetAttribute("Tier", 1) starter:SetAttribute("Starter", true)
		starter.Parent = reef -- no Zone attribute, so the mining script regrows it in place
	else
		warn("IntroSpawn: no pebble_brain template for the Starter Coral")
	end
end

-- respawn point on the sand beside the Starter Coral (used after the intro)
local coralPos = Vector3.new(CORAL_POS.X, BED_Y, CORAL_POS.Z)
local coralSpawn = Instance.new("SpawnLocation")
coralSpawn.Name = "CoralSpawn"
coralSpawn.Anchored = true
coralSpawn.CanCollide = false
coralSpawn.CanQuery = false
coralSpawn.Transparency = 1
coralSpawn.Size = Vector3.new(4, 1, 4)
coralSpawn.Neutral = true
coralSpawn.Duration = 0
coralSpawn.CFrame = CFrame.new(coralPos + Vector3.new(0, 0.5, -7))
local dec = coralSpawn:FindFirstChildOfClass("Decal") if dec then dec:Destroy() end
coralSpawn.Parent = workspace.Ocean

local function faceCoral(plr, char)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hrp or not hum then return end
	local pos = coralPos + Vector3.new(0, 4, -7)
	hrp.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(CFrame.lookAt(pos, coralPos + Vector3.new(0, 2, 0)))
	local pick = plr:WaitForChild("Backpack"):WaitForChild("Coral Pick", 5)
	if pick and hum.Health > 0 then hum:EquipTool(pick) end
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function(char)
		if done[plr] then task.defer(faceCoral, plr, char) end
	end)
end)

ev.OnServerEvent:Connect(function(plr)
	if done[plr] then return end
	done[plr] = true
	plr.RespawnLocation = coralSpawn
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hrp and hum then
		-- in the water, a few studs in front of the coral, facing it
		local coralPos = Vector3.new(CORAL_POS.X, BED_Y, CORAL_POS.Z)
		local pos = coralPos + Vector3.new(0, 4, -7)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.lookAt(pos, coralPos + Vector3.new(0, 2, 0)))
		-- pick in hand so the first click mines
		local pick = plr.Backpack:FindFirstChild("Coral Pick")
		if pick then hum:EquipTool(pick) end
	end
end)
