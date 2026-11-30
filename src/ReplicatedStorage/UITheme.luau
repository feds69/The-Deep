-- THE DEEP UI THEME v2: ocean blues with coral accents
local T={}
local C3=Color3.fromRGB
-- House style (30 Nov): "sea-worn pirate log with bioluminescent glow". Same keys as before so every window re-skins:
-- leather panels, brass/ink outlines, wax-red actions, cyan glow accent. Old navy/brass values: ServerStorage.UI_v1_Backup.UITheme
T.Ink=C3(30,18,10)       -- outlines (dark tar)
T.Navy=C3(62,40,24)      -- panel base (sea-worn leather)
T.Blue=C3(104,70,40)     -- panel top (lighter leather)
T.Deep=C3(38,24,14)
T.Aqua=C3(77,234,255)    -- bioluminescent accent / primary action
T.Coral=C3(168,42,40)    -- wax red
T.CoralDark=C3(118,26,26)
T.Cream=C3(250,236,206)  -- parchment
T.Sand=C3(84,56,32)      -- inner rows (kept name for compatibility)
T.Teal=T.Aqua
T.Sun=C3(255,206,92)
T.Air=C3(92,214,255)
T.Health=C3(255,96,104)
T.Muted=C3(210,188,150)
T.Brass=C3(206,160,82)
T.Font=Font.new("rbxasset://fonts/families/Fondamento.json")
T.Body=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)
T.Icons={Pearl="rbxassetid://129716615912735"}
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
local TweenService=game:GetService("TweenService")
function T.corner(p,r) local c=Instance.new("UICorner",p) c.CornerRadius=UDim.new(0,r or 14) return c end
function T.stroke(p,th,col,tr) local s=Instance.new("UIStroke",p) s.Thickness=th or 3 s.Color=col or T.Ink s.Transparency=tr or 0 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.LineJoinMode=Enum.LineJoinMode.Round return s end
function T.gradient(p,top,bot,rot) local g=Instance.new("UIGradient",p) g.Color=ColorSequence.new(top,bot) g.Rotation=rot or 90 return g end
-- panel: dark lip shadow + gradient body + aqua inner rim
function T.card(parent,size,pos,anchor,color,radius,flat)
	radius=radius or 16
	local holder=Instance.new("Frame") holder.Name="Holder" holder.BackgroundTransparency=1 holder.Size=size holder.Position=pos holder.AnchorPoint=anchor or Vector2.zero holder.Parent=parent
	local sh=Instance.new("Frame",holder) sh.Name="Shadow" sh.Size=UDim2.fromScale(1,1) sh.Position=UDim2.fromOffset(0,5) sh.BackgroundColor3=T.Ink sh.BorderSizePixel=0 T.corner(sh,radius) sh.BackgroundTransparency=0.15
	local c=Instance.new("Frame",holder) c.Name="Card" c.Size=UDim2.fromScale(1,1) c.BackgroundColor3=Color3.new(1,1,1) c.BorderSizePixel=0 T.corner(c,radius) T.stroke(c,3)
	local base=color or T.Navy
	if flat then c.BackgroundColor3=base else
		local h,s,v=base:ToHSV()
		T.gradient(c,Color3.fromHSV(h,math.max(0,s-0.08),math.min(1,v+0.16)),base,90) end
	local gl=Instance.new("Frame",c) gl.Name="Gloss" gl.BackgroundColor3=Color3.new(1,1,1) gl.BorderSizePixel=0 gl.Size=UDim2.new(1,0,0.5,0) gl.ZIndex=c.ZIndex T.corner(gl,radius)
	local gg=Instance.new("UIGradient",gl) gg.Rotation=90 gg.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.84),NumberSequenceKeypoint.new(1,1)})
	local rim=Instance.new("Frame",c) rim.Name="Rim" rim.BackgroundTransparency=1 rim.Size=UDim2.new(1,-6,1,-6) rim.Position=UDim2.fromOffset(3,3) T.corner(rim,radius-3)
	T.stroke(rim,2,Color3.new(1,1,1),0.82)
	return holder,c
