-- SaveSettings: remembers the switches in the Settings window. They are saved with the player as S_Opt_ attributes (1 or 0).
local R = game.ReplicatedStorage:WaitForChild("Remotes")
local ev = R:FindFirstChild("SaveSetting") or Instance.new("RemoteEvent")
ev.Name = "SaveSetting"
ev.Parent = R
local ALLOWED = {SetMusic = true, SetSFX = true, SetShake = true, SetLowGfx = true}
ev.OnServerEvent:Connect(function(plr, key, on)
	if not plr:GetAttribute("Loaded") or type(key) ~= "string" or not ALLOWED[key] or type(on) ~= "boolean" then return end
	plr:SetAttribute("S_Opt_" .. key, on and 1 or 0)
end)
