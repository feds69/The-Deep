-- DistrictUI: the parchment windows for every island district (trade, breed, craft, brew, spin, ferry)
-- plus the Coral Rush timer. Same pirate-log look as the Coral Book: leather frame, parchment page, ink text, wax buttons.
local Players=game:GetService("Players")
local RS=game.ReplicatedStorage
local TS=game:GetService("TweenService")
local player=Players.LocalPlayer
local T=require(RS:WaitForChild("UITheme"))
local A=require(RS:WaitForChild("UIAssets"))
local Cat=require(RS:WaitForChild("CoralCatalog"))
local R=RS:WaitForChild("Remotes")
local Fn=R:WaitForChild("District") local Ev=R:WaitForChild("DistrictEvt")
local INK,INK2=Color3.fromRGB(52,32,16),Color3.fromRGB(120,84,50)
local TITLE=Font.new("rbxasset://fonts/families/Fondamento.json",Enum.FontWeight.Bold)
local BODY=Font.new("rbxasset://fonts/families/Merriweather.json",Enum.FontWeight.Bold)
local NUM=Font.new("rbxasset://fonts/families/SpecialElite.json")

local gui=Instance.new("ScreenGui") gui.Name="DistrictUI" gui.ResetOnSpawn=false gui.DisplayOrder=8 gui.IgnoreGuiInset=true gui.Parent=player:WaitForChild("PlayerGui")
local cam=workspace.CurrentCamera
local function label(parent,text,size,font,color,props)
	local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Text=text l.TextSize=size l.FontFace=font or BODY l.TextColor3=color or INK
	l.TextWrapped=true l.TextXAlignment=Enum.TextXAlignment.Left for k,v in pairs(props or {}) do l[k]=v end l.Parent=parent return l
end
local function button(parent,text,col,cb,props)
	local b=Instance.new("TextButton") b.AutoButtonColor=true b.BackgroundColor3=col or T.Coral b.Text=text b.TextSize=17 b.FontFace=TITLE b.TextColor3=T.Cream
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,6) local s=Instance.new("UIStroke",b) s.Color=T.Ink s.Thickness=2 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	for k,v in pairs(props or {}) do b[k]=v end b.Parent=parent
	b.Activated:Connect(cb) return b
end

-- ===== the window =====
local win=Instance.new("Frame") win.Name="Window" win.AnchorPoint=Vector2.new(0.5,0.5) win.Position=UDim2.fromScale(0.5,0.52) win.Size=UDim2.fromOffset(620,440)
win.BackgroundColor3=T.Navy win.Visible=false win.Parent=gui
Instance.new("UICorner",win).CornerRadius=UDim.new(0,10)
do local s=Instance.new("UIStroke",win) s.Color=T.Brass s.Thickness=3 end
local sc=Instance.new("UIScale",win)
local function rescale() local v=cam.ViewportSize sc.Scale=math.clamp(math.min(v.X/1100,v.Y/700),0.6,1.2) end rescale() cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
local page=Instance.new("ImageLabel") page.Name="Page" page.Image=A.BookPaper page.ImageRectOffset=A.PaperRect.page[1] page.ImageRectSize=A.PaperRect.page[2]
page.ScaleType=Enum.ScaleType.Stretch page.BackgroundTransparency=1 page.Position=UDim2.fromOffset(12,12) page.Size=UDim2.new(1,-24,1,-24) page.Parent=win
local title=label(page,"",30,TITLE,INK,{Position=UDim2.fromOffset(22,10),Size=UDim2.new(1,-80,0,40)})
local sub=label(page,"",14,BODY,INK2,{Position=UDim2.fromOffset(24,46),Size=UDim2.new(1,-80,0,20)})
local body=Instance.new("ScrollingFrame") body.BackgroundTransparency=1 body.BorderSizePixel=0 body.Position=UDim2.fromOffset(20,74) body.Size=UDim2.new(1,-40,1,-90)
body.ScrollBarThickness=6 body.ScrollBarImageColor3=INK2 body.AutomaticCanvasSize=Enum.AutomaticSize.Y body.CanvasSize=UDim2.new() body.Parent=page
local close=button(win,"X",T.CoralDark,function() win.Visible=false end,{Size=UDim2.fromOffset(36,36),Position=UDim2.new(1,-30,0,-6)})
local current
local function clear() for _,c in ipairs(body:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end end
local list=Instance.new("UIListLayout",body) list.Padding=UDim.new(0,8) list.SortOrder=Enum.SortOrder.LayoutOrder
local function row(h) local f=Instance.new("Frame") f.BackgroundColor3=Color3.fromRGB(226,200,152) f.BackgroundTransparency=0.35 f.Size=UDim2.new(1,-10,0,h) f.LayoutOrder=#body:GetChildren() f.Parent=body
	Instance.new("UICorner",f).CornerRadius=UDim.new(0,6) local s=Instance.new("UIStroke",f) s.Color=INK2 s.Transparency=0.5 return f end
local function open(kind,t,s) current=kind title.Text=t sub.Text=s clear() win.Visible=true
	win.Size=UDim2.fromOffset(600,420) TS:Create(win,TweenInfo.new(0.18,Enum.EasingStyle.Back),{Size=UDim2.fromOffset(620,440)}):Play() end
local function toast(t) local l=label(gui,t,18,TITLE,T.Cream,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,150),Size=UDim2.fromOffset(520,34),TextXAlignment=Enum.TextXAlignment.Center,BackgroundTransparency=0.15,BackgroundColor3=T.Deep})
	Instance.new("UICorner",l).CornerRadius=UDim.new(0,8) local s=Instance.new("UIStroke",l) s.Color=T.Brass s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border task.delay(3,function() l:Destroy() end) end