end
function T.text(parent,txt,size,col,font)
	local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Text=txt l.TextSize=size or 20 l.TextColor3=col or Color3.new(1,1,1) l.FontFace=font or T.Font l.Parent=parent return l
end
function T.title(parent,txt,size,col)
	local l=T.text(parent,txt,size,col or Color3.new(1,1,1)) local s=Instance.new("UIStroke",l) s.Thickness=math.max(2,(size or 20)/9) s.Color=T.Ink s.LineJoinMode=Enum.LineJoinMode.Round return l
end
function T.fancyTitle(parent,txt,size)
	local l=T.title(parent,txt,size) local g=Instance.new("UIGradient",l) g.Rotation=90 g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(196,236,255)) return l
end
function T.bar(parent,size,pos,col,label)
	local bg=Instance.new("Frame") bg.Size=size bg.Position=pos bg.BackgroundColor3=T.Ink bg.BorderSizePixel=0 bg.Parent=parent T.corner(bg,99)
	local inner=Instance.new("Frame",bg) inner.Name="Track" inner.Size=UDim2.new(1,-8,1,-8) inner.Position=UDim2.fromOffset(4,4) inner.BackgroundColor3=T.Deep inner.BorderSizePixel=0 inner.ClipsDescendants=true T.corner(inner,99)
	local fill=Instance.new("Frame",inner) fill.Name="Fill" fill.Size=UDim2.fromScale(1,1) fill.BackgroundColor3=Color3.new(1,1,1) fill.BorderSizePixel=0 T.corner(fill,99)
	local h,s,v=col:ToHSV() T.gradient(fill,Color3.fromHSV(h,math.max(0,s-0.15),math.min(1,v+0.12)),Color3.fromHSV(h,math.min(1,s+0.05),v*0.85),90)
	local shine=Instance.new("Frame",fill) shine.Size=UDim2.new(1,-12,0.28,0) shine.Position=UDim2.new(0,6,0.14,0) shine.BackgroundColor3=Color3.new(1,1,1) shine.BackgroundTransparency=0.55 shine.BorderSizePixel=0 T.corner(shine,99)
	local lbl=T.title(bg,label or "",16) lbl.Size=UDim2.fromScale(1,1) lbl.ZIndex=3
	return bg,fill,lbl
