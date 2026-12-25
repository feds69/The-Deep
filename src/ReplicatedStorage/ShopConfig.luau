-- Shop catalogue. Prices follow the vault note "Reef 1 Balance" (2-hour Page 1 target).
local S={}
S.Picks={
	{id="coral",  name="Coral Pick",   power=1, price=0,    color=Color3.fromRGB(70,211,230),  desc="Leilani's loaner. Chipped, but it works."},
	{id="shell",  name="Shell Pick",   power=10, price=5000,  color=Color3.fromRGB(255,190,150), desc="Shell-edged. Breaks Uncommon coral."},
	{id="pearl",  name="Pearl Pick",   power=100, price=100000,  color=Color3.fromRGB(240,236,255), desc="Pearl-inlaid head. Twilight coral gives way."},
	{id="abyss",  name="Abyss Pick",   power=250, price=3000000, color=Color3.fromRGB(110,90,230),  desc="Black basalt, made for the trench walls."},
	{id="song",   name="Song Pick",    power=500, price=40000000, color=Color3.fromRGB(120,255,230), desc="Rings when it strikes. The glowing coral answers."},
}
S.Goggles={
	{id="basic",  name="Snorkel Mask",  air=0,  price=0,    color=Color3.fromRGB(70,211,230),  desc="Fogs up. 40s of air."},
	{id="clear",  name="Clear Goggles", air=15, price=7500,  color=Color3.fromRGB(150,220,255), desc="+15s of air."},
	{id="reef",   name="Reef Visor",    air=35, price=150000,  color=Color3.fromRGB(255,122,92),  desc="+35s of air. Enough for the Trench."},
	{id="glow",   name="Glow Goggles",  air=50, price=4000000, color=Color3.fromRGB(120,255,230), desc="+50s of air. The lens glows faintly in the dark."},
}
-- Bags: how many corals you can carry. Owning a bigger bag uses it automatically.
S.Bags={
	{id="pouch",   name="Mesh Pouch",       cap=25,  price=0,    color=Color3.fromRGB(206,190,164), desc="Holds 25 corals. It'll do for now."},
	{id="net",     name="Net Bag",          cap=40,  price=5000,  color=Color3.fromRGB(150,220,255), desc="Holds 40 corals. Fewer trips to Finn."},
	{id="satchel", name="Diver's Satchel",  cap=60,  price=60000,  color=Color3.fromRGB(255,170,120), desc="Holds 60 corals. Waxed canvas, brass buckle."},
	{id="brass",   name="Brass-Clasp Pack", cap=90,  price=800000, color=Color3.fromRGB(222,178,98),  desc="Holds 90 corals. Built for long dives."},
	{id="hauler",  name="Deep Hauler",      cap=130, price=10000000, color=Color3.fromRGB(110,90,230),  desc="Holds 130 corals. For divers who don't come up often."},
}
-- Robux-only OP gear (granted by OP Item products)
table.insert(S.Picks,{id="trident",name="Abyss Trident",power=1000,price=0,robux=true,color=Color3.fromRGB(255,214,92),desc="Double the Song Pick. Breaks every coral, fast."})
table.insert(S.Goggles,{id="abyssal",name="Abyssal Helmet",air=120,price=80000000,robux=true,pearlsOk=true,color=Color3.fromRGB(150,110,255),desc="OP: +120s of air."})
-- ===== ROBUX STORE (placeholder IDs: create these in the Creator Dashboard and paste the IDs) =====
S.Passes={
	{key="DoublePearls",name="2x Pearls",id=0,robux=199,icon="pass_2x",color=Color3.fromRGB(255,206,92),desc="Finn pays you double for every coral."},
	{key="VIP",name="VIP Diver",id=0,robux=299,icon="pass_vip",color=Color3.fromRGB(255,170,60),desc="+25% swim speed and a gold name tag."},
	{key="MegaTank",name="Mega Air Tank",id=0,robux=149,icon="pass_tank",color=Color3.fromRGB(92,214,255),desc="+60s of air on every dive."},
	{key="SharkRepel",name="Shark Repellent",id=0,robux=249,icon="pass_shark",color=Color3.fromRGB(255,110,110),desc="The shark leaves you alone."},
}
S.Products={
	{key="Trident",name="Abyss Trident",id=0,robux=399,icon="pick_trident",color=Color3.fromRGB(255,214,92),desc="OP pick: double the power of the Song Pick.",grant={gear="trident"}},
	{key="Abyssal",name="Abyssal Helmet",id=0,robux=349,icon="op_helmet",color=Color3.fromRGB(150,110,255),desc="+120s of air. Built for the abyss.",grant={gear="abyssal"}},
	{key="Pouch",name="Pearl Pouch",id=0,robux=49,icon="op_pouch",color=Color3.fromRGB(240,236,255),desc="1,000 pearls.",grant={pearls=1000}},
	{key="Chest",name="Pearl Chest",id=0,robux=299,icon="op_chest",color=Color3.fromRGB(255,214,150),desc="10,000 pearls.",grant={pearls=10000}},
}
S.ById={} for cat,list in pairs({Picks=S.Picks,Goggles=S.Goggles,Bags=S.Bags}) do for _,it in ipairs(list) do S.ById[it.id]=it it.category=cat end end
S.BaseAir=40
return S