local function fmtTime(s) s=math.max(0,math.floor(s)) if s>=3600 then return string.format("%dh %02dm",s//3600,(s%3600)//60) end return string.format("%d:%02d",s//60,s%60) end
local function rarityColor(r) local x=Cat.Rarities[r] return x and x.color:Lerp(INK,0.35) or INK end
local function myCorals(filter)
	local out={} local inv=player:FindFirstChild("Inventory") if not inv then return out end
	for _,v in ipairs(inv:GetChildren()) do local sp=Cat.ById[v.Name] if sp and v.Value>0 and (not filter or filter(sp)) then table.insert(out,{sp=sp,n=v.Value}) end end
	table.sort(out,function(a,b) local ra,rb=Cat.Rarities[a.sp.rarity].order,Cat.Rarities[b.sp.rarity].order if ra~=rb then return ra<rb end return a.sp.name<b.sp.name end)
	return out
end

-- ===== Breeding =====
local function showBreed()
	open("breed","Breeding Lab","Pair two Book corals of the same rarity. 1 in 4 grow up a rarity.")
	local until_=player:GetAttribute("S_BreedUntil") or 0
	if until_>0 then
		local r=row(90) local l=label(r,"",18,TITLE,INK,{Position=UDim2.fromOffset(14,8),Size=UDim2.new(1,-180,0,30)})
		label(r,"Your "..(player:GetAttribute("S_BreedRarity") or "").." pair is growing in the tank.",14,BODY,INK2,{Position=UDim2.fromOffset(14,40),Size=UDim2.new(1,-180,0,40)})
		local b=button(r,"Collect",T.Coral,function()
			local ok,res=Fn:InvokeServer("breed_collect")
			if ok then toast((res.upgraded and "It grew up! " or "Hatched: ")..res.name.." ("..res.rarity..")") showBreed() else toast(res) end
		end,{Size=UDim2.fromOffset(130,44),Position=UDim2.new(1,-146,0.5,-22)})
		task.spawn(function() while current=="breed" and win.Visible and l.Parent do local left=until_-os.time() l.Text=left>0 and ("Ready in "..fmtTime(left)) or "Ready to collect!" b.Visible=left<=0 task.wait(0.5) end end)
		return
	end
	local picked={}
	local hint=label(row(40),"Pick the first coral.",16,BODY,INK,{Position=UDim2.fromOffset(14,0),Size=UDim2.new(1,-28,1,0)})
	local corals=myCorals(function(sp) return sp.book~=false end)
	if #corals==0 then hint.Text="You have no Book corals in your bag. Dive and mine some first!" return end
	for _,c in ipairs(corals) do
		local r=row(46)
		label(r,c.sp.name,17,TITLE,rarityColor(c.sp.rarity),{Position=UDim2.fromOffset(14,4),Size=UDim2.new(0.6,0,0,22)})
		label(r,c.sp.rarity.."  ·  x"..c.n,13,NUM,INK2,{Position=UDim2.fromOffset(14,24),Size=UDim2.new(0.6,0,0,18)})
		button(r,"Pick",T.Blue,function()
			if #picked==1 and Cat.ById[picked[1]].rarity~=c.sp.rarity then toast("Both corals must be "..Cat.ById[picked[1]].rarity) return end
			if #picked==1 and picked[1]==c.sp.id and c.n<2 then toast("You need two of that coral") return end
			table.insert(picked,c.sp.id)
			if #picked==1 then hint.Text="First: "..c.sp.name..". Now pick a second "..c.sp.rarity.." coral."
			else local ok,res=Fn:InvokeServer("breed",picked[1],picked[2]) if ok then toast("Into the tank! Ready in "..fmtTime(res)) else toast(res) end showBreed() end
		end,{Size=UDim2.fromOffset(90,34),Position=UDim2.new(1,-104,0.5,-17)})
	end
end

-- ===== Crafting / Brewing =====
local function showRecipes(kind)
	local ok,data=Fn:InvokeServer("recipes") if not ok then toast(data) return end
	if kind=="craft" then open("craft","The Workbench","Turn plain coral into gear that stays with you forever.")
	else open("brew","The Cauldron","Brew timed potions from plain coral. They stack time if you brew again.") end
	for _,r in ipairs(data[kind]) do
		local rw=row(96)
		label(rw,r.name,20,TITLE,INK,{Position=UDim2.fromOffset(14,6),Size=UDim2.new(0.62,0,0,26)})
		label(rw,r.desc,13,BODY,INK2,{Position=UDim2.fromOffset(14,32),Size=UDim2.new(0.62,0,0,18)})
		local parts={} for _,c in ipairs(r.cost) do table.insert(parts,c.n.." "..c.name.." ("..c.have..")") end
		table.insert(parts,r.pearls.." pearls")
		label(rw,"Needs: "..table.concat(parts,", "),12,NUM,INK,{Position=UDim2.fromOffset(14,54),Size=UDim2.new(0.66,0,0,36)})
		local state=kind=="craft" and (r.level.."/"..r.max) or (r.left>0 and ("Active "..fmtTime(r.left)) or "")
		label(rw,state,14,NUM,T.CoralDark,{Position=UDim2.new(1,-150,0,8),Size=UDim2.fromOffset(136,20),TextXAlignment=Enum.TextXAlignment.Right})
		button(rw,kind=="craft" and "Craft" or "Brew",T.Coral,function()
			local ok2,res=Fn:InvokeServer(kind,r.id) toast(ok2 and (res.." done!") or res) if ok2 then showRecipes(kind) end
		end,{Size=UDim2.fromOffset(120,40),Position=UDim2.new(1,-134,1,-50)})
	end
end

-- ===== Daily spin =====
local function showSpin()
	local ok,info=Fn:InvokeServer("spin_info") if not ok then return end
	open("spin","The Daily Wheel","One free spin every day. Prizes grow with your pick.")
	local holder=Instance.new("Frame") holder.BackgroundTransparency=1 holder.Size=UDim2.new(1,-10,0,300) holder.Parent=body
	local wheel=Instance.new("Frame") wheel.AnchorPoint=Vector2.new(0.5,0.5) wheel.Position=UDim2.new(0.32,0,0.5,0) wheel.Size=UDim2.fromOffset(250,250) wheel.BackgroundColor3=Color3.fromRGB(230,206,160) wheel.Parent=holder
	Instance.new("UICorner",wheel).CornerRadius=UDim.new(1,0) do local s=Instance.new("UIStroke",wheel) s.Color=T.Ink s.Thickness=4 end
	local n=#info.labels local cols={T.Coral,Color3.fromRGB(60,120,130),Color3.fromRGB(196,150,72),Color3.fromRGB(110,80,140)}
	for i,lb in ipairs(info.labels) do
		local ang=(i-1)*360/n
		local spoke=Instance.new("Frame") spoke.AnchorPoint=Vector2.new(0.5,1) spoke.Position=UDim2.fromScale(0.5,0.5) spoke.Size=UDim2.new(0,64,0.5,-6) spoke.Rotation=ang spoke.BackgroundTransparency=1 spoke.Parent=wheel
		local chip=Instance.new("TextLabel") chip.AnchorPoint=Vector2.new(0.5,0) chip.Position=UDim2.fromScale(0.5,0) chip.Size=UDim2.fromOffset(78,26) chip.BackgroundColor3=cols[(i-1)%#cols+1]
		chip.Text=lb chip.TextScaled=true chip.FontFace=TITLE chip.TextColor3=T.Cream chip.Parent=spoke Instance.new("UICorner",chip).CornerRadius=UDim.new(0,5)
	end
	local hub=Instance.new("Frame",wheel) hub.AnchorPoint=Vector2.new(0.5,0.5) hub.Position=UDim2.fromScale(0.5,0.5) hub.Size=UDim2.fromOffset(40,40) hub.BackgroundColor3=T.Brass Instance.new("UICorner",hub).CornerRadius=UDim.new(1,0)
	local arrow=label(holder,"▼",34,TITLE,T.CoralDark,{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.32,0,0.5,-118),Size=UDim2.fromOffset(40,36),TextXAlignment=Enum.TextXAlignment.Center})
	local msg=label(holder,"",18,TITLE,INK,{Position=UDim2.new(0.6,0,0.2,0),Size=UDim2.new(0.38,0,0,90)})
	local btn
	btn=button(holder,"SPIN",T.Coral,function()
		btn.Visible=false
		local ok2,res=Fn:InvokeServer("spin")
		if not ok2 then btn.Visible=true msg.Text=type(res)=="number" and ("Next spin in "..fmtTime(res)) or res return end
		-- land the chip for res.index under the arrow (arrow at the top = rotation 0)
		local target=360*5-(res.index-1)*360/n
		local tw=TS:Create(wheel,TweenInfo.new(4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Rotation=target}) tw:Play() tw.Completed:Wait()
		msg.Text="You won "..res.text.."!" toast("Daily Wheel: "..res.text)
	end,{Position=UDim2.new(0.6,0,0.6,0),Size=UDim2.fromOffset(170,52)})
	if info.wait>0 then btn.Visible=false task.spawn(function() local t0=os.clock() while current=="spin" and win.Visible do local l=info.wait-(os.clock()-t0) if l<=0 then btn.Visible=true msg.Text="Your spin is ready!" break end msg.Text="Next free spin in\n"..fmtTime(l) task.wait(1) end end)
	else msg.Text="Your free spin is ready!" end
end

-- ===== sailing fade =====
function sail(dest)
	local f=Instance.new("Frame") f.Size=UDim2.fromScale(1,1) f.BackgroundColor3=Color3.fromRGB(8,20,30) f.BackgroundTransparency=1 f.ZIndex=50 f.Parent=gui
	local l=label(f,dest,34,TITLE,T.Cream,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,TextTransparency=1,ZIndex=51})
	TS:Create(f,TweenInfo.new(0.8),{BackgroundTransparency=0}):Play() TS:Create(l,TweenInfo.new(0.8),{TextTransparency=0}):Play()
	task.delay(2.2,function() TS:Create(f,TweenInfo.new(0.9),{BackgroundTransparency=1}):Play() TS:Create(l,TweenInfo.new(0.9),{TextTransparency=1}):Play() task.delay(1,function() f:Destroy() end) end)
