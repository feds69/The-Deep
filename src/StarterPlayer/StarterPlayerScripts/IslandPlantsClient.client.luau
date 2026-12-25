-- Keeps the island plants cheap to draw. Near the camera: the full plant. Further away: its simple copy (RS.IslandPlantsLow).
-- Phones and Low graphics: simple copies everywhere, about half the small plants, small plants hidden far away, no plant shadows.
local RS=game:GetService("ReplicatedStorage") local UIS=game:GetService("UserInputService") local plr=game:GetService("Players").LocalPlayer
if not game:IsLoaded() then game.Loaded:Wait() end
local P=workspace:WaitForChild("Island"):WaitForChild("IslandPlants") local Low=RS:WaitForChild("IslandPlantsLow")
local NEAR,BACK,HIDE=95,110,170
local list,shade={}, {}
for _,d in P:GetDescendants() do if d:IsA("BasePart") then
	local src=Low:FindFirstChild(d.Name) local e={full=d,home=d.Parent,pos=d.Position,extra=d:GetAttribute("Extra")==true,small=d.Parent.Name~="Palms",now=d}
	if src then local sc=d.Size.X/src:GetAttribute("S0") local c,l=src:GetAttribute("C0"),src.CFrame
		local q=src:Clone() q.Size=src.Size*sc q.CFrame=d.CFrame*(c.Rotation+c.Position*sc):Inverse()*(l.Rotation+l.Position*sc) q.CastShadow=not e.small e.low=q end
	if d.CastShadow then shade[#shade+1]=d end
	list[#list+1]=e
end end
local light=nil
local function check()
	local v=plr:GetAttribute("SetLowGfx")==true or (UIS.TouchEnabled and not UIS.MouseEnabled) if v==light then return end light=v
	for _,d in shade do d.CastShadow=not v end for _,e in list do if e.low then e.low.CastShadow=not v and not e.small end end
end
check() plr:GetAttributeChangedSignal("SetLowGfx"):Connect(check)
local function want(e,cam)
	local d=(e.pos-cam).Magnitude
	if light then if e.extra or (e.small and d>HIDE) then return nil end return e.low or e.full end
	if not e.low then return e.full end
	if d<NEAR then return e.full elseif d>BACK then return e.low end
	return e.now or e.low
end
local i=0
while true do
	local cam=workspace.CurrentCamera.CFrame.Position
	for _=1,90 do i=i%#list+1 local e=list[i] local w=want(e,cam) if w~=e.now then if e.now then e.now.Parent=nil end if w then w.Parent=e.home end e.now=w end end
	task.wait()
end