end
-- icon badges drawn from shapes (swap for Forge art when available)
local function circ(parent,sz,pos,col,z) local c=Instance.new("Frame",parent) c.AnchorPoint=Vector2.new(0.5,0.5) c.Size=sz c.Position=pos c.BackgroundColor3=col c.BorderSizePixel=0 c.ZIndex=z or 5 T.corner(c,999) return c end
function T.icon(parent,kind,size)
	local f=Instance.new("Frame") f.BackgroundTransparency=1 f.Size=UDim2.fromOffset(size,size) f.Parent=parent
	if T.Images[kind] then local im=Instance.new("ImageLabel",f) im.Name="Img" im.BackgroundTransparency=1 im.Size=UDim2.fromScale(1.12,1.12) im.Position=UDim2.fromScale(-0.06,-0.06) im.Image=T.Images[kind] im.ZIndex=6 im.ScaleType=Enum.ScaleType.Fit return f end
	local W=Color3.new(1,1,1)
	if kind=="pearl" then
		if T.Icons.Pearl and not T.Icons.Pearl:find("PEARL_ID") then local im=Instance.new("ImageLabel",f) im.BackgroundTransparency=1 im.Size=UDim2.fromScale(1.15,1.15) im.Position=UDim2.fromScale(-0.075,-0.075) im.Image=T.Icons.Pearl im.ZIndex=6 return f end
		local p=circ(f,UDim2.fromScale(0.82,0.82),UDim2.fromScale(0.5,0.5),C3(246,242,255)) T.stroke(p,2.5) T.gradient(p,C3(255,255,255),C3(206,214,246),45)
		circ(f,UDim2.fromScale(0.24,0.24),UDim2.fromScale(0.36,0.34),W,6)
	elseif kind=="air" then
		for _,d in ipairs({{0.42,0.6,0.62},{0.76,0.32,0.34},{0.74,0.78,0.22}}) do local b=circ(f,UDim2.fromScale(d[3],d[3]),UDim2.fromScale(d[1],d[2]),T.Air) T.stroke(b,2.5) T.gradient(b,C3(190,242,255),T.Air,45) circ(b,UDim2.fromScale(0.3,0.3),UDim2.fromScale(0.34,0.32),W,6) end
	elseif kind=="heart" then
		local a=circ(f,UDim2.fromScale(0.5,0.5),UDim2.fromScale(0.34,0.36),T.Health) local b=circ(f,UDim2.fromScale(0.5,0.5),UDim2.fromScale(0.66,0.36),T.Health)
		local d=Instance.new("Frame",f) d.AnchorPoint=Vector2.new(0.5,0.5) d.Size=UDim2.fromScale(0.5,0.5) d.Position=UDim2.fromScale(0.5,0.56) d.Rotation=45 d.BackgroundColor3=T.Health d.BorderSizePixel=0 d.ZIndex=5 T.corner(d,4)
		for _,x in ipairs({a,b,d}) do T.stroke(x,2.5) end circ(f,UDim2.fromScale(0.16,0.16),UDim2.fromScale(0.3,0.3),W,7)
	elseif kind=="shop" then
		local body=Instance.new("Frame",f) body.AnchorPoint=Vector2.new(0.5,0) body.Position=UDim2.fromScale(0.5,0.42) body.Size=UDim2.fromScale(0.7,0.46) body.BackgroundColor3=T.Cream body.BorderSizePixel=0 body.ZIndex=5 T.corner(body,4) T.stroke(body,2.5)
		for i=0,3 do local s=Instance.new("Frame",f) s.Position=UDim2.fromScale(0.1+i*0.2,0.18) s.Size=UDim2.fromScale(0.2,0.28) s.BackgroundColor3=(i%2==0) and T.Coral or T.Cream s.BorderSizePixel=0 s.ZIndex=6 T.corner(s,6) T.stroke(s,2) end
		circ(f,UDim2.fromScale(0.18,0.18),UDim2.fromScale(0.5,0.66),C3(246,242,255),7)
	elseif kind=="bag" then
		local body=Instance.new("Frame",f) body.AnchorPoint=Vector2.new(0.5,0.5) body.Position=UDim2.fromScale(0.5,0.6) body.Size=UDim2.fromScale(0.74,0.6) body.BackgroundColor3=C3(44,140,220) body.BorderSizePixel=0 body.ZIndex=5 T.corner(body,8) T.stroke(body,2.5)
		local flap=Instance.new("Frame",f) flap.AnchorPoint=Vector2.new(0.5,0) flap.Position=UDim2.fromScale(0.5,0.28) flap.Size=UDim2.fromScale(0.74,0.3) flap.BackgroundColor3=C3(30,110,190) flap.BorderSizePixel=0 flap.ZIndex=6 T.corner(flap,8) T.stroke(flap,2.5)
		local buckle=Instance.new("Frame",f) buckle.AnchorPoint=Vector2.new(0.5,0.5) buckle.Position=UDim2.fromScale(0.5,0.56) buckle.Size=UDim2.fromScale(0.18,0.16) buckle.BackgroundColor3=T.Coral buckle.BorderSizePixel=0 buckle.ZIndex=7 T.corner(buckle,3) T.stroke(buckle,2)
		local strap=Instance.new("Frame",f) strap.AnchorPoint=Vector2.new(0.5,0.5) strap.Position=UDim2.fromScale(0.5,0.22) strap.Size=UDim2.fromScale(0.44,0.18) strap.BackgroundTransparency=1 strap.ZIndex=4 T.corner(strap,99) T.stroke(strap,3,T.Coral)
	elseif kind=="gear" then
		for k=0,7 do local t=Instance.new("Frame",f) t.AnchorPoint=Vector2.new(0.5,0.5) t.Position=UDim2.fromScale(0.5,0.5) t.Size=UDim2.fromScale(0.2,0.92) t.Rotation=k*22.5 t.BackgroundColor3=C3(176,132,82) t.BorderSizePixel=0 t.ZIndex=4 T.corner(t,4) T.stroke(t,2) end
		local r=circ(f,UDim2.fromScale(0.66,0.66),UDim2.fromScale(0.5,0.5),C3(150,104,60)) T.stroke(r,2.5)
		local h=circ(f,UDim2.fromScale(0.3,0.3),UDim2.fromScale(0.5,0.5),T.Sun,6) T.stroke(h,2)
	elseif kind=="paw" or kind=="pets" then
		local sh=circ(f,UDim2.fromScale(0.62,0.5),UDim2.fromScale(0.5,0.6),C3(44,170,150)) T.stroke(sh,2.5)
		for _,d in ipairs({{0.36,0.54},{0.6,0.48},{0.5,0.72}}) do circ(sh,UDim2.fromScale(0.22,0.26),UDim2.fromScale(d[1],d[2]),C3(120,230,200),6) end
		local hd=circ(f,UDim2.fromScale(0.3,0.3),UDim2.fromScale(0.5,0.26),C3(120,220,180)) T.stroke(hd,2.5)
		circ(hd,UDim2.fromScale(0.2,0.2),UDim2.fromScale(0.34,0.42),T.Ink,7) circ(hd,UDim2.fromScale(0.2,0.2),UDim2.fromScale(0.66,0.42),T.Ink,7)
	elseif kind=="pick" then
		local h=Instance.new("Frame",f) h.AnchorPoint=Vector2.new(0.5,0.5) h.Position=UDim2.fromScale(0.5,0.55) h.Size=UDim2.fromScale(0.14,0.8) h.Rotation=-40 h.BackgroundColor3=C3(150,104,60) h.BorderSizePixel=0 h.ZIndex=5 T.corner(h,4) T.stroke(h,2)
		local hd=Instance.new("Frame",f) hd.AnchorPoint=Vector2.new(0.5,0.5) hd.Position=UDim2.fromScale(0.62,0.34) hd.Size=UDim2.fromScale(0.78,0.16) hd.Rotation=50 hd.BackgroundColor3=C3(206,220,232) hd.BorderSizePixel=0 hd.ZIndex=6 T.corner(hd,99) T.stroke(hd,2.5)
		f:SetAttribute("Tint",true) hd.Name="Head"
	elseif kind=="goggles" then
		local strap=Instance.new("Frame",f) strap.AnchorPoint=Vector2.new(0.5,0.5) strap.Position=UDim2.fromScale(0.5,0.5) strap.Size=UDim2.fromScale(0.95,0.14) strap.BackgroundColor3=T.Blue strap.BorderSizePixel=0 strap.ZIndex=4 T.corner(strap,99) T.stroke(strap,2)
		for _,x in ipairs({0.32,0.68}) do local l=circ(f,UDim2.fromScale(0.4,0.4),UDim2.fromScale(x,0.5),C3(150,230,255)) l.Name="Lens" T.stroke(l,3,T.Coral) circ(l,UDim2.fromScale(0.3,0.3),UDim2.fromScale(0.32,0.3),Color3.new(1,1,1),6) end
	elseif kind=="shard" then
		local g=Instance.new("Frame",f) g.Name="Gem" g.AnchorPoint=Vector2.new(0.5,0.5) g.Position=UDim2.fromScale(0.5,0.5) g.Size=UDim2.fromScale(0.58,0.58) g.Rotation=45 g.BackgroundColor3=T.Coral g.BorderSizePixel=0 g.ZIndex=5 T.corner(g,6) T.stroke(g,2.5)
		local hi=Instance.new("Frame",g) hi.Position=UDim2.fromScale(0.16,0.16) hi.Size=UDim2.fromScale(0.3,0.3) hi.BackgroundColor3=Color3.new(1,1,1) hi.BackgroundTransparency=0.3 hi.BorderSizePixel=0 hi.ZIndex=6 T.corner(hi,3)
	elseif kind=="depth" then
		local d=circ(f,UDim2.fromScale(0.92,0.92),UDim2.fromScale(0.5,0.5),C3(214,176,96)) T.stroke(d,3)
		local face=circ(d,UDim2.fromScale(0.78,0.78),UDim2.fromScale(0.5,0.5),T.Blue,6) T.gradient(face,C3(60,150,230),C3(14,60,130),90)
		for k=0,10 do local t=Instance.new("Frame",face) t.AnchorPoint=Vector2.new(0.5,1) t.Position=UDim2.fromScale(0.5,0.5) t.Size=UDim2.new(0,2,0.46,0) t.Rotation=-135+k*27 t.BackgroundTransparency=1 t.ZIndex=7
			local tick=Instance.new("Frame",t) tick.Size=UDim2.new(1,0,0.2,0) tick.BackgroundColor3=Color3.new(1,1,1) tick.BorderSizePixel=0 tick.ZIndex=7 end
		local needle=Instance.new("Frame",face) needle.Name="Needle" needle.AnchorPoint=Vector2.new(0.5,1) needle.Position=UDim2.fromScale(0.5,0.5) needle.Size=UDim2.new(0,4,0.4,0) needle.BackgroundTransparency=1 needle.ZIndex=8 needle.Rotation=-135
		local nb=Instance.new("Frame",needle) nb.Size=UDim2.fromScale(1,1) nb.BackgroundColor3=T.Coral nb.BorderSizePixel=0 nb.ZIndex=8 T.corner(nb,99)
		circ(face,UDim2.fromScale(0.18,0.18),UDim2.fromScale(0.5,0.5),T.Cream,9)
	end
	return f
