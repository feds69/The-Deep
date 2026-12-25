-- GoalConfig: the lifetime goals and the daily 15 minutes. The server (Goals) and the window (GoalsUI) both read this.
-- Each goal has steps. Finish a step, claim it, and the next one appears. Rewards are minutes of income (see Economy).
local G = {}
G.Minutes = {2, 3, 5, 8, 12} -- reward for step 1, 2, 3...
G.DaySeconds = 15 * 60

function G.wins(p) return (p:GetAttribute("S_ArenaWins") or 0) + (p:GetAttribute("S_BattleWins") or 0) + (p:GetAttribute("S_RushWins") or 0) end -- Golden Coral, Battle and Coral Rush
local function attr(key) return function(p) return p:GetAttribute(key) or 0 end end
local FREE = {coral = true, basic = true, pouch = true}
G.List = {
	{id = "mine",  name = "Reef Breaker",   text = "Mine %s corals", one = "Mine 1 coral",                 at = {10, 50, 200, 750, 2500}, value = attr("S_Mined")},
	{id = "earn",  name = "Pearl Maker",    text = "Earn %s pearls from selling",     at = {5000, 100000, 3000000, 40000000, 250000000}, value = attr("S_Earned")},
	{id = "deep",  name = "Going Down",     text = "Dive to %s metres",               at = {30, 60, 120, 190, 240}, value = attr("S_Deepest")},
	{id = "book",  name = "Coral Expert",   text = "Stamp %s corals in the Book", one = "Stamp 1 coral in the Book",     at = {1, 4, 10, 16, 20}, value = attr("BookCount")},
	{id = "gear",  name = "Well Equipped",  text = "Own %s pieces of gear from the shop", one = "Buy your first piece of gear",    at = {1, 3, 6, 9, 12},
		value = function(p) local o, n = p:FindFirstChild("Owned"), 0 for _, b in o and o:GetChildren() or {} do if not FREE[b.Name] then n += 1 end end return n end},
	{id = "level", name = "Up the Ranks",   text = "Reach level %s",                  at = {5, 10, 20, 35, 50}, value = function(p) return p:GetAttribute("Level") or 1 end},
	{id = "days",  name = "Regular",        text = "Finish the daily 15 minutes on %s days", one = "Finish the daily 15 minutes once", at = {1, 3, 7, 14, 30}, value = attr("S_Days")},
	{id = "relic", name = "Relic Hunter",   text = "Open %s chests in the Sunken Ruins", one = "Open 1 chest in the Sunken Ruins", at = {1, 8, 25, 60}, value = attr("S_Relics")},
	{id = "hybrid", name = "Master Breeder", text = "Stamp %s hybrids in the Book", one = "Stamp 1 hybrid in the Book",   at = {1, 5, 12, 20, 30}, value = attr("BookHybrids")},
	{id = "pet",   name = "Creature Keeper", text = "Wake up %s coral pets", one = "Wake up 1 coral pet",         at = {1, 4, 8, 14, 20}, value = function(p) return select(2, string.gsub(p:GetAttribute("S_Pets") or "", "[^,]+", "")) end},
	{id = "breed", name = "Coral Breeder",  text = "Breed %s corals", one = "Breed 1 coral",                 at = {1, 5, 15, 40}, value = attr("S_Bred")},
	{id = "win",   name = "Champion",       text = "Win %s battles", one = "Win 1 battle",                  at = {1, 5, 15, 40}, value = function(p) return G.wins(p) end},
}
G.ById = {}
for _, g in G.List do G.ById[g.id] = g end

function G.step(p, g) return (p:GetAttribute("S_Goal_" .. g.id) or 0) + 1 end -- the step being worked on
-- target, value, step, state ("ready" to claim, "working", or "done" when every step is claimed)
function G.state(p, g)
	local s = G.step(p, g)
	local target, v = g.at[s], g.value(p)
	if not target then return g.at[#g.at], v, #g.at, "done" end
	return target, v, s, v >= target and "ready" or "working"
end
-- days are counted in UTC, on the server's clock
function G.today() return math.floor(workspace:GetServerTimeNow() / 86400) end
function G.day(p) -- seconds played today, days in a row, claimed today?
	local t = G.today()
	local last = p:GetAttribute("S_DayDone") or 0
	return p:GetAttribute("S_Day") == t and p:GetAttribute("S_DayT") or 0, last >= t - 1 and p:GetAttribute("S_Streak") or 0, last == t
end
function G.dayMinutes(E, streak) return math.min(E.Minutes.Streak + (streak - 1) * E.Minutes.StreakStep, E.Minutes.StreakMax) end
return G
