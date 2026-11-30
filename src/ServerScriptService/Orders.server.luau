-- Orders: Dave-the-Diver style customer orders. Islanders ask for specific corals; deliver them for pearls + XP.
-- Each player always has 3 orders + 1 Daily order (streak bonus). Saved as JSON in S_Orders (CoralMining saves every S_ attribute).
local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local RS=game.ReplicatedStorage
local Cat=require(RS:WaitForChild("CoralCatalog"))
local Progression=require(game.ServerScriptService:WaitForChild("Progression"))
local R=RS:WaitForChild("Remotes")
local Notify=RS:WaitForChild("Notify")
local Fn=R:FindFirstChild("Orders") or Instance.new("RemoteFunction") Fn.Name="Orders" Fn.Parent=R

local CUSTOMERS={
	{name="Finn",line="My stall's empty! Bring me"},
	{name="Leilani",line="For my gear workshop I need"},
	{name="Old Marla",line="My soup needs"},
	{name="Captain Bo",line="The ship's figurehead wants"},
	{name="Pip the Kid",line="Can you find me"},
	{name="Madame Coral",line="My collection is missing"},
}
local MAX=3
local rng=Random.new()
local function now() return os.time() end
local function load(plr) local ok,t=pcall(function() return HttpService:JSONDecode(plr:GetAttribute("S_Orders") or "") end) return ok and type(t)=="table" and t or {list={},daily=nil} end
local function store(plr,t) plr:SetAttribute("S_Orders",HttpService:JSONEncode(t)) end
local function count(plr,id) local v=plr.Inventory:FindFirstChild(id) return v and v.Value or 0 end

-- corals this player can actually mine right now (pick power), weighted toward ones they haven't charted
local function pool(plr,includeBook)
	local pow=plr:GetAttribute("PickPower") or 1 local out={}
	for _,sp in ipairs(Cat.Species) do
		if sp.minPower<=pow and sp.rarity~="Golden" and (sp.book~=false or not includeBook) then table.insert(out,sp) end
	end
	return out
end
local function makeOrder(plr,daily)
	local list=pool(plr,false)
	local sp=list[rng:NextInteger(1,#list)]
	local plain=sp.book==false
	local qty=plain and rng:NextInteger(6,14) or (Cat.Rarities[sp.rarity].order<=2 and rng:NextInteger(1,3) or 1)
	if daily then qty=math.max(qty,plain and 20 or 2) end
	local value=(sp.value or Cat.Rarities[sp.rarity].value)
	local c=CUSTOMERS[rng:NextInteger(1,#CUSTOMERS)]
	return {id=HttpService:GenerateGUID(false):sub(1,8),who=c.name,line=c.line,coral=sp.id,name=sp.name,rarity=sp.rarity,qty=qty,
		pearls=math.floor(value*qty*(daily and 4 or 2.5)+20),xp=math.floor((Cat.Rarities[sp.rarity].xpBreak or 12)*qty*(daily and 3 or 1.5)),daily=daily or nil}
end
local function refill(plr,t)
	t.list=t.list or {}
	while #t.list<MAX do table.insert(t.list,makeOrder(plr,false)) end
	local today=math.floor(now()/86400)
	if not t.daily or t.dailyDay~=today then
		if t.dailyDay and t.dailyDay<today-1 then t.streak=0 end -- missed a day
		t.daily=makeOrder(plr,true) t.dailyDay=today t.dailyDone=false
	end
	return t
end
local function snapshot(plr)
	local t=refill(plr,load(plr)) store(plr,t)
	local out={list={},streak=t.streak or 0,rerollIn=math.max(0,(t.rerollAt or 0)-now())}
	for _,o in ipairs(t.list) do local c=table.clone(o) c.have=count(plr,o.coral) table.insert(out.list,c) end
	if t.daily then local c=table.clone(t.daily) c.have=count(plr,t.daily.coral) c.done=t.dailyDone out.daily=c end
	return out
end

Players.PlayerAdded:Connect(function(plr)
	repeat task.wait(0.5) until not plr.Parent or plr:GetAttribute("Loaded")
	if plr.Parent then snapshot(plr) end
end)

Fn.OnServerInvoke=function(plr,action,id)
	if not plr:GetAttribute("Loaded") then return false,"Loading" end
	if action=="get" then return true,snapshot(plr) end
	local t=refill(plr,load(plr))
	if action=="deliver" then
		local char=plr.Character local h=char and char:FindFirstChild("HumanoidRootPart")
		if not h or h.Position.Y<-3 then return false,"Deliver orders on the island" end
		local o,idx,isDaily
		if t.daily and t.daily.id==id then o=t.daily isDaily=true else for i,x in ipairs(t.list) do if x.id==id then o,idx=x,i end end end
		if not o then return false,"Order not found" end
		if isDaily and t.dailyDone then return false,"Already done today" end
		if count(plr,o.coral)<o.qty then return false,"You need "..o.qty.." "..o.name end
		local v=plr.Inventory:FindFirstChild(o.coral) v.Value-=o.qty
		plr:SetAttribute("BagCount",math.max(0,(plr:GetAttribute("BagCount") or 0)-o.qty))
		local pearls=o.pearls
		if isDaily then t.streak=(t.streak or 0)+1 t.dailyDone=true pearls=math.floor(pearls*(1+math.min(t.streak,7)*0.15)) end
		pearls=math.floor(pearls*(plr:GetAttribute("PotionPearlMult") or 1))
		plr.leaderstats.Pearls.Value+=pearls
		Progression.Award(plr,o.xp)
		plr:SetAttribute("S_OrdersDone",(plr:GetAttribute("S_OrdersDone") or 0)+1)
		if idx then table.remove(t.list,idx) end
		refill(plr,t) store(plr,t)
		if isDaily then Notify:FireAllClients("Daily order done!",plr.DisplayName.." is on a "..t.streak.."-day streak.") end
		return true,{pearls=pearls,xp=o.xp,who=o.who,streak=isDaily and t.streak or nil}
	elseif action=="reroll" then
		if (t.rerollAt or 0)>now() then return false,"Free reroll in "..math.ceil(((t.rerollAt)-now())/60).." min" end
		for i,x in ipairs(t.list) do if x.id==id then t.list[i]=makeOrder(plr,false) end end
		t.rerollAt=now()+600 store(plr,t)
		return true
	end
	return false,"Unknown"
end