end

-- ===== Ferry =====
local function showFerry()
	local ok,info=Fn:InvokeServer("ferry")
	open("ferry","Ferry to Reef II","The captain won't sail until you've proven yourself on the First Reef.")
	local function req(text,done) local r=row(48) label(r,(done and "✓  " or "○  ")..text,18,TITLE,done and Color3.fromRGB(46,110,60) or INK,{Position=UDim2.fromOffset(16,0),Size=UDim2.new(1,-30,1,0)}) end
	req("Chart all of Page I in the Coral Book",info.page1)
	req("Reach Level 25  (you are "..info.level..")",info.level>=25)
	local ready=info.page1 and info.level>=25
	local r=row(90) label(r,ready and "The Lagoon is an atoll full of Lagoon Coral and every colour of Reef Coral. A rowboat on the cay brings you home." or "Finish these and the captain will sail you to Reef II, The Lagoon.",15,BODY,INK2,{Position=UDim2.fromOffset(16,10),Size=UDim2.new(1,-180,1,-20)})
	if ready then button(r,"Set sail",T.Coral,function()
		local ok2,err=Fn:InvokeServer("ferry_go") if not ok2 then toast(err) return end
		win.Visible=false sail("Reef II · The Lagoon")
	end,{Size=UDim2.fromOffset(140,44),Position=UDim2.new(1,-156,0.5,-22)}) end
