-- Tutorial (first-time players only). IntroSpawn starts it by setting TutorialStep="mine" when the
-- player presses PLAY. The server moves through the steps; TutorialClient shows the card + arrows.
--   mine    -> break the Tutorial Coral in front of you
--   oxygen  -> look at your air bar (a few seconds)
--   airlift -> use the Air Lift to get to the surface
--   tube    -> swim to the glass lift tube and press E to get out
--   sell    -> sell your coral to Finn
--   gear    -> open the Gear Shop -> tutorial done (saved as TutorialDone)
local Players = game:GetService("Players")
local RS = game.ReplicatedStorage
local R = RS:WaitForChild("Remotes")

local TR = R:FindFirstChild("Tutorial") or Instance.new("RemoteFunction")
TR.Name = "Tutorial"
TR.Parent = R

local function step(plr) return plr:GetAttribute("TutorialStep") end
local function set(plr, s) if plr.Parent then plr:SetAttribute("TutorialStep", s) end end
local function bagCount(plr)
	local n = 0
	local inv = plr:FindFirstChild("Inventory")
	if inv then for _, v in inv:GetChildren() do if v:IsA("IntValue") or v:IsA("NumberValue") then n += v.Value end end end
	return n
end
local function root(plr) local c = plr.Character return c and c:FindFirstChild("HumanoidRootPart"), c end

local function finish(plr)
	plr:SetAttribute("TutorialStep", "done")
	plr:SetAttribute("TutorialDone", true)
	task.delay(4, function() if plr.Parent and plr:GetAttribute("TutorialStep") == "done" then plr:SetAttribute("TutorialStep", nil) end end)
end

local running = {}
local function run(plr)
	if running[plr] then return end
	running[plr] = true
	-- 1. mine: wait until the bag has coral in it
	-- start with half a tank so the Air Lift feels needed
	local max0 = plr:GetAttribute("MaxBreath") or 40
	plr:SetAttribute("Breath", max0 * 0.5)
	local start = bagCount(plr)
	local function topUp() local max = plr:GetAttribute("MaxBreath") or 40 if (plr:GetAttribute("Breath") or max) < max * 0.2 then plr:SetAttribute("Breath", max * 0.3) end end
	while plr.Parent and step(plr) == "mine" and bagCount(plr) <= start do topUp() task.wait(0.25) end
	if step(plr) == "mine" then set(plr, "oxygen") end
	-- 2. oxygen: show the air bar for a few seconds
	if step(plr) == "oxygen" then task.wait(2.5) if step(plr) == "oxygen" then set(plr, "airlift") end end
	-- 3. air lift: wait until they've used it and reached the surface
	if step(plr) == "airlift" then
		local used = false
		while plr.Parent and step(plr) == "airlift" do
			local hrp, char = root(plr)
			if char and char:GetAttribute("AirLift") then used = true end
			if hrp and hrp.Position.Y > -4 and (used or hrp.Position.Y > -3) then break end
			-- keep them safe while they learn: top the air up if it gets low
			local max = plr:GetAttribute("MaxBreath") or 40
			if (plr:GetAttribute("Breath") or max) < max * 0.2 then plr:SetAttribute("Breath", max * 0.3) end
			task.wait(0.2)
		end
		if step(plr) == "airlift" then set(plr, "tube") end
	end
	-- 4. tube: wait until they're up on the dock
	if step(plr) == "tube" then
		while plr.Parent and step(plr) == "tube" do
			local hrp = root(plr)
			if hrp and hrp.Position.Y > 7 then break end
			task.wait(0.25)
		end
		if step(plr) == "tube" then set(plr, "sell") end
	end
	-- 5. sell: pearls go up
	if step(plr) == "sell" then
		local ls = plr:FindFirstChild("leaderstats")
		local p0 = ls and ls:FindFirstChild("Pearls") and ls.Pearls.Value or 0
		while plr.Parent and step(plr) == "sell" do
			local cur = ls and ls:FindFirstChild("Pearls") and ls.Pearls.Value or 0
			if cur > p0 then break end
			task.wait(0.25)
		end
		if step(plr) == "sell" then set(plr, "gear") end
	end
	-- 6. gear: the client tells us when the Gear Shop has been opened
	while plr.Parent and step(plr) == "gear" do task.wait(0.3) end
	running[plr] = nil
end

Players.PlayerAdded:Connect(function(plr)
	plr:GetAttributeChangedSignal("TutorialStep"):Connect(function()
		if step(plr) == "mine" then task.spawn(run, plr) end
	end)
end)
for _, plr in Players:GetPlayers() do
	plr:GetAttributeChangedSignal("TutorialStep"):Connect(function()
		if step(plr) == "mine" then task.spawn(run, plr) end
	end)
end
Players.PlayerRemoving:Connect(function(plr) running[plr] = nil end)

TR.OnServerInvoke = function(plr, action)
	local s = step(plr)
	if action == "gearOpened" and s == "gear" then finish(plr) return true end
	if action == "skip" and s and s ~= "done" then finish(plr) return true end
	return false
end

-- admin test: restart the tutorial for yourself (forgets TutorialDone, drops you at the Tutorial Coral)
do
	local be = game.ServerStorage:FindFirstChild("RestartTutorial") or Instance.new("BindableEvent")
	be.Name = "RestartTutorial"
	be.Parent = game.ServerStorage
	be.Event:Connect(function(plr)
		plr:SetAttribute("TutorialDone", nil)
		plr:SetAttribute("TutorialStep", nil)
		local sp = workspace.Ocean:FindFirstChild("TutorialSpawn")
		if sp then plr.RespawnLocation = sp end
		local coral = workspace.Ocean.Reef:FindFirstChild("TutorialCoral")
		local char = plr.Character
		if char and sp and coral then
			char:PivotTo(CFrame.lookAt(sp.Position, coral:GetPivot().Position + Vector3.new(0, 2, 0)))
			local pick = plr.Backpack:FindFirstChild("Coral Pick")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if pick and hum then hum:EquipTool(pick) end
		end
		plr:SetAttribute("TutorialStep", "mine")
	end)
end
