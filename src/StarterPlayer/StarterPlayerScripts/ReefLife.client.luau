-- ReefLife: sunbeams in the shallows and small schools of fish. Only your own screen draws them, and only while you are under water.
local RS=game:GetService("ReplicatedStorage") local Run=game:GetService("RunService") local UIS=game:GetService("UserInputService") local plr=game:GetService("Players").LocalPlayer local cam=workspace.CurrentCamera
local V=Vector3.new local kit=RS:WaitForChild("ReefFish") local F=Instance.new("Folder") F.Name="ReefLife"
local function light() return plr:GetAttribute("SetLowGfx")==true or (UIS.TouchEnabled and not UIS.MouseEnabled) end
-- sunbeams
local rnd=Random.new(5) local beams={}
for i=1,14 do
	local a,d=i*2.4,rnd:NextNumber(4,46) local top=V(math.cos(a)*d,-0.5,245+math.sin(a)*d) local len=rnd:NextNumber(26,46)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=Vector3.one p.CFrame=CFrame.new(top) p.Parent=F
	local a0,a1=Instance.new("Attachment",p),Instance.new("Attachment",p) a1.Position=V(-len*0.32,-len,len*0.12)
	local b=Instance.new("Beam") b.Attachment0=a0 b.Attachment1=a1 b.FaceCamera=true b.Width0=rnd:NextNumber(2,4) b.Width1=rnd:NextNumber(7,13) b.LightEmission=1 b.LightInfluence=0 b.Color=ColorSequence.new(Color3.fromRGB(206,250,255)) b.Segments=1 b.Parent=p beams[i]={b=b,o=i*1.7,w=rnd:NextNumber(0.10,0.2)}
end
-- schools: each circles its own spot, nose first, and swims out of the way of the diver. {middle, radius, kind (ReefFish), how many, size}
local SCHOOLS={{V(-22,-15,226),12,1,11,0.8},{V(24,-20,262),14,2,7,1.1},{V(-6,-28,284),16,3,8,1},{V(14,-12,214),9,1,10,0.75},{V(-26,-34,262),12,5,6,1.2},{V(20,-58,236),14,6,6,1.15},{V(-18,-76,258),14,3,8,1},
	{V(8,-17,240),4,4,4,0.7},{V(-14,-22,244),17,5,3,1.35},
	{V(0,-10,-840),24,1,12,0.8},{V(-30,-9,-815),14,2,7,1.1},{V(34,-9,-862),15,3,8,1},{V(12,-8,-800),10,5,5,1.2}} -- the last four live in the lagoon
local schools={}
for i,c in SCHOOLS do
	local S={at=c[1],parts={},fish={},cf={},box=Instance.new("Folder")} S.box.Name="School"..i schools[i]=S
	for k=1,light() and math.ceil(c[4]*0.6) or c[4] do
		local q=kit:WaitForChild("Fish"..c[3]):Clone() q.Size*=c[5]*rnd:NextNumber(0.85,1.15) q.Parent=S.box S.parts[k]=q
		S.fish[k]={r=c[2]+rnd:NextNumber(-2.5,2.5),a=k*0.19+rnd:NextNumber(-0.06,0.06),y=rnd:NextNumber(-2.2,2.2),sp=(i%2==0 and 1 or -1)*(0.16+0.02*(i%3)),w=rnd:NextNumber(0,6),push=V(0,0,0)}
	end
end
local SHY=8 -- studs of room a fish keeps from the diver and the camera
local function away(p,from) local d=p-from local m=d.Magnitude if m<SHY and m>0.05 then return d*((SHY-m)/m) end return V(0,0,0) end
local acc=0
Run.RenderStepped:Connect(function(dt)
	local eye=cam.CFrame.Position local under=eye.Y<0.3 and math.abs(eye.X)<200
	if under~=(F.Parent~=nil) then F.Parent=under and workspace or nil end
	if not under then return end
	acc+=dt if acc<(light() and 1/20 or 1/60) then return end
	local step=math.min(acc*4,1) acc=0
	local t=os.clock() local root=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") local me=root and root.Position or eye
	for _,S in schools do
		local near=(S.at-eye).Magnitude<150
		if near~=(S.box.Parent~=nil) then S.box.Parent=near and F or nil end
		if near then
			for i,f in S.fish do
				local a=f.a*(f.sp>0 and 1 or -1)*1.6+t*f.sp local p=S.at+V(math.cos(a)*f.r,f.y+math.sin(t*0.7+f.w)*0.8,math.sin(a)*f.r)
				f.push=f.push:Lerp(away(p+f.push,me)+away(p+f.push,eye)+f.push*0.9,step) p+=f.push
				local n=V(-math.sin(a),math.cos(t*0.7+f.w)*0.12,math.cos(a))*(f.sp>0 and 1 or -1)+f.push*0.06
				S.cf[i]=CFrame.lookAt(p,p+n)*CFrame.Angles(0,math.sin(t*7+f.w)*0.16,0)
			end
			workspace:BulkMoveTo(S.parts,S.cf,Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	for _,b in beams do local k=b.w*(0.7+0.3*math.sin(t*0.5+b.o)) b.b.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1-k),NumberSequenceKeypoint.new(0.35,1-k*0.7),NumberSequenceKeypoint.new(1,1)}) end
end)
