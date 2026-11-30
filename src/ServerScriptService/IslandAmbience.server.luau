-- The Song: every 40-70s the fountain pearl glows (sound removed - too loud)
local F=workspace.Island.Plaza.Fountain
while true do
	task.wait(math.random(40,70))
	F:SetAttribute("Singing",true)
	task.wait(9)
	F:SetAttribute("Singing",false)
end
