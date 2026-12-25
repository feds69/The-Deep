---
tags: [tech]
---
# Known Issues
Back to [[00 The Deep - Home]]

- Studio screenshots from the assistant show the 3D world black (UI renders fine) — likely the Studio window being minimised/hidden.
- Edit-mode preview loop spams "Character is not a valid member of Folder FakePlayer" in output — harmless, clears on Studio restart.
- All Robux pass/product IDs are 0 ("Coming soon!").
- Studio stops drawing when its window is covered or hidden. Screenshots fail and anything waiting for a drawn frame stands still. `ServerStorage.Dev_Heartbeat` (`on()` / `off()`) gets around that for tests. Always `off()` before saving.
- The Atmosphere hides Roblox's normal fog, so `Underwater_New` takes it out of Lighting under water and puts it back above.
- The union tool cuts overlapping leaves into thousands of extra triangles. Build plants as meshes in Blender instead.
- A test session can take two minutes before the player window answers. Wait for it, don't start a second one.
- The assistant's tool puts the camera back to "Scriptable" if the game changes it while a command runs. That is the tool, not the game.
- Destroying a part of `Ocean.ReefRocks` while the game runs is safe now, but the pieces are listed once at start-up, so new ones added later are not hidden with distance.
- **Never edit scripts while a two-player test runs.** `Dev_Heartbeat.on()` changes every script that waits for a drawn frame, and `off()` puts the old text back at the end, so edits made in between are lost without a word. (Happened twice on 25 Dec.) A one-player session (`Dev_Stage`) is safe.
- Wait about 10 seconds after a test has ended before starting the next one. If a start hangs with "a previous one is still in progress": save, close the place and open it again.

## Test tools (`ServerStorage`)
- **One player, to look around:** move `Dev_Stage` to ServerScriptService, then in Edit run `game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(1, {stage = 2400})`. The player gets a `TestHelp` remote: `player` (has played for a while), `expert` (page 1 full, hybrids, pets, rank), `goto`, `give`, `own`, `book`, `pearls`, `attr`. End it with `workspace:SetAttribute("StageOver", true)` on the server, and move `Dev_Stage` back before saving.
- **Two players, by itself:** `require(game.ServerStorage.Dev_TwoPlayers.Run:Clone())({"battle"})`. Parts: `trade`, `golden`, `rush`, `battle`, `ranked`, `leave`, or nothing for all of them (about 10 minutes). It returns a log.
- **Other screen sizes:** the ReplicatedStorage attributes `TestView` (Vector2), `TestTouch` (true) and `TestBar` (Vector2). Clear them afterwards.
