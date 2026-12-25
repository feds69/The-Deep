-- Dev tool: a real test with two players: trading, then a Golden Coral battle. In Edit: require(ServerStorage.Dev_TwoPlayers.Run:Clone())() -> result
-- It opens three extra Studio windows (a server and two players) for about a minute and a half, and closes them again.
return function(parts) -- parts: {"trade", "golden", "rush", "battle", "leave"}, or nothing for all of them
	local SS, F = game.ServerStorage, game.ServerStorage.Dev_TwoPlayers
	local a, b = F.Dev_TwoPlayer:Clone(), F.Dev_TwoPlayerClient:Clone()
	a.Disabled, b.Disabled = false, false
	a.Parent, b.Parent = game.ServerScriptService, game.StarterPlayer.StarterPlayerScripts
	local hb = require(SS.Dev_Heartbeat:Clone())
	hb.on() -- the players' windows may be hidden, so nothing may wait for a drawn frame
	local ok, r = pcall(function() return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, {two = true, parts = parts}) end)
	hb.off()
	a:Destroy() b:Destroy()
	return ok, r
end
