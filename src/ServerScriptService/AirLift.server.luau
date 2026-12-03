-- AirLift (server): every player's air cylinder gadget. The client asks to start; we check they're
-- underwater, weld the cylinder above their raised right hand (so everyone sees it), inflate the orange
-- caps over 2 s with bubbles, and pop it when the client reports they've reached the surface.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Remotes = RS:WaitForChild("Remotes")
local ev = Remotes:FindFirstChild("AirLift") or Instance.new("RemoteEvent")
ev.Name = "AirLift"
ev.Parent = Remotes

local KIT = game.ServerStorage:WaitForChild("AirLiftKit")
local INFLATE, COOLDOWN, MAX_TIME = 2, 6, 30
local active, lastEnd = {}, {}

local function bubbles(part, rate)
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(Color3.fromRGB(220, 245, 255))
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.6) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.6, 1.2)
	pe.Speed = NumberRange.new(3, 7)
	pe.SpreadAngle = Vector2.new(40, 40)
	pe.Acceleration = Vector3.new(0, 12, 0)
	pe.Rate = rate
	pe.Parent = part
	return pe
end

local function finish(plr, popped)
	local a = active[plr]
	if not a then return end
	active[plr] = nil
	lastEnd[plr] = os.clock()
	local m = a.model
	if m and m.Parent then
		for _, cap in a.caps do
			local pe = bubbles(cap, 0)
			pe.Speed = NumberRange.new(10, 18)
			pe:Emit(popped and 40 or 10)
			TweenService:Create(cap, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = cap:GetAttribute("BaseSize") * 0.45 }):Play()
		end
		task.delay(0.6, function() if m.Parent then m:Destroy() end end)
	end
end

ev.OnServerEvent:Connect(function(plr, action)
	if action == "start" then
		if active[plr] or (lastEnd[plr] and os.clock() - lastEnd[plr] < COOLDOWN - 0.3) then return end
		local char = plr.Character
		local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hand or not hrp or not hum or hum.Health <= 0 or hrp.Position.Y > -2 then return end
		local m = KIT:Clone()
		local handle = m.PrimaryPart
		-- cylinder held straight up above the raised hand (hand's -Y points up when the arm is raised)
		m:PivotTo(hand.CFrame * CFrame.new(0, -2.3, 0) * CFrame.Angles(0, 0, math.pi / 2))
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = false p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Massless = true
				if p ~= handle then local w = Instance.new("WeldConstraint") w.Part0 = handle w.Part1 = p w.Parent = p end
			end
		end
		local hw = Instance.new("WeldConstraint") hw.Part0 = hand hw.Part1 = handle hw.Parent = handle
		local caps = {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Name:match("^G_Cap") then
				local base = p.Size p:SetAttribute("BaseSize", base)
				p.Size = base * 0.3
				table.insert(caps, p)
				-- springy inflate: a quick puff, then it wobbles up to full size
				TweenService:Create(p, TweenInfo.new(INFLATE, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out, 0, false, 0.15), { Size = base * 1.12 }):Play()
				bubbles(p, 30)
			elseif p:IsA("BasePart") then
				-- the cylinder itself pops into the hand instead of appearing at full size
				local base = p.Size
				p.Size = base * 0.25
				TweenService:Create(p, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = base }):Play()
			end
		end
		m.Name = "AirLift"
		m.Parent = char
		local hiss = Instance.new("Sound") hiss.SoundId = "rbxassetid://93281700241946" hiss.PlaybackSpeed = 2.2 hiss.Volume = 0.6 hiss.Parent = handle hiss:Play()
		active[plr] = { model = m, caps = caps }
		hum.Died:Once(function() finish(plr, false) end)
		task.delay(MAX_TIME, function() finish(plr, false) end)
	elseif action == "pop" or action == "stop" then
		finish(plr, true)
	end
end)
Players.PlayerRemoving:Connect(function(plr) active[plr] = nil lastEnd[plr] = nil end)
-- admin panel "USE AIR LIFT NOW": AdminTools sets TestAirLift; skip the cooldown for that use
local function watch(plr) plr:GetAttributeChangedSignal("TestAirLift"):Connect(function() lastEnd[plr] = nil end) end
Players.PlayerAdded:Connect(watch) for _, p in ipairs(Players:GetPlayers()) do watch(p) end
