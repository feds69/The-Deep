-- ZoneTitle: shows the name of the part of the reef you swim into, or of the island district you walk into
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local RS=game.ReplicatedStorage
local K=require(RS:WaitForChild("ReefKit"))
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
local root=K.layer(gui) local holder=Instance.new("Frame",root) holder.BackgroundTransparency=1 holder.AnchorPoint=Vector2.new(0.5,0) holder.Position=UDim2.new(0.5,0,0.26,0) holder.Size=UDim2.fromOffset(600,90)
local function lbl(size,y,font,col)
	local l=Instance.new("TextLabel",holder) l.BackgroundTransparency=1 l.Size=UDim2.new(1,0,0,size+6) l.Position=UDim2.fromOffset(0,y) l.FontFace=font l.TextSize=size l.TextColor3=col l.TextTransparency=1
	local s=Instance.new("UIStroke",l) s.Thickness=size>30 and 3 or 2 s.Color=K.INK s.Transparency=1
	return l,s
end
local title,ts=lbl(50,0,K.H,K.WHITE)
local line=Instance.new("Frame",holder) line.AnchorPoint=Vector2.new(0.5,0) line.Position=UDim2.new(0.5,0,0,62) line.Size=UDim2.fromOffset(0,4) line.BorderSizePixel=0 line.BackgroundColor3=K.HEAD.coral[1] 
local sub,ss=lbl(19,74,K.F,K.SOFT)

local shownId,showToken=nil,0
local function show(z)
	showToken+=1 local tok=showToken
	title.Text=z.name sub.Text=z.sub or SUB[z.id] or ""
	local rar=({Shallows="Common",Twilight="Uncommon",Trench="Rare",GlowCaves="Epic",Bottom="Legendary"})[z.id] line.BackgroundColor3=rar and K.RAR[rar][1] or K.HEAD.coral[1] 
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
local districts={} do local life=workspace:WaitForChild("Island"):WaitForChild("Life",20) for _,m in life and life:GetChildren() or {} do if m:GetAttribute("District") then table.insert(districts,{id="land_"..m.Name,name=m:GetAttribute("District"),sub=m:GetAttribute("Sub"),at=Vector3.new(m:GetAttribute("X"),0,m:GetAttribute("Z")),r=m:GetAttribute("R") or 38}) end end end
local seen={} -- district -> when it was last shown
local pending,since=nil,0
while true do
	task.wait(0.4)
	local h=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if h and not player:GetAttribute("InArena") and not player:GetAttribute("TutorialStep") and not player:GetAttribute("EventPanel") then -- the tutorial card and the Golden Coral timer sit in the same place
		local p=h.Position
		local inReef=p.X>-80 and p.X<75 and p.Z>155 and p.Z<315 and p.Y<-3
		local z=inReef and Cat.zoneOf(-p.Y) or nil
		if p.Y>2 then local flat=Vector3.new(p.X,0,p.Z) for _,d in districts do if (flat-d.at).Magnitude<d.r and os.clock()-(seen[d.id] or -999)>180 then z=d end end end
		local id=z and z.id or nil
		if id~=pending then pending,since=id,os.clock() end
		if id and id~=shownId and os.clock()-since>0.8 then shownId=id seen[id]=os.clock() show(z) end
		if not id and os.clock()-since>4 then shownId=nil end
	end
end
