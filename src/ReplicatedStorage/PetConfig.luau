-- PetConfig: coral pets. A Life Potion wakes a coral up: a sea creature carries it from then on and helps its owner.
-- Every coral of page 1 of the Book can become one pet, so a pet's id is the id of its coral. Server: Pets. Models: PetKit. On screen: PetFollow and the Bag.
local RS = game:GetService("ReplicatedStorage")
local Cat = require(RS:WaitForChild("CoralCatalog"))
local P = {}
local ORDER = {Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5}
-- creature by the name of its coral. gives: how much for Common, Uncommon, Rare, Epic, Legendary
P.Kinds = {
	["Reef Coral"] = {id = "crab", name = "Reef Crab", gives = {4, 7, 10, 14, 20}, attr = "PetPearl", text = "+%d%% pearls from selling"},
	["Pebble Brick"] = {id = "turtle", name = "Pebble Turtle", gives = {3, 6, 10, 15, 25}, attr = "PetBag", text = "+%d bag space"},
	["Sand Bubble"] = {id = "slug", name = "Bubble Slug", gives = {5, 10, 15, 25, 40}, attr = "PetAir", text = "+%d seconds of air"},
	["Puffball Tubes"] = {id = "octopus", name = "Puffball Octopus", gives = {5, 10, 15, 25, 40}, attr = "PetXP", text = "+%d%% XP"},
}
P.Slots = {1, 15, 30} -- the level at which you can take a first, second and third pet along
P.List, P.ById = {}, {}
for _, sp in Cat.Book do
	local k = sp.page == 1 and P.Kinds[sp.name]
	if k then
		local n = k.gives[ORDER[sp.rarity]]
		local e = {id = sp.id, kind = k.id, name = k.name, rarity = sp.rarity, order = ORDER[sp.rarity], attr = k.attr, n = n, text = k.text:format(n), species = sp}
		P.List[#P.List + 1], P.ById[sp.id] = e, e
	end
end
function P.slots(level) local n = 0 for _, l in P.Slots do if level >= l then n += 1 end end return n end
-- the lists are saved as text: "id,id,id"
function P.split(s) local t = {} for id in string.gmatch(type(s) == "string" and s or "", "[^,]+") do if P.ById[id] then t[#t + 1] = id end end return t end
return P
