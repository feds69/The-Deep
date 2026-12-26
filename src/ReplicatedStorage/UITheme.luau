-- UITheme: icon pictures and the few colours that aren't in ReefKit. Menus are built with ReefKit.
local T={}
local C3=Color3.fromRGB
T.Ink=C3(13,38,54) T.Aqua=C3(94,200,196) T.Coral=C3(255,138,122) T.Cream=C3(246,238,228) T.Health=C3(255,138,122) T.Muted=C3(180,197,206)
T.Images={
 harpoon="rbxassetid://90600165205061", -- kind -> rbxassetid (Deep icon art)
	air="rbxassetid://126032379893109",
	bag="rbxassetid://106764162420752",
	goggles="rbxassetid://101151720634305",
	heart="rbxassetid://104983223858223",
	op_chest="rbxassetid://104136549072215",
	op_helmet="rbxassetid://125647226100456",
	op_pouch="rbxassetid://138641416868971",
	op_trident="rbxassetid://89310214442683",
	pass_2x="rbxassetid://118337761238784",
	pass_shark="rbxassetid://95903024664432",
	pass_tank="rbxassetid://117435108905625",
	pass_vip="rbxassetid://100458806052995",
	pets="rbxassetid://103159481672286",
	pick="rbxassetid://91700775157724",
	settings="rbxassetid://137016894162333",
	shard_abyss="rbxassetid://79068130803156",
	shard_glow="rbxassetid://114963449793504",
	shard_reef="rbxassetid://105376511033922",
	shard_twilight="rbxassetid://70440300801898",
	store="rbxassetid://124409289202936",
}
T.Images.pick_coral="rbxassetid://110464703289645"
T.Images.pick_trident="rbxassetid://129029237057720"
T.Images.pick_shell="rbxassetid://78220745487107"
T.Images.goggles_basic="rbxassetid://88713238010430"
T.Images.shop=T.Images.store T.Images.gear=T.Images.settings T.Images.paw=T.Images.pets T.Images.shard=T.Images.shard_reef
function T.corner(p,r) local c=Instance.new("UICorner",p) c.CornerRadius=UDim.new(0,r or 14) return c end
function T.gradient(p,top,bot,rot) local g=Instance.new("UIGradient",p) g.Color=ColorSequence.new(top,bot) g.Rotation=rot or 90 return g end
function T.icon(parent,kind,size)
	local f=Instance.new("Frame") f.BackgroundTransparency=1 f.Size=UDim2.fromOffset(size,size) f.Parent=parent
	local im=Instance.new("ImageLabel",f) im.Name="Img" im.BackgroundTransparency=1 im.Size=UDim2.fromScale(1.12,1.12) im.Position=UDim2.fromScale(-0.06,-0.06) im.Image=T.Images[kind] or "" im.ZIndex=6 im.ScaleType=Enum.ScaleType.Fit
	return f
end
return T
