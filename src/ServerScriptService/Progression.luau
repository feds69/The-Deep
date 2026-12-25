-- Server-side XP + levels. Call Progression.Award(player, amount) from anywhere on the server.
local RS=game.ReplicatedStorage
local L=require(RS:WaitForChild("LevelConfig")) local Eco=require(RS:WaitForChild("Economy"))
local R=RS:WaitForChild("Remotes") local RankC=require(RS:WaitForChild("RankConfig"))
local P={}
local function tag(plr)
	local char=plr.Character local head=char and char:FindFirstChild("Head") if not head then return end
	local bb=head:FindFirstChild("LevelTag")
	if not bb then
		bb=Instance.new("BillboardGui") bb.Name="LevelTag" bb.Size=UDim2.fromOffset(220,26) bb.StudsOffsetWorldSpace=Vector3.new(0,2.6,0) bb.MaxDistance=80 bb.LightInfluence=0 bb.AlwaysOnTop=false
		bb.PlayerToHideFrom=plr -- your own title is in your level card; over your head it only covered signs and messages. Everybody else sees it
		local t=Instance.new("TextLabel",bb) t.Name="T" t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy) t.TextSize=15
		local s=Instance.new("UIStroke",t) s.Thickness=2 s.Color=Color3.fromRGB(8,10,20)
		bb.Parent=head
	end
	local lv=plr:GetAttribute("Level") or 1 local ti=L.titleFor(lv)
	bb.T.Text="Lv "..lv.."  ·  "..ti.name
	local cups=plr:GetAttribute("S_Trophies") or 0 local r=bb:FindFirstChild("Rank") -- people who play ranked show their rank too
	if (plr:GetAttribute("S_Ranked") or 0)>0 then
		if not r then bb.Size=UDim2.fromOffset(220,44) bb.StudsOffsetWorldSpace=Vector3.new(0,2.9,0) bb.T.Size=UDim2.new(1,0,0,24) r=bb.T:Clone() r.Name="Rank" r.TextSize=13 r.Position=UDim2.fromOffset(0,21) r.Size=UDim2.new(1,0,0,20) r.Parent=bb end
		local _,rank=RankC.rank(cups) r.Text=rank.name.." rank" r.TextColor3=rank.color
	end
	bb.T.TextColor3=plr:GetAttribute("Pass_VIP") and Color3.fromRGB(255,214,90) or ti.color
end
P.Tag=tag
function P.Init(plr,level,xp)
	level=math.clamp(tonumber(level) or 1,1,L.MaxLevel) xp=math.max(0,tonumber(xp) or 0)
	plr:SetAttribute("Level",level) plr:SetAttribute("XP",xp) plr:SetAttribute("XPNeed",L.xpFor(level))
	local ls=plr:FindFirstChild("leaderstats")
	if ls and not ls:FindFirstChild("Level") then local v=Instance.new("IntValue") v.Name="Level" v.Value=level v.Parent=ls end
	plr.CharacterAdded:Connect(function(c) c:WaitForChild("Head") task.wait(0.3) tag(plr) end)
	plr:GetAttributeChangedSignal("Pass_VIP"):Connect(function() tag(plr) end)
	if plr.Character then tag(plr) end
end
function P.Award(plr,amount)
	if not plr or not plr.Parent or not plr:GetAttribute("Level") or type(amount)~="number" or amount~=amount then return end
	amount=math.floor(amount*(plr:GetAttribute("XPMult") or 1)*(plr:GetAttribute("PotionXPMult") or 1))
	if amount<=0 then return end
	local lv=plr:GetAttribute("Level") local xp=plr:GetAttribute("XP")+amount
	local gained={}
	while lv<L.MaxLevel and xp>=L.xpFor(lv) do
		xp-=L.xpFor(lv) lv+=1
		table.insert(gained,lv)
	end
	if lv>=L.MaxLevel then xp=0 end
	plr:SetAttribute("Level",lv) plr:SetAttribute("XP",xp) plr:SetAttribute("XPNeed",L.xpFor(lv))
	local ls=plr:FindFirstChild("leaderstats") if ls and ls:FindFirstChild("Level") then ls.Level.Value=lv end
	R.XPGain:FireClient(plr,amount)
	-- every new title gets its own banner; plain level-ups collapse into the final level
	for _,newLv in ipairs(gained) do
		if L.isMilestone(newLv) then
			local reward=Eco.pearls(plr,Eco.Minutes.Title) local pe=ls and ls:FindFirstChild("Pearls") if pe then pe.Value+=reward end
			R.LevelUp:FireClient(plr,newLv,true,reward)
		end
	end
	local final=gained[#gained]
	if final and not L.isMilestone(final) then R.LevelUp:FireClient(plr,final,false,0) end
	if #gained>0 then tag(plr) end
end
return P
