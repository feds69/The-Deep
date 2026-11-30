-- CoralCatalog: every coral species in The Deep.
-- Page 1 ("The First Reef") = 20 species. Values follow the vault note "Reef 1 Balance".
-- minPower: pick power needed to damage it at all. hp: hits needed = ceil(hp / pickPower).
local C = {}
local C3 = Color3.fromRGB

C.Rarities = {
	-- Plain = bland filler coral: most of every zone, sells for pearls, not in the Book
	Plain     = {order = 0, value = 3,   color = C3(196, 200, 206), glow = C3(210, 214, 220), xpHit = 1, xpBreak = 12, respawn = 40, scale = 1.15},
	Common    = {order = 1, value = 8,   color = C3(236, 228, 210), glow = C3(255, 244, 222), xpHit = 1, xpBreak = 12, respawn = 45, scale = 0.9},
	Uncommon  = {order = 2, value = 20,   color = C3(96, 214, 170),  glow = C3(120, 255, 200), xpHit = 2, xpBreak = 30, respawn = 60, scale = 1.0},
	Rare      = {order = 3, value = 50,  color = C3(82, 160, 255),  glow = C3(110, 190, 255), xpHit = 4, xpBreak = 60, respawn = 90, scale = 1.1},
	Epic      = {order = 4, value = 150,  color = C3(176, 110, 255), glow = C3(200, 140, 255), xpHit = 8, xpBreak = 120, respawn = 130, scale = 1.25},
	Legendary = {order = 5, value = 500, color = C3(255, 186, 84),  glow = C3(255, 206, 120), xpHit = 14, xpBreak = 250, respawn = 200, scale = 1.45},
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
	-- minPower follows rarity: Common 1 (Coral Pick), Uncommon 2 (Shell), Rare 3 (Pearl), Epic 5 (Abyss), Legendary 8 (Song).
	-- COMMON
	{id = "reef_common",    name = "Reef Coral",       rarity = "Common",    zone = "Any",       minPower = 1, hp = 4,  shape = "staghorn", rpal = "Common",    hint = "The everyday coral of the reef. Grows at any depth.", fact = "Every reef starts with this one."},
	{id = "pebble_brain",   name = "Pebble Brain",     rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 4,  shape = "bubble",   pal = "peach", hint = "Sits on the sand right below the pier.", fact = "Grooved like a tiny brain. Finn swears it's thinking."},
	{id = "sand_finger",    name = "Sand Finger",      rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 4,  shape = "pillar",   pal = "sun",   hint = "Pokes up out of the shallow sand.", fact = "Grows a finger's length a year. Patient stuff."},
	{id = "puffball_tubes", name = "Puffball Tubes",   rarity = "Common",    zone = "Shallows",  minPower = 1, hp = 4,  shape = "tubes",    pal = "rose",  hint = "Clusters near the shallow rocks.", fact = "Each tube puffs out a little cloud when you tap it."},
	-- UNCOMMON
	{id = "reef_uncommon",  name = "Reef Coral",       rarity = "Uncommon",  zone = "Any",       minPower = 2, hp = 10, shape = "staghorn", rpal = "Uncommon",  hint = "A greener Reef Coral. Can grow at any depth.", fact = "Same coral, better water. Nobody agrees what 'better' means."},
	{id = "pink_lace",      name = "Pink Lace",        rarity = "Uncommon",  zone = "Shallows",  minPower = 2, hp = 10, shape = "staghorn", pal = "rose",  hint = "Grows on the Shallows drop-off. Too tough for a Coral Pick.", fact = "So thin you can see the sun through it."},
	{id = "butter_staghorn",name = "Butter Staghorn",  rarity = "Uncommon",  zone = "Twilight",  minPower = 2, hp = 10, shape = "staghorn", pal = "sun",   hint = "Branches off the upper Twilight walls.", fact = "Smells faintly of toast. Nobody knows why."},
	{id = "mint_bubble",    name = "Mint Bubble",      rarity = "Uncommon",  zone = "Twilight",  minPower = 2, hp = 10, shape = "bubble",   pal = "mint",  hint = "Grows in clumps on Twilight ledges.", fact = "Each bubble holds a breath of old seawater."},
	-- RARE
	{id = "reef_rare",      name = "Reef Coral",       rarity = "Rare",      zone = "Any",       minPower = 3, hp = 24, shape = "staghorn", rpal = "Rare",      hint = "A blue Reef Coral. Rare, and can grow at any depth.", fact = "Turns blue after a hundred years. Or so Leilani says."},
	{id = "plum_feather",   name = "Plum Feather",     rarity = "Rare",      zone = "Twilight",  minPower = 3, hp = 24, shape = "fan",      pal = "plum",  hint = "Hides inside the Twilight caves.", fact = "Feels like a feather, cuts like a shell.", condition = "cave"},
	{id = "ember_fan",      name = "Ember Fan",        rarity = "Rare",      zone = "Twilight",  minPower = 3, hp = 24, shape = "fan",      pal = "mag",   hint = "Only glows during the Night Tide, in Twilight.", fact = "Old divers read their maps by its light.", condition = "night"},
	{id = "tidepipe_organ", name = "Tidepipe Organ",   rarity = "Rare",      zone = "Trench",    minPower = 3, hp = 24, shape = "tubes",    pal = "sky",   hint = "Hums in the Trench current. Follow the sound.", fact = "The current plays it like pipes. Some say it's part of The Song."},
	-- EPIC
	{id = "reef_epic",      name = "Reef Coral",       rarity = "Epic",      zone = "Any",       minPower = 5, hp = 45, shape = "staghorn", rpal = "Epic",      hint = "A violet Reef Coral. Very rare at any depth.", fact = "Glows on its own. No one taught it that."},
	{id = "velvet_crown",   name = "Velvet Crown",     rarity = "Epic",      zone = "Trench",    minPower = 5, hp = 45, shape = "anemone",  pal = "glowp", hint = "Grows where the shark hunts. Be quick.", fact = "Soft as velvet. The shark seems to guard it.", condition = "shark"},
	{id = "glowvein_lattice",name = "Glowvein Lattice",rarity = "Epic",      zone = "GlowCaves", minPower = 5, hp = 45, shape = "crystal",  pal = "glowv", hint = "Lights up the walls of the Glow Caves.", fact = "Its veins pulse slowly, like a heartbeat.", condition = "cave"},
	{id = "wisp_tubes",     name = "Wisp Tubes",       rarity = "Epic",      zone = "GlowCaves", minPower = 5, hp = 45, shape = "tubes",    pal = "glowc", hint = "Drifting light in the deepest caves.", fact = "Lets out tiny lights that wander off and never come back."},
	-- LEGENDARY
	{id = "reef_legendary", name = "Reef Coral",       rarity = "Legendary", zone = "Any",       minPower = 8, hp = 80, shape = "staghorn", rpal = "Legendary", hint = "A golden Reef Coral. Almost never seen, at any depth.", fact = "The first coral The Song ever touched."},
	{id = "abyss_bloom",    name = "Abyss Bloom",      rarity = "Legendary", zone = "Bottom",    minPower = 8, hp = 80, shape = "anemone",  pal = "glowp", hint = "Blooms on the very bottom of the reef.", fact = "Opens only when someone finally reaches it."},
	{id = "starlit_crown",  name = "Starlit Crown",    rarity = "Legendary", zone = "Bottom",    minPower = 8, hp = 80, shape = "crystal",  pal = "glowv", hint = "A crown of light at the bottom of everything.", fact = "Has more points of light than there are stars you can see from the island."},
	{id = "kraken_spire",  name = "Kraken Spire",     rarity = "Legendary",zone = "Bottom",   minPower = 8, hp = 80, shape = "pillar",   pal = "glowp", hint = "Something huge coiled around a spire at the bottom.", fact = "The marks around it are too big for any fish."},
	-- PLAIN CORAL (not in the Book). Muted colours, several shape variants each.
	{id = "plain_shallows", name = "Shallow Coral",  rarity = "Plain", zone = "Shallows",  minPower = 1, hp = 4,  value = 3,   xpHit = 1, xpBreak = 12,  book = false, shapes = {"bubble", "fan", "tubes", "staghorn"}, mute = {C3(168, 150, 126), C3(206, 190, 164), C3(226, 214, 192)}},
	{id = "plain_twilight", name = "Twilight Coral", rarity = "Plain", zone = "Twilight",  minPower = 2, hp = 10, value = 12,  xpHit = 2, xpBreak = 30,  book = false, shapes = {"plate", "staghorn", "bubble", "fan"}, mute = {C3(120, 108, 128), C3(160, 146, 168), C3(190, 180, 196)}},
	{id = "plain_trench",   name = "Trench Coral",   rarity = "Plain", zone = "Trench",    minPower = 3, hp = 24, value = 38,  xpHit = 4, xpBreak = 60,  book = false, shapes = {"tubes", "pillar", "plate", "staghorn"}, mute = {C3(78, 92, 112), C3(112, 128, 148), C3(146, 160, 178)}},
	{id = "plain_caves",    name = "Cave Coral",     rarity = "Plain", zone = "GlowCaves", minPower = 5, hp = 45, value = 125, xpHit = 8, xpBreak = 120, book = false, shapes = {"crystal", "tubes", "pillar", "anemone"}, mute = {C3(52, 72, 78), C3(78, 102, 108), C3(110, 134, 138)}},
	{id = "plain_bottom",   name = "Abyss Coral",    rarity = "Plain", zone = "Bottom",    minPower = 8, hp = 80, value = 200, xpHit = 10, xpBreak = 160, book = false, shapes = {"pillar", "crystal", "plate"}, mute = {C3(40, 44, 58), C3(62, 66, 84), C3(92, 96, 116)}},
	{id = "plain_reef2",    name = "Lagoon Coral",   rarity = "Plain", zone = "Reef2",     minPower = 3, hp = 24, value = 60,  xpHit = 4, xpBreak = 70,  book = false, shapes = {"fan", "staghorn", "bubble", "tubes"}, mute = {C3(120, 170, 190), C3(160, 200, 214), C3(196, 226, 232)}},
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
