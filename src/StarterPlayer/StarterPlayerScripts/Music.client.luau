-- Island playlist: lo-fi beats, crossfades, ducks + muffles underwater, Settings toggle + Next Track
local SS=game:GetService("SoundService") local RS=game.ReplicatedStorage local TweenService=game:GetService("TweenService")
local player=game.Players.LocalPlayer local cam=workspace.CurrentCamera
local TRACKS={"100001805913571","91507762166704","122357788774878","111710942247400"}
local base=SS:WaitForChild("IslandMusic") base.Volume=0 base:Stop()
local eq=Instance.new("EqualizerSoundEffect") eq.HighGain=-3
local group=Instance.new("SoundGroup",SS) group.Name="MusicGroup" eq.Parent=group
local idx=1 local cur
local function play(i)
	idx=((i-1)%#TRACKS)+1
	local s=Instance.new("Sound") s.SoundId="rbxassetid://"..TRACKS[idx] s.Volume=0 s.SoundGroup=group s.Name="IslandMusic" s.Parent=SS
	s:Play() TweenService:Create(s,TweenInfo.new(2.5),{Volume=0.5}):Play()
	if cur then local old=cur TweenService:Create(old,TweenInfo.new(2),{Volume=0}):Play() task.delay(2.1,function() old:Destroy() end) end
	cur=s
	s.Ended:Connect(function() if cur==s then play(idx+1) end end)
end
while not player:GetAttribute("IntroDone") do task.wait(0.25) end -- the opening film has its own music
task.wait(1) play(math.random(1,#TRACKS))
RS:WaitForChild("NextTrack").Event:Connect(function() play(idx+1) end)
-- SFX group for every other sound
local fx=Instance.new("SoundGroup",SS) fx.Name="EffectsGroup"
local function tag(d) if d:IsA("Sound") and d.Name~="IslandMusic" and d.Name~="UnderwaterAmbience" and not d.SoundGroup then d.SoundGroup=fx end end
for _,d in ipairs(game:GetDescendants()) do pcall(tag,d) end
game.DescendantAdded:Connect(function(d) pcall(tag,d) end)
game:GetService("RunService").Heartbeat:Connect(function(dt)
	local under=cam.CFrame.Position.Y<0
	local depth=math.max(0,-cam.CFrame.Position.Y)
	local on=player:GetAttribute("SetMusic")~=false
	local target=(not on) and 0 or (under and math.max(0.35,1-depth/300) or 1)
	group.Volume=group.Volume+(target-group.Volume)*math.min(1,dt*1.5)
	eq.HighGain=eq.HighGain+((under and -28 or -3)-eq.HighGain)*math.min(1,dt*3)
	fx.Volume=(player:GetAttribute("SetSFX")==false) and 0 or 1
end)
