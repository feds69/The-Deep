-- RankConfig: ranked battles, for the server (Ranked) and the screen (RankedUI, HUDReef).
local C3 = Color3.fromRGB
local R = {
	Level = 10,            -- opens at this level
	Min = 2, Max = 6,      -- divers in one match
	Gather = 12,           -- seconds to wait for more once there are enough
	Time = 90, Target = 5, -- 90 seconds, or until somebody has 5 knock-outs
}
-- trophies you need for each rank. You can never drop out of a rank you have reached
R.Ranks = {
	{id = "driftwood", name = "Driftwood", at = 0, color = C3(222, 176, 126)},
	{id = "reef", name = "Reef", at = 200, color = C3(255, 128, 120)},
	{id = "pearl", name = "Pearl", at = 500, color = C3(246, 206, 236)},
	{id = "abyss", name = "Abyss", at = 1000, color = C3(152, 130, 255)},
	{id = "leviathan", name = "Leviathan", at = 1800, color = C3(78, 228, 208)},
}
function R.rank(trophies) -- number of the rank, the rank, the next one (or nil)
	local n = 1
	for i, r in R.Ranks do if trophies >= r.at then n = i end end
	return n, R.Ranks[n], R.Ranks[n + 1]
end
local GAIN = {[2] = {30, -12}, [3] = {32, 6, -12}, [4] = {34, 14, -2, -14}, [5] = {36, 18, 6, -8, -14}, [6] = {38, 20, 10, -2, -10, -15}}
function R.gain(place, n) return GAIN[math.clamp(n, 2, 6)][place] or -15 end

-- the reward road. Everything grows with the player: minutes of income, corals of their own rarity (own) or one higher (high), minutes of a potion.
-- It counts your best trophies ever, so a lost match never closes a reward again
R.Road = {
	{at = 30, minutes = 3},
	{at = 100, own = 4},
	{at = 200, minutes = 8, high = 1, rank = 2},
	{at = 300, tonic = 15},
	{at = 400, minutes = 8},
	{at = 500, minutes = 12, high = 2, rank = 3},
	{at = 650, draught = 20},
	{at = 800, own = 8},
	{at = 1000, minutes = 18, high = 3, rank = 4},
	{at = 1200, tonic = 25},
	{at = 1400, minutes = 18},
	{at = 1600, high = 3},
	{at = 1800, minutes = 30, high = 5, rank = 5},
}
return R
