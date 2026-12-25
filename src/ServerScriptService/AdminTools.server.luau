-- Admin tools: only these accounts can use the admin panel. Every request is checked here on the server.
local ADMINS={[211117589]=true} -- Fedor
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage local R=RS:WaitForChild("Remotes")
local S=require(RS:WaitForChild("ShopConfig"))
local function isAdmin(plr) return ADMINS[plr.UserId] or plr.UserId==game.CreatorId end
local function setup(plr) if isAdmin(plr) then plr:SetAttribute("IsAdmin",true) end end
Players.PlayerAdded:Connect(setup) for _,p in ipairs(Players:GetPlayers()) do setup(p) end

R.AdminEquip.OnServerInvoke=function(plr,id)
	if not isAdmin(plr) then return false,"Not allowed" end
	local it=type(id)=="string" and S.ById[id]
	if not it then return false,"Unknown item" end
	local owned=plr:FindFirstChild("Owned")
	if owned and not owned:FindFirstChild(id) then local b=Instance.new("BoolValue") b.Name=id b.Value=true b.Parent=owned end
	plr:SetAttribute(it.category=="Picks" and "Pick" or "Goggles",id)
	return true,it.name
end
R.AdminAction.OnServerInvoke=function(plr,action)
	if not isAdmin(plr) then return false,"Not allowed" end
	if action=="pearls" then local ls=plr:FindFirstChild("leaderstats") if ls and ls:FindFirstChild("Pearls") then local n=require(RS:WaitForChild("Economy")).pearls(plr,60) ls.Pearls.Value+=n return true,"+"..require(RS:WaitForChild("PearlIcon")).fmt(n).." pearls" end
	elseif action=="air" then plr:SetAttribute("Breath",plr:GetAttribute("MaxBreath") or 40) local h=plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") if h then h.Health=h.MaxHealth end return true,"Air and health refilled" end
	if action=="dayready" then local G=require(RS:WaitForChild("GoalConfig")) plr:SetAttribute("S_Day",G.today()) plr:SetAttribute("S_DayT",G.DaySeconds) return true,"Today's 15 minutes are done" end
	if action=="page1" then -- test: fill the Book with all 20 Page-1 corals, then run the Page-complete moment
		local Cat=require(RS:WaitForChild("CoralCatalog"))
		local book=plr:FindFirstChild("Book") if not book then return false,"No Book yet" end
		for _,sp in ipairs(Cat.Book) do if not book:FindFirstChild(sp.id) then local b=Instance.new("BoolValue") b.Name=sp.id b.Value=true b.Parent=book end end
		plr:SetAttribute("BookCount",(Cat.stamps(plr)))
		plr:SetAttribute("Page1Done",nil)
		game.ServerStorage.CheckPage1:Fire(plr)
		return true,"Page 1 completed"
	end
	if action=="airlift" then plr:SetAttribute("TestAirLift",(plr:GetAttribute("TestAirLift") or 0)+1) local h=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") return true,(h and h.Position.Y<-2) and "Air Lift used" or "Air Lift: go underwater first" end
	if action=="tutorial" then game.ServerStorage.RestartTutorial:Fire(plr) return true,"Tutorial restarted" end
	if action=="nighttide" then workspace:SetAttribute("ForceNightTide",true) return true,"Night Tide started" end
	if action=="golden" or action=="golden_solo" then
		game.ServerStorage.GoldenTrigger:Fire(action=="golden_solo" and "solo" or nil)
		return true,"Golden Coral spawned"
	end
	if action=="battle" then
		if workspace:GetAttribute("BattleActive") or workspace:GetAttribute("GoldenActive") then return false,"Something is running already" end
		game.ServerStorage.BattleTrigger:Fire()
		return true,"Battle: everybody is asked now"
	end
	if action=="trophies" then
		local t=(plr:GetAttribute("S_Trophies") or 0)+100 plr:SetAttribute("S_Trophies",t) plr:SetAttribute("S_TrophyBest",math.max(t,plr:GetAttribute("S_TrophyBest") or 0))
		return true,"You have "..t.." trophies"
	end
	local DIST={rush=1,materials=1,craftall=1,brewall=1,spinreset=1,breedready=1,resetcraft=1}
	if DIST[action] then return game.ServerStorage.AdminDistrict:Invoke(plr,action) end
	local TP={reef2=workspace:FindFirstChild("Reef2Spawn",true),ruins=workspace:FindFirstChild("Relics",true),island=workspace:FindFirstChild("SpawnLocation",true)}
	if action=="reef2" or action=="ruins" or action=="island" then
		local t=TP[action] local c=plr.Character if not t or not c then return false,"Not built yet" end
		local cf=t:IsA("Model") and t:GetPivot() or (t:IsA("Folder") and t:GetChildren()[1]:GetPivot()) or t.CFrame
		c:PivotTo(cf*CFrame.new(0,6,0)) return true,"Teleported"
	end
	if action=="ferryunlock" then
		local L=require(RS:WaitForChild("LevelConfig")) local Progression=require(game.ServerScriptService:WaitForChild("Progression"))
		plr:SetAttribute("Page1Done",true) local need=0 for l=(plr:GetAttribute("Level") or 1),24 do need+=L.xpFor(l) end if need>0 then Progression.Award(plr,need) end
		return true,"Reef II requirements met"
	end
	return false,"Unknown action"
end
