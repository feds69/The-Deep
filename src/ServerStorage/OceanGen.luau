local O={}
local function smooth(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
O.smooth=smooth
O.TRENCH=Vector3.new(0,0,388) O.TRX=36 O.TRZ=28 O.TRDEPTH=-175
function O.base(z)
	if z<175 then return -7-3*smooth((z-145)/30)
	elseif z<340 then
		local t=(z-175)/165
		return -10-28*smooth(t)
	else return -38 end
end
function O.height(x,z)
	local ax=math.abs(x)
	-- outside the reef zone: flat open-sea floor
	local outside=math.max(smooth((ax-112)/14),smooth((z-430)/14),smooth((140-z)/6))
	local h=O.base(z)
	h+=math.noise(x/34,z/34,1.7)*4 + math.noise(x/12,z/12,4.2)*1.2
	-- sand channels (paths through coral)
	local ch=math.abs(math.noise(x/55,z/55,5.5))
	if ch<0.06 then h-=(0.06-ch)/0.06*2.5 end
	-- reef walls framing the sides
	local wall=smooth((ax-78)/24)
	if wall>0 then
		local top=-5+math.noise(x/16,z/16,2.2)*5
		h=h+(top-h)*wall
	end
	-- back wall behind trench
	local back=smooth((z-405)/20)
	if back>0 then h=h+((-6+math.noise(x/16,z/16,3)*4)-h)*back end
	-- trench bowl
	local dx=x/O.TRX local dz=(z-O.TRENCH.Z)/O.TRZ
	local r=math.sqrt(dx*dx+dz*dz)+math.noise(x/14,z/14,8)*0.12
	if r<1 then
		local t=smooth((1-r)/0.85)
		h=h+(O.TRDEPTH-h)*t
	end
	h=h+((-16)-h)*outside
	return h
end
function O.material(x,z,h,slope)
	local M=Enum.Material
	local ax=math.abs(x)
	local dx=x/O.TRX local dz=(z-O.TRENCH.Z)/O.TRZ
	local r=math.sqrt(dx*dx+dz*dz)
	if r<1.05 then return (h<-90) and M.Basalt or M.Slate end
	if ax>112 or z>430 or z<140 then return M.Sand end
	if slope>2.4 or ax>84 or z>402 then return (math.noise(x/14,z/14)>0) and M.Rock or M.Slate end
	return M.Sand
end
return O
