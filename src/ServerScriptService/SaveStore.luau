-- SaveStore: loads and saves one player's data safely.
--   * A failed load is never treated as a new player (that used to wipe saves). It retries, then says "failed".
--   * A lock stops two servers writing the same save, so nothing can be copied by trading and then hopping servers.
--   * Saves retry, never overwrite another server's newer save, and keep any fields this version doesn't know about.
local M = {}
M.LockTime = 300 -- a lock older than this was left by a server that crashed

local function delayFor(try, state) return state == "locked" and 4 or math.min(2 ^ try, 8) end

-- returns "ok", data | "new", {} | "failed", reason
function M.load(store, key, me, tries, wait)
	tries = tries or 6
	local why = "no store"
	for try = 1, tries do
		local state, copy
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				state, copy = nil, nil
				if old == nil then
					state, copy = "new", {}
					return { lock = { id = me, t = os.time() } }
				end
				if type(old) ~= "table" then state = "bad" return nil end
				local l = old.lock
				if type(l) == "table" and l.id ~= me and os.time() - (tonumber(l.t) or 0) < M.LockTime and try < tries then
					state = "locked"
					return nil
				end
				state, copy = "ok", old
				old.lock = { id = me, t = os.time() }
				return old
			end)
		end)
		if ok and (state == "ok" or state == "new") then return state, copy end
		why = ok and state or tostring(err)
		if state == "bad" then break end
		if try < tries then wait(delayFor(try, state)) end
	end
	return "failed", why
end

-- known: every field the caller writes itself. release: true when the player is leaving.
-- returns true, or false and the reason
function M.save(store, key, me, data, known, release, tries, wait)
	tries = tries or 4
	local why
	for try = 1, tries do
		local lost = false
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				lost = false
				local out = {}
				if type(old) == "table" then
					local l = old.lock
					if type(l) == "table" and l.id ~= me then lost = true return nil end
					for k, v in old do if k ~= "lock" and not known[k] then out[k] = v end end
				end
				for k, v in data do out[k] = v end
				if not release then out.lock = { id = me, t = os.time() } end
				return out
			end)
		end)
		if ok then
			if lost then return false, "another server has this save" end
			return true
		end
		why = tostring(err)
		if try < tries then wait(delayFor(try)) end
	end
	return false, why
end

return M
