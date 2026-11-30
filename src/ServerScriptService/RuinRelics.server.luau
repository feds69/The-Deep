-- RuinRelics: the Sunken Ruins (east seabed, ~78 m deep) hide 8 glowing relic chests.
-- Swim into one to open it: pearls scaled to your pick tier, XP, and a small chance of a Rare/Epic Reef Coral.
-- Each chest has its own 10-minute cooldown per player, so the ruins are worth a trip every session.
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local Progression=require(game.ServerScriptService:WaitForChild("Progression"))
local Notify=RS:WaitForChild("Notify")
local ruins=workspace:WaitForChild("World"):WaitForChild("SunkenRuins")
local rng=Random.new()
local COOLDOWN=600
local SPOTS={{300,100},{278,120},{322,82},{262,140},{340,60},{325,150},{285,165},{250,105}}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local function tier(p) local pw=p:GetAttribute("PickPower") or 1 return ({[1]=1,[2]=2,[3]=4,[5]=8,[8]=15})[pw] or 1 end
local opened={} -- opened[userId][i]=time
local folder=ruins:FindFirstChild("Relics") or Instance.new("Folder",ruins) folder.Name="Relics" folder:ClearAllChildren()
for i,s in ipairs(SPOTS) do
	local r=workspace:Raycast(Vector3.new(s[1],-20,s[2]),Vector3.new(0,-200,0),rp)
	local y=r and r.Position.Y or -78
	local m=Instance.new("Model") m.Name="Relic"..i
	local base=Instance.new("Part") base.Name="Chest" base.Size=Vector3.new(3,2,2) base.Anchored=true base.Material=Enum.Material.WoodPlanks base.Color=Color3.fromRGB(96,62,36)
	base.CFrame=CFrame.new(s[1],y+1,s[2])*CFrame.Angles(0,rng:NextNumber(0,6.28),0) base.Parent=m
	local lid=Instance.new("Part") lid.Name="Lid" lid.Size=Vector3.new(3.1,0.6,2.1) lid.Anchored=true lid.CanCollide=false lid.Material=Enum.Material.Metal lid.Color=Color3.fromRGB(200,160,80) lid.CFrame=base.CFrame*CFrame.new(0,1.3,0) lid.Parent=m
	local glow=Instance.new("Part") glow.Name="Glow" glow.Shape=Enum.PartType.Ball glow.Size=Vector3.new(1.4,1.4,1.4) glow.Anchored=true glow.CanCollide=false glow.Material=Enum.Material.Neon glow.Color=Color3.fromRGB(120,240,255) glow.CFrame=base.CFrame*CFrame.new(0,2.4,0) glow.Parent=m
	local l=Instance.new("PointLight",glow) l.Color=glow.Color l.Range=22 l.Brightness=2 l.Shadows=false
	local pe=Instance.new("ParticleEmitter",glow) pe.Texture="rbxasset://textures/particles/sparkles_main.dds" pe.Rate=6 pe.Lifetime=NumberRange.new(1.5,2.5) pe.Speed=NumberRange.new(1,2) pe.Size=NumberSequence.new(0.4,0) pe.Color=ColorSequence.new(glow.Color) pe.LightEmission=1
	m.PrimaryPart=base m.Parent=folder
	local touchBox=Instance.new("Part") touchBox.Name="Touch" touchBox.Size=Vector3.new(7,6,7) touchBox.Transparency=1 touchBox.Anchored=true touchBox.CanCollide=false touchBox.CFrame=base.CFrame*CFrame.new(0,1,0) touchBox.Parent=m
	touchBox.Touched:Connect(function(hit)
		local plr=Players:GetPlayerFromCharacter(hit.Parent) if not plr or not plr:GetAttribute("Loaded") then return end
		opened[plr.UserId]=opened[plr.UserId] or {}
		local last=opened[plr.UserId][i] or 0
		if os.time()-last<COOLDOWN then return end
		opened[plr.UserId][i]=os.time()
		local t=tier(plr) local pearls=math.floor(rng:NextInteger(40,90)*t*(plr:GetAttribute("PotionPearlMult") or 1))
		plr.leaderstats.Pearls.Value+=pearls Progression.Award(plr,30*t)
		local bonus=""
		local roll=rng:NextNumber()
		if roll<0.04 then
			local inv=plr.Inventory local v=inv:FindFirstChild("reef_epic") or Instance.new("IntValue") v.Name="reef_epic" v.Value+=1 v.Parent=inv bonus=" + an Epic Reef Coral!"
			Notify:FireAllClients("Ruin treasure!",plr.DisplayName.." pulled an Epic Reef Coral from the Sunken Ruins.")
		elseif roll<0.16 then
			local inv=plr.Inventory local v=inv:FindFirstChild("reef_rare") or Instance.new("IntValue") v.Name="reef_rare" v.Value+=1 v.Parent=inv bonus=" + a Rare Reef Coral"
		end
		plr:SetAttribute("S_Relics",(plr:GetAttribute("S_Relics") or 0)+1)
		Notify:FireClient(plr,"Relic opened",pearls.." pearls"..bonus)
	end)
end
Players.PlayerRemoving:Connect(function(p) opened[p.UserId]=nil end)
