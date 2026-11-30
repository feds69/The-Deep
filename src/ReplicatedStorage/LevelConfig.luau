-- Levels, XP curve and the diver titles (a new title every 10 levels)
local L={}
L.MaxLevel=100
-- XP needed to go from `level` to `level+1`
function L.xpFor(level) return math.floor(40*level^1.45+60) end
-- XP for mining, by coral tier (1 Reef, 2 Twilight, 3 Abyss, 4 Glow)
L.HitXP={1,2,4,8}
L.BreakXP={12,30,60,120}
L.Titles={
	{level=1,  name="Beach Paddler",     line="Still working out which way is up.",            color=Color3.fromRGB(232,226,210)},
	{level=10, name="Reef Snorkeler",    line="The shallows know your face now.",              color=Color3.fromRGB(140,230,240)},
	{level=20, name="Coral Cracker",     line="Finn has started saving you the good rate.",    color=Color3.fromRGB(255,170,150)},
	{level=30, name="Tide Runner",       line="Your air lasts longer than your excuses.",      color=Color3.fromRGB(110,200,255)},
	{level=40, name="Twilight Diver",    line="Where the light fades, you keep going.",        color=Color3.fromRGB(150,150,255)},
	{level=50, name="Trench Breaker",    line="The trench walls crack when you arrive.",       color=Color3.fromRGB(80,220,190)},
	{level=60, name="Pressure Proof",    line="The deep pushes. You push back harder.",        color=Color3.fromRGB(255,120,107)},
	{level=70, name="Glowcave Hunter",   line="You follow the light no one else can find.",    color=Color3.fromRGB(120,255,200)},
	{level=80, name="Abyss Walker",      line="The bottom of the trench is your back garden.", color=Color3.fromRGB(190,120,255)},
	{level=90, name="Shark Whisperer",   line="It still circles. It no longer bites.",         color=Color3.fromRGB(255,214,120)},
	{level=100,name="Legend of the Deep",line="The reef will tell stories about you.",         color=Color3.fromRGB(255,230,150)},
}
function L.titleFor(level)
	local t=L.Titles[1]
	for _,x in ipairs(L.Titles) do if level>=x.level then t=x end end
	return t
end
function L.isMilestone(level) for _,x in ipairs(L.Titles) do if x.level==level and level>1 then return true end end return false end
-- pearls given when you reach a new title
function L.milestoneReward(level) return level*60 end
return L
