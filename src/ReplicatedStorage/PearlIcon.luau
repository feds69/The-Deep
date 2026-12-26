-- Shared pearl currency look: iridescent coral pearl (slowly shimmering) + heavy gold number font.
local RunService=game:GetService("RunService")
local M={}
M.PRICE=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy)
local live={}
local function new(c,p,props) local o=Instance.new(c) for k,v in pairs(props or {}) do o[k]=v end o.Parent=p return o end
local function round(o) new("UICorner",o,{CornerRadius=UDim.new(1,0)}) end
function M.pearl(parent,px,props)
	local p=new("Frame",nil,{Name="Pearl",Size=UDim2.fromOffset(px,px),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.08,ZIndex=7})
	for k,v in pairs(props or {}) do p[k]=v end
	round(p)
	local z=p.ZIndex
	local g=new("UIGradient",p,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,95,140)),ColorSequenceKeypoint.new(0.25,Color3.fromRGB(255,170,110)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(175,120,255)),ColorSequenceKeypoint.new(0.75,Color3.fromRGB(80,225,235)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,225,140))}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.5,0.12),NumberSequenceKeypoint.new(1,0)})})
	local rim=new("UIStroke",p,{Color=Color3.fromRGB(255,240,250),Thickness=math.max(1,px/18),Transparency=0.15})
	local rg=new("UIGradient",rim,{Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(255,170,200))})
	local core=new("Frame",p,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.55,0.58),Size=UDim2.fromScale(0.62,0.62),BackgroundColor3=Color3.fromRGB(255,120,170),BackgroundTransparency=0.6,ZIndex=z+1}) round(core)
	local sh=new("Frame",p,{Position=UDim2.fromScale(0.2,0.16),Size=UDim2.fromScale(0.3,0.22),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.05,Rotation=-30,ZIndex=z+2}) round(sh)
	local dot=new("Frame",p,{Position=UDim2.fromScale(0.62,0.66),Size=UDim2.fromScale(0.12,0.12),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.35,ZIndex=z+2}) round(dot)
	p.Parent=parent
	live[g]=rg
	return p
end
function M.gold(lbl)
	lbl.FontFace=M.PRICE lbl.TextColor3=Color3.new(1,1,1)
	new("UIGradient",lbl,{Name="Gold",Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,250,225)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,214,110)),ColorSequenceKeypoint.new(1,Color3.fromRGB(240,150,60))})})
	local st=new("UIStroke",lbl,{Color=Color3.fromRGB(70,30,10),Thickness=1.5}) st.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
	return lbl
end
function M.fmt(n) n=math.floor(n) if n>=1e6 then return (string.format("%.2f",n/1e6):gsub("%.?0+$","")).."M" elseif n>=1e4 then return (string.format("%.1f",n/1e3):gsub("%.0$","")).."K" end
	local s=tostring(n) return (s:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
if RunService:IsClient() then RunService.RenderStepped:Connect(function()
	local t=os.clock()
	for g,rg in pairs(live) do if g.Parent then g.Rotation=(t*40)%360 g.Offset=Vector2.new(math.sin(t*1.3)*0.15,0) rg.Rotation=(-t*60)%360 else live[g]=nil end end
end) end
return M
