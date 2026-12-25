-- Dev tool: while Studio's window is hidden nothing is drawn, so RenderStepped never fires. on() makes every script use Heartbeat for a test run,
-- off() puts the original sources back. ALWAYS run off() before saving (Dev_HB_Store must be gone).
local SS = game.ServerStorage
local M = {}
function M.on()
	assert(not SS:FindFirstChild("Dev_HB_Store"), "already on")
	local store = Instance.new("Folder") store.Name = "Dev_HB_Store" store.Parent = SS
	local n = 0

	for _, root in {game.StarterPlayer, game.ReplicatedStorage, game.StarterPack, game.ReplicatedFirst} do
		for _, s in root:GetDescendants() do
			if s:IsA("LuaSourceContainer") and (s.Source:find("RenderStep") or s.Source:find("TweenService")) then
				local keep = Instance.new("ObjectValue") keep.Value = s keep.Name = s.Name
				local c = Instance.new("ModuleScript") c.Name = "Source" c.Source = s.Source c.Parent = keep keep.Parent = store
				local src = s.Source:gsub("RenderStepped", "Heartbeat")
				src = src:gsub('RunService:BindToRenderStep%("(%w+)", [^,]+,', '_G.%1 = RunService.Heartbeat:Connect(')
				src = src:gsub('RunService:UnbindFromRenderStep%("(%w+)"%)', '_G.%1:Disconnect()')
				src = src:gsub('game:GetService%("TweenService"%)', '(require(game.ReplicatedStorage:WaitForChild("Dev_FakeTween"))::any)')
				local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e))
				s.Source = src n += 1
			end
		end
	end
	SS.Dev_FakeTween:Clone().Parent = game.ReplicatedStorage
	return n
end
function M.off()
	local store = SS:FindFirstChild("Dev_HB_Store") if not store then return 0 end
	local n = 0
	for _, k in store:GetChildren() do k.Value.Source = k.Source.Source n += 1 end
	store:Destroy()
	if game.ReplicatedStorage:FindFirstChild("Dev_FakeTween") then game.ReplicatedStorage.Dev_FakeTween:Destroy() end
	return n
end
return M
