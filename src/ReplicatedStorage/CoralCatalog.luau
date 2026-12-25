-- CoralCatalog: every coral species in The Deep.
-- Page 1 ("The First Reef") = 20 species, page II = 30 hybrids that only come from breeding. Values follow the vault note "Reef 1 Balance".
-- minPower: pick power needed to damage it at all. hp: hits needed = ceil(hp / pickPower).
local C = {}
local C3 = Color3.fromRGB

C.Rarities = {
	-- Plain = bland filler coral: most of every zone, sells for pearls, not in the Book
	Plain     = {order = 0, value = 3,   color = C3(196, 200, 206), glow = C3(210, 214, 220), xpHit = 1, xpBreak = 12, respawn = 40, scale = 1.15},
	Common    = {order = 1, value = 800,   color = C3(236, 228, 210), glow = C3(255, 244, 222), xpHit = 1, xpBreak = 12, respawn = 45, scale = 0.9},
	Uncommon  = {order = 2, value = 5000,   color = C3(96, 214, 170),  glow = C3(120, 255, 200), xpHit = 2, xpBreak = 30, respawn = 60, scale = 1.0},
	Rare      = {order = 3, value = 75000,  color = C3(82, 160, 255),  glow = C3(110, 190, 255), xpHit = 4, xpBreak = 60, respawn = 90, scale = 1.1},
	Epic      = {order = 4, value = 1150000,  color = C3(176, 110, 255), glow = C3(200, 140, 255), xpHit = 8, xpBreak = 120, respawn = 130, scale = 1.25},
	Legendary = {order = 5, value = 5000000, color = C3(255, 186, 84),  glow = C3(255, 206, 120), xpHit = 14, xpBreak = 250, respawn = 200, scale = 1.45},
	Golden    = {order = 6, value = 0,   color = C3(255, 206, 60),  glow = C3(255, 230, 130), xpHit = 10, xpBreak = 200, respawn = 300, scale = 1.3},
}
C.RarityOrder = {"Plain", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Golden"}

-- chance that a coral in a zone is one of the special Book species instead of plain coral
C.SpeciesChance = {Shallows = 0.15, Twilight = 0.15, Trench = 0.15, GlowCaves = 0.15, Bottom = 0.5, Reef2 = 0.3}

-- zone index (1-4) also maps to the old shard tiers until the bag rework (Build Plan step 3)
C.Zones = {
	{id = "Shallows",  name = "The Shallows",   minDepth = 0,   maxDepth = 40},
	{id = "Twilight",  name = "Twilight Walls", minDepth = 40,  maxDepth = 100},
	{id = "Trench",    name = "Deep Trench",    minDepth = 100, maxDepth = 180},
	{id = "GlowCaves", name = "Glow Caves",     minDepth = 180, maxDepth = 238},
	{id = "Bottom",    name = "The Bottom",     minDepth = 238, maxDepth = 280}, -- the pit under The Song
}

-- shape = CoralKit3 builder, pal = CoralKit3 palette (placeholder art until the art pass)
C.Species = {
	-- Book order = rarity order. Each rarity: Reef Coral (spawns at ANY depth) + 3 named corals.
	-- minPower follows rarity: Common 1 (Coral Pick), Uncommon 10 (Shell), Rare 100 (Pearl), Epic 250 (Abyss), Legendary 500 (Song). Trident 1000.
	-- COMMON
	{id = "reef_common",    name = "Reef Coral",       rarity = "Common",    zone = "Shallows",       minPower = 1, hp = 5,  shape = "staghorn", rpal = "Common",    hint = "The everyday coral of the Shallows.", fact = "Every reef starts with this one."},
	{id = "pebble_brain",   name = "Pebble Brick",     rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 5,  shape = "bubble",   pal = "peach", hint = "Sits on the sand in the Shallows.", fact = "Grooved like a tiny brain. Nobody has caught it thinking yet."},
	{id = "sand_finger",    name = "Sand Bubble",      rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 5,  shape = "pillar",   pal = "sun",   hint = "Bubbles up out of the shallow sand.", fact = "Grows a finger's length a year. Patient stuff."},
	{id = "puffball_tubes", name = "Puffball Tubes",   rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 5,  shape = "tubes",    pal = "rose",  hint = "Clusters near the shallow rocks.", fact = "Each tube puffs out a little cloud when you tap it."},
	-- UNCOMMON
	{id = "reef_uncommon",  name = "Reef Coral",       rarity = "Uncommon",  zone = "Twilight",       minPower = 10, hp = 100, shape = "staghorn", rpal = "Uncommon",  hint = "A green Reef Coral from the Twilight Walls.", fact = "Same coral, better water. Nobody agrees what 'better' means."},
	{id = "pink_lace",      name = "Puffball Tubes",        rarity = "Uncommon",  zone = "Twilight",  minPower = 10, hp = 100, shape = "staghorn", pal = "rose",  hint = "A green Puffball on the Shallows drop-off. Too tough for a Coral Pick.", fact = "So thin you can see the sun through it."},
	{id = "butter_staghorn",name = "Pebble Brick",  rarity = "Uncommon",  zone = "Twilight",  minPower = 10, hp = 100, shape = "staghorn", pal = "sun",   hint = "A green Pebble Brick on the Twilight walls.", fact = "Smells faintly of toast. Nobody knows why."},
	{id = "mint_bubble",    name = "Sand Bubble",      rarity = "Uncommon",  zone = "Twilight",  minPower = 10, hp = 100, shape = "bubble",   pal = "mint",  hint = "A green Sand Bubble on Twilight ledges.", fact = "Each bubble holds a breath of old seawater."},
	-- RARE
	{id = "reef_rare",      name = "Reef Coral",       rarity = "Rare",      zone = "Trench",       minPower = 100, hp = 1500, shape = "staghorn", rpal = "Rare",      hint = "A blue Reef Coral hiding in the Twilight caves.", fact = "Its blue skeleton stays blue even after the coral is gone.", condition = "cave"},
	{id = "plum_feather",   name = "Pebble Brick",     rarity = "Rare",      zone = "Trench",  minPower = 100, hp = 1500, shape = "fan",      pal = "plum",  hint = "A blue Pebble Brick in the Deep Trench.", fact = "Feels like a feather, cuts like a shell."},
	{id = "ember_fan",      name = "Sand Bubble",        rarity = "Rare",      zone = "Trench",  minPower = 100, hp = 1500, shape = "fan",      pal = "mag",   hint = "A blue Sand Bubble. Only glows during the Night Tide, in the Deep Trench.", fact = "Old divers read their maps by its light.", condition = "night"},
	{id = "tidepipe_organ", name = "Puffball Tubes",   rarity = "Rare",      zone = "Trench",    minPower = 100, hp = 1500, shape = "tubes",    pal = "sky",   hint = "A blue Puffball humming in the Trench current.", fact = "The current plays it like pipes. Some say it's part of The Song."},
	-- EPIC
	{id = "reef_epic",      name = "Reef Coral",       rarity = "Epic",      zone = "GlowCaves",       minPower = 250, hp = 4250, shape = "staghorn", rpal = "Epic",      hint = "A violet Reef Coral deep in the Glow Caves.", fact = "Glows on its own. No one taught it that."},
	{id = "velvet_crown",   name = "Pebble Brick",     rarity = "Epic",      zone = "GlowCaves",    minPower = 250, hp = 4250, shape = "anemone",  pal = "glowp", hint = "A violet Pebble Brick in the Glow Caves.", fact = "Soft as velvet. The shark seems to guard it."},
	{id = "glowvein_lattice",name = "Sand Bubble",rarity = "Epic",      zone = "GlowCaves", minPower = 250, hp = 4250, shape = "crystal",  pal = "glowv", hint = "A violet Sand Bubble lighting up the Glow Caves.", fact = "Its veins pulse slowly, like a heartbeat.", condition = "cave"},
	{id = "wisp_tubes",     name = "Puffball Tubes",       rarity = "Epic",      zone = "GlowCaves", minPower = 250, hp = 4250, shape = "tubes",    pal = "glowc", hint = "A violet Puffball drifting in the deepest caves.", fact = "Lets out tiny lights that wander off and never come back."},
	-- LEGENDARY
	{id = "reef_legendary", name = "Reef Coral",       rarity = "Legendary", zone = "Bottom",       minPower = 500, hp = 10000, shape = "staghorn", rpal = "Legendary", hint = "A golden Reef Coral from the very Bottom.", fact = "The first coral The Song ever touched."},
	{id = "abyss_bloom",    name = "Pebble Brick",      rarity = "Legendary", zone = "Bottom",    minPower = 500, hp = 10000, shape = "anemone",  pal = "glowp", hint = "A golden Pebble Brick at the bottom of everything.", fact = "Opens only when someone finally reaches it."},
	{id = "starlit_crown",  name = "Sand Bubble",    rarity = "Legendary", zone = "Bottom",    minPower = 500, hp = 10000, shape = "crystal",  pal = "glowv", hint = "A golden Sand Bubble at the very Bottom.", fact = "Has more points of light than there are stars you can see from the island."},
	{id = "kraken_spire",  name = "Puffball Tubes",     rarity = "Legendary",zone = "Bottom",   minPower = 500, hp = 10000, shape = "pillar",   pal = "glowp", hint = "A golden Puffball at the very Bottom.", fact = "The marks around it are too big for any fish."},
	-- PLAIN CORAL (not in the Book). Muted colours, several shape variants each.
	{id = "plain_shallows", name = "Shallow Coral",  rarity = "Plain", zone = "Shallows",  minPower = 1, hp = 5,  value = 3,   xpHit = 1, xpBreak = 12,  book = false, shapes = {"bubble", "fan", "tubes", "staghorn"}, mute = {C3(168, 150, 126), C3(206, 190, 164), C3(226, 214, 192)}},
	{id = "plain_twilight", name = "Twilight Coral", rarity = "Plain", zone = "Twilight",  minPower = 10, hp = 100, value = 12,  xpHit = 2, xpBreak = 30,  book = false, shapes = {"plate", "staghorn", "bubble", "fan"}, mute = {C3(120, 108, 128), C3(160, 146, 168), C3(190, 180, 196)}},
	{id = "plain_trench",   name = "Trench Coral",   rarity = "Plain", zone = "Trench",    minPower = 100, hp = 1500, value = 38,  xpHit = 4, xpBreak = 60,  book = false, shapes = {"tubes", "pillar", "plate", "staghorn"}, mute = {C3(78, 92, 112), C3(112, 128, 148), C3(146, 160, 178)}},
	{id = "plain_caves",    name = "Cave Coral",     rarity = "Plain", zone = "GlowCaves", minPower = 250, hp = 4250, value = 125, xpHit = 8, xpBreak = 120, book = false, shapes = {"crystal", "tubes", "pillar", "anemone"}, mute = {C3(52, 72, 78), C3(78, 102, 108), C3(110, 134, 138)}},
	{id = "plain_reef2",    name = "Lagoon Coral",   rarity = "Plain", zone = "Reef2",     minPower = 100, hp = 1500, value = 60,  xpHit = 4, xpBreak = 70,  book = false, shapes = {"fan", "staghorn", "bubble", "tubes"}, mute = {C3(120, 170, 190), C3(160, 200, 214), C3(196, 226, 232)}},
	{id = "plain_bottom",   name = "Abyss Coral",    rarity = "Plain", zone = "Bottom",    minPower = 500, hp = 10000, value = 200, xpHit = 10, xpBreak = 160, book = false, shapes = {"pillar", "crystal", "plate"}, mute = {C3(40, 44, 58), C3(62, 66, 84), C3(92, 96, 116)}},
}

C.ById = {}
-- palettes for the 5 Reef Corals (CoralKit3 format)
C.ReefPal = {
	Common    = {a = C3(196, 150, 128), b = C3(236, 196, 172), tip = C3(255, 236, 222)},
	Uncommon  = {a = C3(52, 150, 112),  b = C3(110, 210, 160), tip = C3(206, 255, 226)},
	Rare      = {a = C3(40, 92, 190),   b = C3(92, 156, 250),  tip = C3(206, 230, 255), glow = true},
	Epic      = {a = C3(92, 40, 160),   b = C3(166, 104, 240), tip = C3(234, 206, 255), glow = true},
	Legendary = {a = C3(176, 120, 30),  b = C3(255, 196, 80),  tip = C3(255, 246, 206), glow = true},
}
C.SpawnZones = {"Shallows", "Twilight", "Trench", "GlowCaves", "Bottom"}

C.Book = {} -- species shown in the Coral Book, in order
for i, s in ipairs(C.Species) do
	local r = C.Rarities[s.rarity]
	s.value = s.value or r.value
	s.xpHit = s.xpHit or r.xpHit
	s.xpBreak = s.xpBreak or r.xpBreak
	if s.book ~= false then
		s.book = true
		s.page = 1
		table.insert(C.Book, s)
		s.index = #C.Book
	end
	C.ById[s.id] = s
end
-- PAGE II: hybrids. Two different corals of the same rarity, bred together, always give the hybrid of the two (Districts).
-- They don't grow in the sea. Their models are put together from the corals of page 1 (ServerStorage.HybridMaker).
C.Pairs = {
	{a = "Reef Coral", b = "Pebble Brick", key = "antlerstone", name = "Antler Stone", fact = "The branches grew first. The stone moved in later."},
	{a = "Reef Coral", b = "Sand Bubble", key = "bubbleantler", name = "Bubble Antler", fact = "Every branch ends in a bubble. Nobody has ever popped one."},
	{a = "Reef Coral", b = "Puffball Tubes", key = "hornpipes", name = "Horn Pipes", fact = "In a strong current it plays two notes at once."},
	{a = "Pebble Brick", b = "Sand Bubble", key = "dunestone", name = "Dune Stone", fact = "Looks like a tiny desert, and it hates getting dry."},
	{a = "Pebble Brick", b = "Puffball Tubes", key = "chimney", name = "Chimney Coral", fact = "Small fish live upstairs. Smaller fish live downstairs."},
	{a = "Sand Bubble", b = "Puffball Tubes", key = "foampipes", name = "Foam Pipes", fact = "It never stops bubbling, not even at night."},
}
C.Hybrids = {}
for _, q in C.Pairs do
	for _, rar in {"Common", "Uncommon", "Rare", "Epic", "Legendary"} do
		local r = C.Rarities[rar]
		local s = {id = "hy_" .. q.key .. "_" .. rar:lower(), name = q.name, rarity = rar, zone = "Bred", page = 2, book = true, hybrid = true, pair = q,
			minPower = 1, hp = 1, value = r.value * 3, xpHit = r.xpHit, xpBreak = r.xpBreak, hint = "Breed " .. q.a .. " with " .. q.b .. ", both " .. rar .. ".", fact = q.fact}
		table.insert(C.Hybrids, s)
		s.index = #C.Hybrids
		C.ById[s.id] = s
	end
end
C.Pages = {C.Book, C.Hybrids}
-- the hybrid of two corals (ids), or nil when they can't make one
function C.hybridOf(a, b)
	local x, y = C.ById[a], C.ById[b]
	if not x or not y or x.page ~= 1 or y.page ~= 1 or x.rarity ~= y.rarity then return end
	for _, q in C.Pairs do if q.a == x.name and q.b == y.name or q.a == y.name and q.b == x.name then return "hy_" .. q.key .. "_" .. x.rarity:lower() end end
end
-- how many corals of each page are in somebody's Book
function C.stamps(plr)
	local n = {0, 0}
	for _, b in plr.Book:GetChildren() do local s = C.ById[b.Name] if s and s.page then n[s.page] += 1 end end
	return n[1], n[2]
end
-- species that can appear in a zone, split into plain and special
function C.forZone(zoneId)
	local plain, special = {}, {}
	for _, s in ipairs(C.Species) do
		if s.zone == zoneId or (s.zone == "Any" and s.book) then table.insert(s.book and special or plain, s) end
	end
	return plain, special
end

function C.zoneOf(depth)
	for i, z in ipairs(C.Zones) do
		if depth < z.maxDepth then return z, i end
	end
	return C.Zones[#C.Zones], #C.Zones
end
function C.zoneIndex(id)
	for i, z in ipairs(C.Zones) do if z.id == id then return i end end
	return 1
end

return C
