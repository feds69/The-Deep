-- Shop gear displays: each item floats and slowly turns in front of its glowing rarity plate.
local CS=game:GetService("CollectionService") local RunService=game:GetService("RunService")
local slots={}
local function add(s) local it=s:WaitForChild("Item",5) local base=s:GetAttribute("Base") if it and base then slots[s]={it=it,base=base,ph=math.random()*6.28} end end
for _,s in ipairs(CS:GetTagged("GearDisplay")) do task.spawn(add,s) end
CS:GetInstanceAddedSignal("GearDisplay"):Connect(function(s) task.spawn(add,s) end)
CS:GetInstanceRemovedSignal("GearDisplay"):Connect(function(s) slots[s]=nil end)
local cam=workspace.CurrentCamera
RunService.RenderStepped:Connect(function()
	local t=os.clock()
	for s,d in pairs(slots) do
		if not s.Parent then slots[s]=nil continue end
		if (d.base.Position-cam.CFrame.Position).Magnitude<120 then
			local bob=math.sin(t*1.6+d.ph)*0.12
			local spin=math.sin(t*0.6+d.ph)*math.rad(35)
			d.it:PivotTo(d.base*CFrame.new(0,bob,0)*CFrame.Angles(0,spin,0))
		end
	end
end)
