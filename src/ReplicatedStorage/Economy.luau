-- Economy: rewards and costs that should grow with the player are measured in minutes of mining with their own pick.
-- Change the numbers here and the whole game follows: events, titles, the wheel, relics, potions, crafting and goals.
local E = {}
-- pearls that one minute of mining earns with the Coral, Shell, Pearl, Abyss and Song Pick (or better)
-- (25 Dec: checked against hits, swim speed, air and the walk to the shop, for an average player)
E.PerMin = {2500, 11500, 157500, 1820000, 5000000}
E.Minutes = {
	Title = 4,                                        -- a new diver title (every 10 levels)
	WheelPearls = 3, WheelBig = 10, WheelJackpot = 25, -- daily wheel
	RushWin = 1.5, RushPlay = 0.4, RushEach = 0.04,    -- Coral Rush: 1 minute of play, so it never beats winning by much
	Relic = 0.6,                                       -- one chest in the Sunken Ruins, every 10 minutes
	Tonic = 3, Draught = 1.5, DeepLung = 1, Life = 6,  -- what a potion costs to brew
	Streak = 3, StreakStep = 1, StreakMax = 9,         -- 15 minutes of play in a day: 3 minutes, +1 for every day in a row
}
E.XP = {1, 2, 4, 8, 15} -- XP prizes use a gentler scale
E.ReefCoral = {"reef_common", "reef_uncommon", "reef_rare", "reef_epic", "reef_legendary"}

function E.tier(plr)
	local p = plr:GetAttribute("PickPower") or 1
	return p >= 500 and 5 or p >= 250 and 4 or p >= 100 and 3 or p >= 10 and 2 or 1
end
-- keeps two leading digits, so amounts are easy to read
function E.nice(n)
	if n < 100 then return math.max(5, math.floor(n / 5 + 0.5) * 5) end
	local k = 10 ^ (math.floor(math.log10(n)) - 1)
	return math.floor(n / k + 0.5) * k
end
function E.pearls(plr, minutes) return E.nice(E.PerMin[E.tier(plr)] * minutes) end
function E.xp(plr, base) return base * E.XP[E.tier(plr)] end
-- the Reef Coral of the player's own rarity, or one rarity higher
function E.coral(plr, above) return E.ReefCoral[math.min(E.tier(plr) + (above and 1 or 0), 5)] end
return E