end
function T.badge(parent,size,pos,col,kind)
	local b=Instance.new("Frame") b.Size=UDim2.fromOffset(size,size) b.Position=pos b.AnchorPoint=Vector2.new(0.5,0.5) b.BackgroundColor3=T.Navy b.BorderSizePixel=0 b.Parent=parent b.ZIndex=4 T.corner(b,999) T.stroke(b,3) T.gradient(b,T.Blue,T.Deep,90)
	local ic=T.icon(b,kind=="heart" and "heart" or kind,math.floor(size*0.72)) ic.AnchorPoint=Vector2.new(0.5,0.5) ic.Position=UDim2.fromScale(0.5,0.5)
	return b
end
-- chunky button with lip
function T.button(parent,txt,size,pos,col)
	col=col or T.Coral
	local holder=Instance.new("Frame") holder.Name="Holder" holder.BackgroundTransparency=1 holder.Size=size holder.Position=pos holder.Parent=parent
	local h,s,v=col:ToHSV()
	local lip=Instance.new("Frame",holder) lip.Name="Lip" lip.Size=UDim2.fromScale(1,1) lip.Position=UDim2.fromOffset(0,4) lip.BackgroundColor3=Color3.fromHSV(h,math.min(1,s+0.1),v*0.62) lip.BorderSizePixel=0 T.corner(lip,12) T.stroke(lip,3)
	local card=Instance.new("Frame",holder) card.Name="Card" card.Size=UDim2.fromScale(1,1) card.BackgroundColor3=Color3.new(1,1,1) card.BorderSizePixel=0 T.corner(card,12) T.stroke(card,3)
	local grad=T.gradient(card,Color3.fromHSV(h,math.max(0,s-0.12),math.min(1,v+0.1)),col,90)
	local shine=Instance.new("Frame",card) shine.Size=UDim2.new(1,-14,0.3,0) shine.Position=UDim2.new(0,7,0.1,0) shine.BackgroundColor3=Color3.new(1,1,1) shine.BackgroundTransparency=0.72 shine.BorderSizePixel=0 T.corner(shine,99)
	local b=Instance.new("TextButton",card) b.BackgroundTransparency=1 b.Size=UDim2.fromScale(1,1) b.Text="" b.AutoButtonColor=false b.ZIndex=10
	local l=T.title(card,txt,18) l.Size=UDim2.fromScale(1,1) l.ZIndex=9
	local sc=Instance.new("UIScale",holder)
	b.MouseEnter:Connect(function() TweenService:Create(sc,TweenInfo.new(0.14,Enum.EasingStyle.Back),{Scale=1.06}):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(sc,TweenInfo.new(0.14),{Scale=1}):Play() card.Position=UDim2.fromOffset(0,0) end)
	b.MouseButton1Down:Connect(function() card.Position=UDim2.fromOffset(0,3) TweenService:Create(sc,TweenInfo.new(0.08),{Scale=0.97}):Play() end)
	b.MouseButton1Up:Connect(function() card.Position=UDim2.fromOffset(0,0) TweenService:Create(sc,TweenInfo.new(0.18,Enum.EasingStyle.Back),{Scale=1.06}):Play() end)
	card.ClipsDescendants=true
	local sweep=Instance.new("Frame",card) sweep.Name="Shine" sweep.BackgroundColor3=Color3.new(1,1,1) sweep.BackgroundTransparency=0.55 sweep.BorderSizePixel=0 sweep.Size=UDim2.new(0,18,2,0) sweep.AnchorPoint=Vector2.new(0.5,0.5) sweep.Position=UDim2.new(-0.3,0,0.5,0) sweep.Rotation=20 sweep.ZIndex=8
	task.spawn(function() while holder.Parent do task.wait(2.5+math.random()*3) if not holder.Parent then break end sweep.Position=UDim2.new(-0.3,0,0.5,0) TweenService:Create(sweep,TweenInfo.new(0.6,Enum.EasingStyle.Quad),{Position=UDim2.new(1.3,0,0.5,0)}):Play() end end)
	b.MouseButton1Click:Connect(function() local s=game.ReplicatedStorage:FindFirstChild("SFX") s=s and s:FindFirstChild("Click") if s then local c=s:Clone() c.Parent=workspace.CurrentCamera c:Play() game.Debris:AddItem(c,1) end end)
	local function setColor(c) local hh,ss,vv=c:ToHSV() grad.Color=ColorSequence.new(Color3.fromHSV(hh,math.max(0,ss-0.12),math.min(1,vv+0.1)),c) lip.BackgroundColor3=Color3.fromHSV(hh,math.min(1,ss+0.1),vv*0.62) end
	return holder,b,l,card,setColor
