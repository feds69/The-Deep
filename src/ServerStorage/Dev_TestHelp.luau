-- Dev tool, only for test runs in Studio: require(ServerStorage.Dev_TestHelp)() on the Play server gives the client a TestHelp remote.
return function()
	local R, SS = game.ReplicatedStorage, game.ServerStorage
	for _, n in {"Dev_GuiDump", "Dev_LoadingTest", "Dev_PromptTest"} do local m = SS:FindFirstChild(n) if m and not R:FindFirstChild(n) then m:Clone().Parent = R end end
	local f = R:FindFirstChild("TestHelp") or Instance.new("RemoteFunction")
	f.Name = "TestHelp"
	f.Parent = R
	local function flag(parent, a) if not parent:FindFirstChild(a) then local v = Instance.new("BoolValue") v.Name = a v.Value = true v.Parent = parent end end
	f.OnServerInvoke = function(p, what, a, b)
		local c = p.Character
		if what == "goto" then c:PivotTo(typeof(a) == "CFrame" and a or CFrame.new(a)) task.wait(0.3)
		elseif what == "give" then local v = p.Inventory:FindFirstChild(a) or Instance.new("IntValue") v.Name = a v.Value = b v.Parent = p.Inventory
		elseif what == "own" then flag(p.Owned, a)
		elseif what == "book" then flag(p.Book, a) p:SetAttribute("BookCount", #p.Book:GetChildren())
		elseif what == "pearls" then p.leaderstats.Pearls.Value = a
		elseif what == "attr" then p:SetAttribute(a, b)
		elseif what == "wattr" then workspace:SetAttribute(a, b)
		elseif what == "fire" then R.Remotes[a]:FireClient(p, table.unpack(b))
		elseif what == "solo" then SS.GoldenTrigger:Fire("solo")
		elseif what == "hp" then c.Humanoid.Health = a
		elseif what == "expert" then -- page 1 full, some hybrids and pets, ranked
			local Cat = require(R.CoralCatalog)
			for _, s in Cat.Book do flag(p.Book, s.id) end
			for i, s in Cat.Hybrids do if a == true or i % 4 == 1 then flag(p.Book, s.id) end end
			p:SetAttribute("Page1Done", true) local x, y = Cat.stamps(p) p:SetAttribute("BookCount", x) p:SetAttribute("BookHybrids", y)
			for k, v in {Level = 31, S_Trophies = 340, S_TrophyBest = 415, S_Ranked = 12, S_RoadGot = 2, S_Life = 2, S_Pets = "reef_rare,pebble_brain,starlit_crown,wisp_tubes", S_PetsOn = "reef_rare,pebble_brain,starlit_crown", TutorialDone = true} do p:SetAttribute(k, v) end
			for id, n in {reef_common = 14, pebble_brain = 4, sand_finger = 3, puffball_tubes = 2, reef_uncommon = 6, mint_bubble = 2, plum_feather = 2, reef_rare = 2, hy_foampipes_common = 1} do local v = p.Inventory:FindFirstChild(id) or Instance.new("IntValue") v.Name = id v.Value = n v.Parent = p.Inventory end
		elseif what == "player" then -- somebody who has played for a while
			for _, x in {"shell", "clear", "net"} do flag(p.Owned, x) end
			for _, x in {"reef_common", "sand_finger", "pebble_brain", "mint_bubble"} do flag(p.Book, x) end
			for k, n in {reef_common = 12, reef_uncommon = 5, tidepipe_organ = 9, puffball_tubes = 3} do local v = p.Inventory:FindFirstChild(k) or Instance.new("IntValue") v.Name = k v.Value = n v.Parent = p.Inventory end
			for k, x in {TutorialDone = true, S_Mined = 63, S_Earned = 112000, S_Deepest = 74, S_DayT = 560, S_Streak = 3, S_Goal_book = 1, S_Goal_mine = 1, Pick = "shell", Goggles = "clear", S_Relics = 3, BookCount = 4, S_DayDone = require(R.GoalConfig).today() - 1} do p:SetAttribute(k, x) end
			p:SetAttribute("TutorialStep", nil)
			p.leaderstats.Pearls.Value = 48250
		end
		return true
	end
	return "ready"
end
