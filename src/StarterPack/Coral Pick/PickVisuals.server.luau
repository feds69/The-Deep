-- Swaps the tool's look to match the player's equipped pick (Pick attribute)
local tool=script.Parent local h=tool:WaitForChild("Handle")
local Players=game:GetService("Players")
local models=game.ReplicatedStorage:WaitForChild("PickModels")
local current
local function build(id)
	local src=models:FindFirstChild(id or "") or models:FindFirstChild("coral")
	if not src or current==src.Name then return end
	current=src.Name
	for _,c in ipairs(tool:GetChildren()) do if c:GetAttribute("PickVisual") then c:Destroy() end end
	for _,w in ipairs(h:GetChildren()) do if w:GetAttribute("PickVisual") then w:Destroy() end end
	for _,p in ipairs(src:GetChildren()) do
		if p:IsA("BasePart") then
			local c=p:Clone() c:SetAttribute("PickVisual",true)
			c.CFrame=h.CFrame*p:GetAttribute("RelCF") c.Parent=tool
			local w=Instance.new("WeldConstraint") w:SetAttribute("PickVisual",true) w.Part0=h w.Part1=c w.Parent=h
		end
	end
	for _,a in ipairs(h:GetChildren()) do
		local fx=a:GetAttribute("PickFX")
		if fx then for _,d in ipairs(a:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Light") then d.Enabled=(fx==src.Name) end end end
	end
	local trail=h:FindFirstChild("SwingTrail") if trail then trail:SetAttribute("Allowed",src.Name=="coral") end
	tool:SetAttribute("PickModel",src.Name)
end
local conn
local function bind()
	local p=tool.Parent
	local plr=(p and p:IsA("Backpack") and p.Parent) or Players:GetPlayerFromCharacter(p)
	if not plr or not plr:IsA("Player") then return end
	if conn then conn:Disconnect() end
	conn=plr:GetAttributeChangedSignal("Pick"):Connect(function() build(plr:GetAttribute("Pick")) end)
	build(plr:GetAttribute("Pick"))
end
tool.AncestryChanged:Connect(bind)
bind()
