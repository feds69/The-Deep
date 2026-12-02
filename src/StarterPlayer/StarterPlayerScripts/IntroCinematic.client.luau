-- IntroCinematic: the island flyover was removed (2 Dec). New players now load straight onto the
-- Welcome Reef platform (see ReplicatedFirst.LoadingScreen); the introduction there is being designed.
-- This script only keeps the ambient sea sound.
local SoundService=game:GetService("SoundService")
local function loop(id,vol,name)
	local s=Instance.new("Sound") s.Name=name s.SoundId=id s.Looped=true s.Volume=vol s.Parent=SoundService s:Play() return s
end
loop("rbxassetid://93281700241946",0.45,"Waves")
loop("rbxassetid://9112738041",0.2,"IslandAir")
