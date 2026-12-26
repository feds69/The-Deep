-- Dev tool, the players' side of Dev_TwoPlayer. Waits for its remote and does nothing without it.
local RS, RunService = game.ReplicatedStorage, game:GetService("RunService")
if not RunService:IsStudio() then return end
local ask = RS:WaitForChild("TwoPlayer", 25)
if not ask then return end
local plr = game:GetService("Players").LocalPlayer
local R = RS:WaitForChild("Remotes")
local heard, golden, errs = {}, {}, {}
R:WaitForChild("DistrictEvt").OnClientEvent:Connect(function(kind, data) heard[kind] = data == nil and true or data end)
R:WaitForChild("GoldenEvent").OnClientEvent:Connect(function(m) golden[m.t] = m end)
game:GetService("LogService").MessageOut:Connect(function(m, k) if k == Enum.MessageType.MessageError and not m:find("StudioAccess") and #errs < 8 then errs[#errs + 1] = m:sub(1, 220) end end)
task.spawn(function()
	local t = os.clock()
	while os.clock() - t < 60 do local g = plr.PlayerGui:FindFirstChild("IntroGui") if g and g:FindFirstChild("PlayButton", true) then break end task.wait(0.2) end
	task.wait(1) plr:SetAttribute("TestPlay", true)
end)
local function shown(d) local x = d while x and x ~= plr.PlayerGui do if x:IsA("GuiObject") and not x.Visible then return false end if x:IsA("LayerCollector") and not x.Enabled then return false end x = x.Parent end return true end
ask.OnClientInvoke = function(what, a, b)
	if what == "ready" then return plr:GetAttribute("IntroDone") == true
	elseif what == "district" then return R.District:InvokeServer(a, b)
	elseif what == "heard" then local v = heard[a] heard[a] = nil return type(v) == "table" and (v.name or "yes") or v
	elseif what == "them" then local s = heard.trade_state return s and ("%d pearls, %d corals"):format(s.them.pearls, s.them.items.reef_common or 0) or "nothing"
	elseif what == "window" then local g = plr.PlayerGui:FindFirstChild(a) return g ~= nil and g.Enabled
	elseif what == "seen" then for _, d in plr.PlayerGui:GetDescendants() do if d:IsA("TextLabel") and d.Text:lower():find(a:lower(), 1, true) and shown(d) then return d.Text end end return false
	elseif what == "shout" then for _, d in plr.PlayerGui.EventUI:GetDescendants() do if d:IsA("TextLabel") and d.Text == "Knocked out" then return d.TextTransparency < 0.9 end end return false
	elseif what == "battle" then R.Battle:FireServer(a) return true
	elseif what == "ranked" then local ok, why = R.Ranked:InvokeServer(a) return ok and "ok" or why
	elseif what == "claim" then local ok, got = R.Ranked:InvokeServer("claim") if not ok then return got end local t = {} for k, v in got do t[#t + 1] = k .. "=" .. tostring(v) end table.sort(t) return table.concat(t, " ")
	elseif what == "swing" then R.ArenaSwing:FireServer() return true
	elseif what == "hp" then local m = golden.tally return m and m.hp and ("red %.2f, blue %.2f"):format(m.hp.a or -1, m.hp.b or -1) or "no news"
	elseif what == "pot" then local g = plr.PlayerGui:FindFirstChild("BattleUI") local t = {} for _, d in g and g:GetDescendants() or {} do if d:IsA("TextLabel") and shown(d) and (d.Text:find("^%d+x$") or d.Text:find("^[%d%.]+K?M?$") or d.Text == "Common" or d.Text == "Uncommon" or d.Text == "Rare") then t[#t + 1] = d.Text end end return table.concat(t, " ")
	elseif what == "rows" then local g = plr.PlayerGui:FindFirstChild("BattleScores") local t = {} for _, f in g and g.Panel:GetChildren() or {} do if f:IsA("Frame") then local r = {} for _, d in f:GetChildren() do if d:IsA("TextLabel") then r[#r + 1] = d.Text end end if #r >= 3 then t[#t + 1] = table.concat(r, " ") end end end return table.concat(t, " / ")
	elseif what == "forget" then table.clear(golden) return true
	elseif what == "toastcheck" then
		local K = require(RS.ReefKit) RS:WaitForChild("OpenGearShop"):Fire() task.wait(2)
		local g = plr.PlayerGui:FindFirstChild("GearShopUI") RS.LocalToast:Fire("Test message", "Is it over the header?", Color3.new(1, 1, 1)) task.wait(1.5)
		local card for _, d in plr.PlayerGui.Toasts:GetDescendants() do if d:IsA("TextLabel") and d.Text == "Test message" then card = d.Parent end end
		local p, r = g and g.Panel, "no window or no message"
		if p and card then local a, s, c, z = p.AbsolutePosition, p.AbsoluteSize, card.AbsolutePosition, card.AbsoluteSize r = ("window x %d-%d, header y %d-%d, message x %d-%d y %d-%d"):format(a.X, a.X + s.X, a.Y, a.Y + 66 * s.Y / p.Size.Y.Offset, c.X, c.X + z.X, c.Y, c.Y + z.Y) end
		if K.current then K.current.close() end
		return r
	elseif what == "strips" then
		local g = plr.PlayerGui:FindFirstChild("TradeUI") local d, t = g and g.Panel:FindFirstChild("Deal"), {}
		for _, s in d and d:GetDescendants() or {} do if s:IsA("ScrollingFrame") then
			local c = {} for _, b in s:GetChildren() do if b:IsA("TextButton") then local n, off = b:FindFirstChild("Count"), b:FindFirstChild("Off") c[#c + 1] = b.Name .. (n and " " .. n:FindFirstChildOfClass("TextLabel").Text or " ?") .. (off and off.Visible and " (grey)" or "") .. (b:FindFirstChildWhichIsA("ViewportFrame") and "" or " NO PICTURE") end end
			t[#t + 1] = "[" .. table.concat(c, ", ") .. "]"
		end end
		return table.concat(t, " ")
	elseif what == "golden" then return golden[a]
	elseif what == "shoot" then R.HarpoonFire:FireServer(a) return true
	elseif what == "errors" then return #errs == 0 and "none" or table.concat(errs, " || ") end
end