end

-- ===== Trading =====
local trade={open=false,offer={pearls=0,items={}},state=nil}
local renderTrade
local function sendOffer() Fn:InvokeServer("trade_set",trade.offer) end
renderTrade=function()
	open("trade","Trading Ledger","Both sides tick Ready to swap. Changing an offer un-ticks both.")
	local st=trade.state if not st then return end
	local function side(who,mine)
		local r=row(120)
		label(r,(mine and "You give" or (who.name.." gives"))..(who.ready and "   ✓ READY" or ""),18,TITLE,who.ready and Color3.fromRGB(46,110,60) or INK,{Position=UDim2.fromOffset(14,6),Size=UDim2.new(1,-28,0,24)})
		local parts={} if who.pearls>0 then table.insert(parts,who.pearls.." pearls") end
		for id,n in pairs(who.items) do table.insert(parts,n.."x "..(Cat.ById[id] and Cat.ById[id].name or id)) end
		label(r,#parts>0 and table.concat(parts,", ") or "(nothing yet)",14,NUM,INK2,{Position=UDim2.fromOffset(14,34),Size=UDim2.new(1,-28,0,80)})
	end
	side(st.me,true) side(st.them,false)
	local ctrl=row(56)
	local box=Instance.new("TextBox") box.PlaceholderText="pearls" box.Text=tostring(trade.offer.pearls) box.FontFace=NUM box.TextSize=16 box.TextColor3=INK box.BackgroundColor3=T.Cream box.Size=UDim2.fromOffset(110,36) box.Position=UDim2.fromOffset(12,10) box.Parent=ctrl
	box.FocusLost:Connect(function() trade.offer.pearls=math.max(0,math.floor(tonumber(box.Text) or 0)) sendOffer() end)
	button(ctrl,"Ready",Color3.fromRGB(56,120,70),function() Fn:InvokeServer("trade_ready") end,{Size=UDim2.fromOffset(110,36),Position=UDim2.new(1,-250,0,10)})
	button(ctrl,"Cancel",T.CoralDark,function() Fn:InvokeServer("trade_cancel") end,{Size=UDim2.fromOffset(110,36),Position=UDim2.new(1,-128,0,10)})
	label(row(28),"Add corals from your bag:",15,TITLE,INK,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-24,1,0)})
	for _,c in ipairs(myCorals()) do
		local r=row(40) local inOffer=trade.offer.items[c.sp.id] or 0
		label(r,c.sp.name.."  x"..c.n..(inOffer>0 and ("   (offering "..inOffer..")") or ""),15,BODY,rarityColor(c.sp.rarity),{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-200,1,0)})
		button(r,"+1",T.Blue,function() trade.offer.items[c.sp.id]=math.min(c.n,inOffer+1) sendOffer() end,{Size=UDim2.fromOffset(50,30),Position=UDim2.new(1,-120,0.5,-15)})
		button(r,"−1",T.Blue,function() trade.offer.items[c.sp.id]=math.max(0,inOffer-1) sendOffer() end,{Size=UDim2.fromOffset(50,30),Position=UDim2.new(1,-62,0.5,-15)})
	end
