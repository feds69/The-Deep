-- PLACEHOLDER balance: rarities / progression to be decided.
local C={}
C.Tiers={
	[1]={name="Reef Shard",     zone="The Shallows",  hp=3,  drops={1,2}, value=2,  respawn=45,  color=Color3.fromRGB(255,150,170)},
	[2]={name="Twilight Shard", zone="Twilight Walls",hp=5,  drops={1,3}, value=6,  respawn=75,  color=Color3.fromRGB(176,120,240)},
	[3]={name="Abyss Shard",    zone="Deep Trench",   hp=8,  drops={2,3}, value=15, respawn=110, color=Color3.fromRGB(80,200,255)},
	[4]={name="Glow Shard",     zone="Glow Caves",    hp=12, drops={2,4}, value=40, respawn=160, color=Color3.fromRGB(120,255,230)},
}
C.Order={"Reef Shard","Twilight Shard","Abyss Shard","Glow Shard"}
C.ByName={} for t,d in pairs(C.Tiers) do C.ByName[d.name]=d d.tier=t end
C.PickRange=13
C.SwingCooldown=0.42
C.MaxBreath=40
return C
