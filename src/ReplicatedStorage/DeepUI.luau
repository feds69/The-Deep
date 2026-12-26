-- DeepUI: small helpers under ReefKit (make an instance, tween it, play a sound) and the list of gear models used as pictures.
local RS=game:GetService("ReplicatedStorage") local TS=game:GetService("TweenService")
local M={}
M.SHELL=Color3.fromRGB(246,238,228) M.CORAL=Color3.fromRGB(255,138,122)
-- gear id = {model in GearModels, how far to turn it}
M.GEAR={coral={"coral_pick",20},shell={"shell_pick",20},pearl={"pearl_pick",20},abyss={"abyss_pick",20},song={"song_pick",20},trident={"trident",20},
	basic={"snorkel",200},clear={"clear_goggles",200},reef={"reef_visor",200},glow={"glow_goggles",200},abyssal={"abyssal_helmet_a",15},abyssal2={"abyssal_helmet_b",75},
	pouch={"mesh_pouch",28},net={"net_bag",28},satchel={"satchel",15},brass={"brass_pack",200},hauler={"deep_hauler",195}}
function M.new(c,p,props) local o=Instance.new(c) for k,v in pairs(props or {}) do o[k]=v end o.Parent=p return o end
-- for testing: with the ReplicatedStorage attribute TestStill set, everything jumps straight to where its animation would end
local STUDIO=game:GetService("RunService"):IsStudio()
function M.tw(o,t,p,s,d) if STUDIO and RS:GetAttribute("TestStill") then for k,v in p do o[k]=v end end local x=TS:Create(o,TweenInfo.new(t,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),p) x:Play() return x end
function M.text(p,str,size,color,props)
	local t=M.new("TextLabel",nil,{BackgroundTransparency=1,Text=str,TextSize=size,TextColor3=color or M.SHELL,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Bold),TextXAlignment=Enum.TextXAlignment.Left})
	for k,v in pairs(props or {}) do t[k]=v end t.Parent=p return t
end
function M.ui(k) require(RS:WaitForChild("UISound")).play(k) end
function M.sfx(n) if n=="Buy" then M.ui("success") return elseif n=="Click" then return end local s=RS:FindFirstChild("SFX") and RS.SFX:FindFirstChild(n) if s then local c=s:Clone() c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,2) end end
function M.click() end -- UISoundClient gives every button its press sound
return M
