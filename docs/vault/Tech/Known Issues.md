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
