-- BattleConfig: the Battle, for the server (Battle) and the screen (BattleUI, EventUI).
-- The game fills the pot. Players never put in their own coral.
local B = {}
B.Lobby = 30 -- seconds to say yes
B.Games = {
	{mode = "rush", name = "Coral Rush", how = "Grab the glowing corals. The most corals wins.", solo = "Grab as many glowing corals as you can.", time = 45, medals = {5, 10, 16}},
	{mode = "kos", name = "Harpoon Hunt", how = "Knock out the other divers. You come back after 3 seconds.", solo = "Hit the flying fish with your harpoon.", time = 70, medals = {3, 7, 12}},
	{mode = "teams", name = "Reef Defence", how = "Two teams. Smash the other team's coral and save your own.", solo = "Smash the coral at the far end as fast as you can.", time = 80, medals = {1, 30, 45}}, -- alone: seconds left on the clock
}
B.Points = {10, 7, 5, 4, 3, 2, 1} -- for your place in a game
B.Team = {win = 10, draw = 7, lose = 5, best = 2} -- best: for the diver who did the most in a team of two or more

-- what every diver who joins adds to the pot. Everybody sees and gets the pot in their own rarity
B.Own, B.Minutes = 4, 3
function B.high(n) return math.max(1, n // 2) end -- corals of one rarity higher
local WEIGHT = {6, 4, 3}
function B.share(place, n)
	local sum = 0
	for i = 1, n do sum += WEIGHT[i] or 1.5 end
	return (WEIGHT[place] or 1.5) / sum
end
-- alone: 40% of the pot for playing, the rest for medals (up to 3 in every game)
function B.soloShare(medals) return 0.4 + 0.6 * math.clamp(medals / 9, 0, 1) end
function B.medals(game, v)
	local m = 0
	for _, at in B.Games[game].medals do if v >= at then m += 1 end end
	return m
end
-- cuts n corals into whole numbers that follow the shares
function B.split(n, shares)
	local got, rest, left = {}, {}, n
	for i, s in shares do got[i] = math.floor(n * s) left -= got[i] rest[i] = {i, n * s - got[i]} end
	table.sort(rest, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
	for k = 1, left do got[rest[(k - 1) % #rest + 1][1]] += 1 end
	return got
end
return B