end

-- ===== Dive-gear identity: brass portholes + enamel nameplates =====
T.Brass=Color3.fromRGB(222,178,98) T.BrassDark=Color3.fromRGB(132,92,40)
local function disc(parent,size,col,z)
	local d=Instance.new("Frame") d.AnchorPoint=Vector2.new(0.5,0.5) d.Position=UDim2.fromScale(0.5,0.5) d.Size=size d.BackgroundColor3=col d.BorderSizePixel=0 d.ZIndex=z or 4
	local c=Instance.new("UICorner",d) c.CornerRadius=UDim.new(1,0) d.Parent=parent return d
end
function T.porthole(parent,accent,size)
	size=size or 94
	local f=Instance.new("Frame") f.Name="Porthole" f.BackgroundTransparency=1 f.AnchorPoint=Vector2.new(0.5,0.5) f.Position=UDim2.fromScale(0.5,0.5) f.Size=UDim2.fromOffset(size,size) f.ZIndex=4 f.Parent=parent
	local ring=disc(f,UDim2.fromScale(1,1),Color3.new(1,1,1),4)
	local rg=Instance.new("UIGradient",ring) rg.Rotation=55 rg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,232,170)),ColorSequenceKeypoint.new(0.45,T.Brass),ColorSequenceKeypoint.new(1,T.BrassDark)})
	local st=Instance.new("UIStroke",ring) st.Thickness=2 st.Color=Color3.fromRGB(70,46,18)
	local water=disc(f,UDim2.new(1,-16,1,-16),Color3.new(1,1,1),5) water.Name="Water" ring.Name="Ring"
	local wg=Instance.new("UIGradient",water) wg.Rotation=90 wg.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,accent:Lerp(Color3.new(1,1,1),0.15)),ColorSequenceKeypoint.new(0.55,accent:Lerp(Color3.fromRGB(10,40,80),0.6)),ColorSequenceKeypoint.new(1,Color3.fromRGB(6,22,48))})
	local ws=Instance.new("UIStroke",water) ws.Thickness=2 ws.Color=Color3.fromRGB(60,40,16) ws.Transparency=0.2
	-- glass glint
	local glint=Instance.new("Frame",water) glint.BackgroundColor3=Color3.new(1,1,1) glint.BackgroundTransparency=0.72 glint.BorderSizePixel=0 glint.Size=UDim2.fromScale(0.42,0.16) glint.Position=UDim2.fromScale(0.16,0.14) glint.Rotation=-28 glint.ZIndex=5
	Instance.new("UICorner",glint).CornerRadius=UDim.new(1,0)
	-- rivets
	local r=size/2-4
	for i=0,7 do
		local a=math.rad(i*45+22.5)
		local v=Instance.new("Frame",f) v.AnchorPoint=Vector2.new(0.5,0.5) v.Size=UDim2.fromOffset(6,6) v.Position=UDim2.new(0.5,math.cos(a)*r,0.5,math.sin(a)*r) v.BackgroundColor3=Color3.fromRGB(255,236,180) v.BorderSizePixel=0 v.ZIndex=5
		Instance.new("UICorner",v).CornerRadius=UDim.new(1,0) local vs=Instance.new("UIStroke",v) vs.Thickness=1 vs.Color=T.BrassDark
	end
	return f
