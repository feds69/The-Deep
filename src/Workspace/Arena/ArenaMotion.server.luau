-- Drives the battle arena's moving floors. Platforms are physics parts on
-- PrismaticConstraints, so players standing on them ride along naturally.
local arena=script.Parent
local movers=arena:WaitForChild("Movers")

local function own(m)
	for _,p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and not p.Anchored then
			pcall(function() p:SetNetworkOwner(nil) end)
		end
	end
end

local function runShuttle(m,delayStart)
	local pc=m:FindFirstChildWhichIsA("PrismaticConstraint",true)
	if not pc then return end
	local travel=m:GetAttribute("Travel") or pc.UpperLimit
	local pause=m:GetAttribute("Pause") or 2
	local moveTime=travel/math.max(pc.Speed,0.1)
	task.wait(delayStart)
	local atEnd=false
	while m.Parent do
		atEnd=not atEnd
		pc.TargetPosition=atEnd and travel or 0
		task.wait(moveTime+pause)
	end
end

for i,m in ipairs(movers:GetChildren()) do
	own(m)
	if m:FindFirstChildWhichIsA("PrismaticConstraint",true) then
		task.spawn(runShuttle,m,(i%2)*3)
	end
end
