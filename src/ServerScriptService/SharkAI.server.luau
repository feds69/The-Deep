-- Hostile shark: patrols the trench, hunts nearby swimmers, bites, retreats.
-- Caves are safe: the shark is confined to the open shaft.
local Players=game:GetService("Players") local RunService=game:GetService("RunService")
local R=game.ReplicatedStorage:WaitForChild("Remotes")
local shark=workspace:WaitForChild("Ocean"):WaitForChild("Shark")
local BOX={xmin=-32,xmax=32,zmin=186,zmax=282,ymin=-226,ymax=-104} -- the Deep Trench and below; the two zones above it are safe
local DETECT,LOSE,BITE=42,70,6.5
local PATROL_SPEED,CHASE_SPEED=8,15.5
local DMG,BITE_CD=22,1.8
local terrainOnly=RaycastParams.new() terrainOnly.FilterType=Enum.RaycastFilterType.Include terrainOnly.FilterDescendantsInstances={workspace.Terrain} terrainOnly.IgnoreWater=true
local pos=shark:GetPivot().Position
local look=Vector3.new(0,0,1)
local state,target,stateT="patrol",nil,0
local wp
local alerted={}
local function clampBox(p) return Vector3.new(math.clamp(p.X,BOX.xmin,BOX.xmax),math.clamp(p.Y,BOX.ymin,BOX.ymax),math.clamp(p.Z,BOX.zmin,BOX.zmax)) end
local function newWaypoint()
	return Vector3.new(math.random(BOX.xmin,BOX.xmax),math.random(BOX.ymin+10,BOX.ymax-6),math.random(BOX.zmin,BOX.zmax))
end
wp=newWaypoint()
local function validTarget(plr)
	local c=plr.Character local h=c and c:FindFirstChildOfClass("Humanoid") local r=c and c:FindFirstChild("HumanoidRootPart")
	if not h or not r or h.Health<=0 or plr:GetAttribute("SharkRepel") then return end
	local ts=plr:GetAttribute("TutorialStep") if ts and ts~="done" then return end -- leave new players alone during the tutorial
	local p=r.Position
	-- must be inside the open shaft (not hiding in a cave) and underwater
	if p.Y>-97 or p.X<BOX.xmin-3 or p.X>BOX.xmax+3 or p.Z<BOX.zmin-3 or p.Z>BOX.zmax+3 then return end
	return r,h
end
local function los(a,b) return workspace:Raycast(a,b-a,terrainOnly)==nil end
local t,sentAt=0,-1
RunService.Heartbeat:Connect(function(dt)
	t+=dt stateT+=dt
	local goal,speed
	if state=="patrol" then
		speed=PATROL_SPEED goal=wp
		if (wp-pos).Magnitude<6 then wp=newWaypoint() end
		-- look for prey
		local best,bd=nil,DETECT
		for _,plr in ipairs(Players:GetPlayers()) do local r=validTarget(plr) if r then local d=(r.Position-pos).Magnitude if d<bd and los(pos,r.Position) then best,bd=plr,d end end end
		if best then state="chase" target=best stateT=0
			if not alerted[best] or os.clock()-alerted[best]>15 then alerted[best]=os.clock() R.SharkFX:FireClient(best,"chase") end end
	elseif state=="chase" then
		speed=CHASE_SPEED
		local r,h if target then r,h=validTarget(target) end
		if not r or (r.Position-pos).Magnitude>LOSE or stateT>14 then state="patrol" target=nil wp=newWaypoint()
		else
			goal=r.Position
			if (r.Position-(pos+look*3)).Magnitude<BITE then
				h:TakeDamage(DMG)
				r.AssemblyLinearVelocity=(r.Position-pos).Unit*45+Vector3.new(0,15,0)
				R.SharkFX:FireClient(target,"bite")
				state="retreat" stateT=0
				wp=clampBox(pos-(r.Position-pos).Unit*30)
			end
		end
	elseif state=="retreat" then
		speed=PATROL_SPEED*1.4 goal=wp
		if stateT>BITE_CD then state=target and "chase" or "patrol" stateT=0 end
	end
	goal=goal or wp
	local want=(goal-pos) if want.Magnitude<0.1 then want=look end want=want.Unit
	-- turn smoothly
	local turn=(state=="chase") and 2.6 or 1.2
	look=(look:Lerp(want,math.clamp(dt*turn,0,1))).Unit
	pos=clampBox(pos+look*speed*dt)
	-- players only get where it is and where it looks, 10 times a second. SeaCreatures (client) draws the smooth swimming.
	if t-sentAt>=0.1 then sentAt=t shark:SetAttribute("At",pos) shark:SetAttribute("Look",look) shark:SetAttribute("Chasing",state=="chase") end
end)