end
function T.nameplate(parent,text,accent)
	local p=Instance.new("Frame") p.Name="Nameplate" p.AnchorPoint=Vector2.new(0.5,0) p.Position=UDim2.new(0.5,0,0,-30) p.Size=UDim2.fromOffset(330,62) p.BackgroundColor3=Color3.new(1,1,1) p.BorderSizePixel=0 p.ZIndex=40 p.Parent=parent
	Instance.new("UICorner",p).CornerRadius=UDim.new(0,14)
	local g=Instance.new("UIGradient",p) g.Rotation=90 g.Color=ColorSequence.new(Color3.fromRGB(30,64,120),Color3.fromRGB(12,30,64))
	local st=Instance.new("UIStroke",p) st.Thickness=4 st.Color=T.Brass st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	local inner=Instance.new("Frame",p) inner.BackgroundTransparency=1 inner.Size=UDim2.new(1,-12,1,-12) inner.Position=UDim2.fromOffset(6,6) inner.ZIndex=40
	Instance.new("UICorner",inner).CornerRadius=UDim.new(0,9) local is=Instance.new("UIStroke",inner) is.Thickness=1 is.Color=T.Brass is.Transparency=0.55
	for _,x in ipairs({14,-14}) do
		local v=Instance.new("Frame",p) v.AnchorPoint=Vector2.new(0.5,0.5) v.Position=UDim2.new(x>0 and 0 or 1,x,0.5,0) v.Size=UDim2.fromOffset(9,9) v.BackgroundColor3=T.Brass v.BorderSizePixel=0 v.ZIndex=41
		Instance.new("UICorner",v).CornerRadius=UDim.new(1,0) local vs=Instance.new("UIStroke",v) vs.Thickness=1 vs.Color=T.BrassDark
	end
	local bar=Instance.new("Frame",p) bar.AnchorPoint=Vector2.new(0.5,1) bar.Position=UDim2.new(0.5,0,1,-9) bar.Size=UDim2.new(0.42,0,0,3) bar.BackgroundColor3=accent or T.Coral bar.BorderSizePixel=0 bar.ZIndex=41
	Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
	local l=Instance.new("TextLabel",p) l.BackgroundTransparency=1 l.Size=UDim2.new(1,0,1,-6) l.Font=Enum.Font.FredokaOne l.TextSize=30 l.Text=text l.TextColor3=Color3.fromRGB(255,244,224) l.ZIndex=42
	local ls=Instance.new("UIStroke",l) ls.Thickness=3 ls.Color=Color3.fromRGB(8,20,44)
	return p
end
return T
