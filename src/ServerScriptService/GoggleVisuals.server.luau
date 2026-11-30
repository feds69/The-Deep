-- Wears the equipped goggles (Goggles attribute) on the character's head
local Players=game:GetService("Players")
local models=game.ReplicatedStorage:WaitForChild("GoggleModels")
local function wear(plr)
	local char=plr.Character if not char then return end
	local head=char:FindFirstChild("Head") if not head then return end
	local old=char:FindFirstChild("GoggleModel") if old then old:Destroy() end
	local src=models:FindFirstChild(plr:GetAttribute("Goggles") or "")
	if not src then return end
	local ref=src:GetAttribute("RefHead") or 1.2
	-- fit to this avatar's head: scale per axis, but keep the lens on the face
	local kv=Vector3.new(math.max(head.Size.X/ref,1),head.Size.Y/ref,head.Size.Z/ref)
	local m=Instance.new("Model") m.Name="GoggleModel"
	for _,p in ipairs(src:GetChildren()) do
		if p:IsA("BasePart") then
			local c=p:Clone() c.Size=p.Size*kv
			local rel=p:GetAttribute("RelCF")
			c.CFrame=head.CFrame*CFrame.new(rel.Position*kv)*(rel-rel.Position)
			c.Parent=m
			local w=Instance.new("WeldConstraint") w.Part0=head w.Part1=c w.Parent=c
		end
	end
	m.Parent=char
end
local function hook(plr)
	plr.CharacterAdded:Connect(function(char) char:WaitForChild("Head") task.wait(0.2) wear(plr) end)
	plr:GetAttributeChangedSignal("Goggles"):Connect(function() wear(plr) end)
	if plr.Character then wear(plr) end
end
Players.PlayerAdded:Connect(hook) for _,p in ipairs(Players:GetPlayers()) do hook(p) end
