-- Depth barriers: a red sheet at the top of each zone. You can only pass if your goggles reach that zone.
-- Locked sheets are solid for you (client-side collision) and you get pushed back up if you slip past.
-- Unlocked sheets fade out for you. Players in the tutorial (and admins with BypassDepth) pass freely.
local Players=game:GetService("Players") local RS=game.ReplicatedStorage local RunService=game:GetService("RunService")
local plr=Players.LocalPlayer
local folder=workspace:WaitForChild("Ocean"):WaitForChild("DepthBarriers")
local toast=RS:WaitForChild("LocalToast")
local REACH={basic=0,clear=1,reef=2,glow=3,abyssal=4} -- how many barriers each pair of goggles opens
local function inReef(p) return p.X>-175 and p.X<220 and p.Z>35 and p.Z<470 end
local function exempt()
	local s=plr:GetAttribute("TutorialStep")
	return (s~=nil and s~="done") or plr:GetAttribute("BypassDepth")==true
end
local function locked(b)
	if exempt() then return false end
	local r=REACH[plr:GetAttribute("Goggles") or "basic"] or 0
	return (b:GetAttribute("Order") or 1)>r
end
local lastToast=0
local deep=0 -- how long you've been far below a locked sheet
local function refresh()
	for _,b in ipairs(folder:GetChildren()) do
		local lock=locked(b)
		for _,p in ipairs(b:GetChildren()) do if p:IsA("BasePart") then
			p.CanCollide=lock and p.Name=="Sheet"
			p.LocalTransparencyModifier=lock and 0 or 1
		end end
	end
end
plr:GetAttributeChangedSignal("Goggles"):Connect(refresh)
plr:GetAttributeChangedSignal("TutorialStep"):Connect(refresh)
plr:GetAttributeChangedSignal("BypassDepth"):Connect(refresh)
refresh()
RunService.Heartbeat:Connect(function(dt)
	local c=plr.Character local h=c and c:FindFirstChild("HumanoidRootPart") if not h then return end
	local p=h.Position if not inReef(p) then return end
	local list=folder:GetChildren() table.sort(list,function(a,b) return (a:GetAttribute("Order") or 0)<(b:GetAttribute("Order") or 0) end)
	for _,b in ipairs(list) do
		if locked(b) then
			local line=-(b:GetAttribute("Depth") or 0)
			-- far below the sheet means a teleport (first dive, ferry): the reason can arrive a moment later, so wait before pushing
			if p.Y<line-10 then deep+=dt if deep<1.5 then break end else deep=0 end
			if p.Y<line+2.5 then
				local v=h.AssemblyLinearVelocity
				if p.Y<line+1 then c:PivotTo(CFrame.new(p.X,line+3,p.Z)*(h.CFrame-h.Position)) end
				if v.Y<0 then h.AssemblyLinearVelocity=Vector3.new(v.X,8,v.Z) end
				if os.clock()-lastToast>3 then lastToast=os.clock()
					toast:Fire("Too deep!","You need "..(b:GetAttribute("NeedLabel") or "better goggles").." to go deeper.",Color3.fromRGB(255,70,70)) end
			end
			break -- the highest locked barrier is the one that matters
		end
	end
end)
