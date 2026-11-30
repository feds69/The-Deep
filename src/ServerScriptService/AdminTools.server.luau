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
	if action=="pearls" then local ls=plr:FindFirstChild("leaderstats") if ls and ls:FindFirstChild("Pearls") then ls.Pearls.Value+=10000 return true,"+10,000 pearls" end
	elseif action=="air" then plr:SetAttribute("Breath",plr:GetAttribute("MaxBreath") or 40) local h=plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") if h then h.Health=h.MaxHealth end return true,"Air and health refilled" end
	if action=="page1" then -- test: fill the Book with all 20 Page-1 corals, then run the Page-complete moment
		local Cat=require(RS:WaitForChild("CoralCatalog"))
		local book=plr:FindFirstChild("Book") if not book then return false,"No Book yet" end
		for _,sp in ipairs(Cat.Book) do if not book:FindFirstChild(sp.id) then local b=Instance.new("BoolValue") b.Name=sp.id b.Value=true b.Parent=book end end
		plr:SetAttribute("BookCount",#book:GetChildren())
		plr:SetAttribute("Page1Done",nil)
		game.ServerStorage.CheckPage1:Fire(plr)
		return true,"Page 1 completed"
	end
	if action=="tutorial" then game.ServerStorage.RestartTutorial:Fire(plr) return true,"Tutorial restarted" end
	if action=="nighttide" then workspace:SetAttribute("ForceNightTide",true) return true,"Night Tide started" end
	if action=="golden" or action=="golden_solo" then
		game.ServerStorage.GoldenTrigger:Fire(action=="golden_solo" and "solo" or nil)
		return true,"Golden Coral spawned"
	end
	return false,"Unknown action"
end
