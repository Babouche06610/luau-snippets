--!strict
--[[
RateLimiter: ignores players who call a RemoteEvent too fast.
An exploiter can fire your remotes thousands of times per second. This is the
first thing to put at the top of each one, on the server.

	local limiter = RateLimiter.new(5, 1)   -- 5 calls per second
	remote.OnServerEvent:Connect(function(player)
		if not limiter:Allow(player) then
			return
		end
	end)
]]

local RateLimiter = {}
RateLimiter.__index = RateLimiter

-- `clock` gives the time in seconds. Leave it empty, except in tests.
function RateLimiter.new(calls: number, seconds: number, clock: (() -> number)?)
	local time = clock or os.clock
	return setmetatable({
		_calls = calls,
		_seconds = seconds,
		_clock = time,
		_players = {},
		_nextSweep = time() + 60,
	}, RateLimiter)
end

-- Each player has a bucket of tokens that slowly fills up. One call, one token.
function RateLimiter.Allow(self: any, key: any): boolean
	local now = self._clock()
	if now >= self._nextSweep then -- once a minute, forget the players whose bucket is full again
		self._nextSweep = now + 60
		for player, old in self._players do
			if now - old.at >= self._seconds then
				self._players[player] = nil
			end
		end
	end
	local bucket = self._players[key]
	if not bucket then
		bucket = { tokens = self._calls, at = now }
		self._players[key] = bucket
	end
	local filled = bucket.tokens + (now - bucket.at) * self._calls / self._seconds
	bucket.tokens = math.min(self._calls, filled)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

return RateLimiter