end
local function showTradeLobby()
	if trade.open then renderTrade() return end
	local ok,list=Fn:InvokeServer("trade_list")
	open("trade","Trading Ledger","Swap corals and pearls with another diver in the Plaza.")
	if not ok or #list==0 then label(row(60),"No other divers in the Plaza right now. Trading needs two players standing here.",15,BODY,INK2,{Position=UDim2.fromOffset(14,0),Size=UDim2.new(1,-28,1,0)}) return end
	for _,p in ipairs(list) do
		local r=row(48) label(r,p.name..(p.busy and "  (busy)" or ""),18,TITLE,INK,{Position=UDim2.fromOffset(14,0),Size=UDim2.new(1,-170,1,0)})
		if not p.busy then button(r,"Ask to trade",T.Coral,function() local ok2,err=Fn:InvokeServer("trade_req",p.uid) toast(ok2 and ("Asked "..p.name.." to trade") or err) end,{Size=UDim2.fromOffset(140,34),Position=UDim2.new(1,-152,0.5,-17)}) end
	end
end
-- invite popup
local function invitePopup(from)
	local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(0.5,0) f.Position=UDim2.new(0.5,0,0,190) f.Size=UDim2.fromOffset(420,96) f.BackgroundColor3=T.Navy f.Parent=gui
	Instance.new("UICorner",f).CornerRadius=UDim.new(0,8) do local s=Instance.new("UIStroke",f) s.Color=T.Brass s.Thickness=2 end
	label(f,from.name.." wants to trade with you",18,TITLE,T.Cream,{Position=UDim2.fromOffset(16,8),Size=UDim2.new(1,-32,0,30)})
	button(f,"Accept",Color3.fromRGB(56,120,70),function() f:Destroy() local ok,err=Fn:InvokeServer("trade_accept",from.uid) if not ok then toast(err) end end,{Size=UDim2.fromOffset(120,36),Position=UDim2.fromOffset(16,48)})
	button(f,"Decline",T.CoralDark,function() f:Destroy() end,{Size=UDim2.fromOffset(120,36),Position=UDim2.fromOffset(146,48)})
	task.delay(20,function() if f.Parent then f:Destroy() end end)
