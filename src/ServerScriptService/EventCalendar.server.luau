-- EventCalendar: when things happen in the sea. In about every 20 minutes there is one Golden Coral, one Battle and one Night Tide,
-- at times nobody can predict, with at least 5 minutes between the Golden Coral and the Battle. The Night Tide fills the gap after a Battle.
-- The menus read GoldenNextAt, BattleNextAt and NightNextAt on workspace.
local SS = game.ServerStorage
local golden, battle = SS:WaitForChild("GoldenTrigger"), SS:WaitForChild("BattleTrigger")
local Notify = game.ReplicatedStorage:WaitForChild("Notify")
local rng = Random.new()
local GAP = 300
local function now() return workspace:GetServerTimeNow() end
local function set(k, v) workspace:SetAttribute(k, v) end
local function waitUntil(t, warnAt, warn)
	while now() < t do
		task.wait(0.5)
		if warn and t - now() <= warnAt then warn() warn = nil end
	end
end
local function run(trigger, flag) -- starts it and waits until it is over
	trigger:Fire()
	local t = os.clock()
	while not workspace:GetAttribute(flag) and os.clock() - t < 10 do task.wait(0.2) end
	while workspace:GetAttribute(flag) and os.clock() - t < 600 do task.wait(0.5) end
	return now()
end

task.wait(1)
local goldenAt = now() + rng:NextNumber(270, 420) -- a new server: first some time to dive
local battleAt = goldenAt + rng:NextNumber(480, 600)
while true do
	set("GoldenNextAt", goldenAt) set("BattleNextAt", battleAt)
	waitUntil(goldenAt, 45, function() Notify:FireAllClients("Golden coral soon", "One rises from the reef in 45 seconds. Get in the water!") end)
	set("GoldenNextAt", nil)
	local over = run(golden, "GoldenActive")
	battleAt = math.max(battleAt, over + GAP)
	set("BattleNextAt", battleAt)
	goldenAt = battleAt + rng:NextNumber(630, 690)
	set("GoldenNextAt", goldenAt)
	waitUntil(battleAt)
	set("BattleNextAt", nil)
	over = run(battle, "BattleActive")
	goldenAt = math.max(goldenAt, over + GAP)
	battleAt = goldenAt + rng:NextNumber(480, 600)
	set("GoldenNextAt", goldenAt) set("BattleNextAt", battleAt)
	local nightAt = over + 45
	set("NightNextAt", nightAt)
	waitUntil(nightAt)
	set("NightNextAt", nil)
	set("ForceNightTide", true) -- CoralSpawner runs it
end
