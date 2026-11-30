-- @studio: Disabled (Enabled=false in Studio)
-- ZoneTitle: shows the zone name when you swim into a new part of Reef 1
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local RS=game.ReplicatedStorage
local T=require(RS:WaitForChild("UITheme"))
local Cat=require(RS:WaitForChild("CoralCatalog"))
local player=Players.LocalPlayer

local SUB={
	Shallows="Sunlit and easy. Watch the drop-off.",
	Twilight="The light is fading. Caves hide rare coral.",
	Trench="Cold and dark. The shark hunts here.",
	GlowCaves="Nothing grows here without its own light.",
	Bottom="Under The Song. Few divers make it this far.",
}

local gui=Instance.new("ScreenGui") gui.Name="ZoneTitle" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=4 gui.Parent=player:WaitForChild("PlayerGui")
local holder=Instance.new("Frame",gui) holder.BackgroundTransparency=1 holder.AnchorPoint=Vector2.new(0.5,0) holder.Position=UDim2.new(0.5,0,0.2,0) holder.Size=UDim2.fromOffset(600,90)
local function lbl(size,y,font,col)
	local l=Instance.new("TextLabel",holder) l.BackgroundTransparency=1 l.Size=UDim2.new(1,0,0,size+6) l.Position=UDim2.fromOffset(0,y) l.FontFace=font l.TextSize=size l.TextColor3=col l.TextTransparency=1
	local s=Instance.new("UIStroke",l) s.Thickness=size>30 and 3 or 2 s.Color=T.Ink s.Transparency=1
	return l,s
end
local title,ts=lbl(44,0,T.Font,T.Cream)
local line=Instance.new("Frame",holder) line.AnchorPoint=Vector2.new(0.5,0) line.Position=UDim2.new(0.5,0,0,54) line.Size=UDim2.fromOffset(0,3) line.BorderSizePixel=0 line.BackgroundColor3=T.Coral
local sub,ss=lbl(18,62,T.Body,T.Muted)

local shownId,showToken=nil,0
local function show(z)
	showToken+=1 local tok=showToken
	title.Text=string.upper(z.name) sub.Text=SUB[z.id] or ""
	line.BackgroundColor3=z.id=="Bottom" and T.Sun or T.Coral
	local fi=TweenInfo.new(0.6,Enum.EasingStyle.Quad)
	for _,o in ipairs({title,sub}) do TS:Create(o,fi,{TextTransparency=0}):Play() end
	for _,o in ipairs({ts,ss}) do TS:Create(o,fi,{Transparency=0}):Play() end
	TS:Create(line,TweenInfo.new(0.7,Enum.EasingStyle.Quint),{Size=UDim2.fromOffset(220,3)}):Play()
	task.delay(3.2,function()
		if tok~=showToken then return end
		local fo=TweenInfo.new(0.8)
		for _,o in ipairs({title,sub}) do TS:Create(o,fo,{TextTransparency=1}):Play() end
		for _,o in ipairs({ts,ss}) do TS:Create(o,fo,{Transparency=1}):Play() end
		TS:Create(line,fo,{Size=UDim2.fromOffset(0,3)}):Play()
	end)
end

-- only inside the reef area, and only after you've been in a zone for a moment
local pending,since=nil,0
while true do
	task.wait(0.4)
	local h=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if h and not player:GetAttribute("InArena") then
		local p=h.Position
		local inReef=p.X>-80 and p.X<75 and p.Z>155 and p.Z<315 and p.Y<-3
		local z=inReef and Cat.zoneOf(-p.Y) or nil
		local id=z and z.id or nil
		if id~=pending then pending,since=id,os.clock() end
		if id and id~=shownId and os.clock()-since>0.8 then shownId=id show(z) end
		if not id and os.clock()-since>4 then shownId=nil end
	end
end