end

-- ===== Coral Rush HUD =====
local rushL=label(gui,"",22,TITLE,T.Cream,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,206),Size=UDim2.fromOffset(460,40),TextXAlignment=Enum.TextXAlignment.Center,BackgroundColor3=T.Deep,BackgroundTransparency=0.15,Visible=false})
Instance.new("UICorner",rushL).CornerRadius=UDim.new(0,8) do local s=Instance.new("UIStroke",rushL) s.Color=T.Coral s.Thickness=2 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border end
local rushScore,rushEnd=0,0
local inQueue=false

Ev.OnClientEvent:Connect(function(kind,data)
	if kind=="open" then
		if data=="breed" then showBreed() elseif data=="craft" or data=="brew" then showRecipes(data) elseif data=="spin" then showSpin()
		elseif data=="ferry" then showFerry() elseif data=="trade" then showTradeLobby() end
	elseif kind=="sail" then sail(data=="home" and "Home · The Island" or "Reef II · The Lagoon")
	elseif kind=="trade_invite" then invitePopup(data)
	elseif kind=="trade_open" then trade.open=true trade.offer={pearls=0,items={}}
	elseif kind=="trade_state" then trade.state=data if trade.open then renderTrade() end
	elseif kind=="trade_end" then trade.open=false trade.state=nil if current=="trade" then win.Visible=false end toast(data)
	elseif kind=="rush_lobby" then
		inQueue=table.find(data.players,player.DisplayName)~=nil
		if inQueue and data.state=="idle" then rushL.Visible=true rushL.Text="Coral Rush: waiting for players ("..#data.players.."/"..data.need..")"
		elseif not inQueue and data.state=="idle" then rushL.Visible=false end
	elseif kind=="rush_count" then rushL.Visible=true rushL.Text="Coral Rush starts in "..data
	elseif kind=="rush_start" then rushScore=0 rushEnd=os.clock()+data rushL.Visible=true
		task.spawn(function() while os.clock()<rushEnd do rushL.Text="CORAL RUSH  ·  "..rushScore.." corals  ·  "..math.ceil(rushEnd-os.clock()).."s" task.wait(0.2) end end)
	elseif kind=="rush_score" then rushScore=data
	elseif kind=="rush_end" then rushEnd=0
		open("rush","Coral Rush results","Pearls are already in your purse.")
		for i,e in ipairs(data) do local r=row(40) label(r,i..".  "..e.name.."   "..e.score.." corals",17,TITLE,i==1 and T.CoralDark or INK,{Position=UDim2.fromOffset(14,0),Size=UDim2.new(0.7,0,1,0)})
			label(r,"+"..e.prize,16,NUM,INK2,{Position=UDim2.new(0.7,0,0,0),Size=UDim2.new(0.28,0,1,0),TextXAlignment=Enum.TextXAlignment.Right}) end
		task.delay(1,function() rushL.Visible=false end)
	end
end)
