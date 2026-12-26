-- UISound: one sea-themed sound for each thing the interface does, so you can follow it with your eyes closed.
--   hover = small bubble   press = soft knock on wood   open = water rushing up   close = the same water, lower and shorter
--   success = pearl chime with rising notes   fail = two low knocks
-- Rules: at most one "touch" sound (hover/press) and one "result" sound at a time; a result silences the touch;
-- a stronger result is never cut off by a weaker one. The Sound Effects switch in Settings mutes all of it.
local SS=game:GetService("SoundService") local TS=game:GetService("TweenService") local plr=game:GetService("Players").LocalPlayer
local M={}
local DEF={ -- id, volume, pitch, start (s), length (s)
	hover={{9112751536,0.2,1.25,0,0.35}},
	press={{9120917605,0.17,1,0,0.4}},
	open={{9120653862,0.15,1.7,0.6,0.55},{9114175929,0.3,1.1,0,0.5}},
	close={{9120653862,0.1,1.15,0.6,0.35},{9114175929,0.3,0.7,0,0.5}},
	success={{3199238931,0.5,1,0,1.3},{9119982996,0.14,1,0,0.6,0},{9119982996,0.14,1.26,0,0.6,0.08},{9119982996,0.15,1.5,0,0.8,0.16}},
	fail={{9119976843,0.24,0.62,0,0.5},{9119976843,0.24,0.5,0,0.6,0.13}},
}
local RANK={hover=1,press=1,close=2,open=3,success=4,fail=4} local HOLD={close=0.25,open=0.35,success=0.7,fail=0.5}
local group=Instance.new("SoundGroup") group.Name="InterfaceGroup" group.Parent=SS
local function vol() group.Volume=plr:GetAttribute("SetSFX")==false and 0 or 1 end vol() plr:GetAttributeChangedSignal("SetSFX"):Connect(vol)
local voices={} for k,list in pairs(DEF) do voices[k]={} for i,d in ipairs(list) do local s=Instance.new("Sound") s.Name="UI_"..k..i s.SoundId="rbxassetid://"..d[1] s.PlaybackSpeed=d[3] s.SoundGroup=group s.Parent=group voices[k][i]=s end end
local token={} local current={} local since=0 local lastHover=0
local function stop(k,fade) token[k]=(token[k] or 0)+1 for _,s in ipairs(voices[k]) do if s.IsPlaying then if fade then TS:Create(s,TweenInfo.new(0.05),{Volume=0}):Play() else s:Stop() end end end end
M.log={} -- last few plays, for testing
function M.play(k)
	local list=DEF[k] if not list then return end
	local now=os.clock() local lane=RANK[k]==1 and "touch" or "result"
	if lane=="touch" then
		if current.result and now-since<0.12 then return end
		if k=="hover" then if now-lastHover<0.07 or current.touch=="press" and now-(current.touchAt or 0)<0.15 then return end lastHover=now end
	else
		local c=current.result if c and RANK[c]>RANK[k] and now-since<(HOLD[c] or 0) then return end
		if current.touch then stop(current.touch,true) current.touch=nil end
	end
	if current[lane] then stop(current[lane],current[lane]~=k) end
	current[lane]=k if lane=="result" then since=now else current.touchAt=now end
	token[k]=(token[k] or 0)+1 local tk=token[k]
	table.insert(M.log,k) if #M.log>40 then table.remove(M.log,1) end
	for i,d in ipairs(list) do task.delay(d[6] or 0,function()
		if token[k]~=tk then return end local s=voices[k][i] s:Stop() s.Volume=d[2] s.PlaybackSpeed=d[3]*(k=="hover" and 0.95+math.random()*0.1 or 1) s:Play() s.TimePosition=d[4]
		task.delay(d[5],function() if token[k]==tk then TS:Create(s,TweenInfo.new(0.12),{Volume=0}):Play() task.wait(0.13) if token[k]==tk then s:Stop() end end end)
	end) end
end
function M.isFail(col) if typeof(col)~="Color3" then return false end local a=require(script.Parent.DeepUI).CORAL local b=require(script.Parent.UITheme).Coral local function near(x) return x and math.abs(x.R-col.R)+math.abs(x.G-col.G)+math.abs(x.B-col.B)<0.02 end return near(a) or near(b) or near(Color3.fromRGB(255,112,164)) end
return M
