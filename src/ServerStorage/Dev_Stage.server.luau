-- Dev tool: keeps a test session open for looking around. Does nothing in any other run.
local S = game:GetService("StudioTestService")
local ok, args = pcall(function() return S:GetTestArgs() end)
if not (ok and type(args) == "table" and args.stage) then return end
require(game.ServerStorage.Dev_TestHelp)()
local t = os.clock()
while os.clock() - t < args.stage and not workspace:GetAttribute("StageOver") do task.wait(0.5) end
S:EndTest({stage = os.clock() - t})
