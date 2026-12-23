--!strict
--[[
Cooldown: stops something from being used too often, for each player.

	local cooldown = Cooldown.new(3)
	if cooldown:Try(player) then
		-- fire the weapon
	else
		print("wait", cooldown:Left(player))
	end

Players who leave are forgotten without you doing anything.
]]

local Cooldown = {}
Cooldown.__index = Cooldown

-- `clock` gives the time in seconds. Leave it empty, except in tests.
function Cooldown.new(seconds: number, clock: (() -> number)?)
	local time = clock or os.clock
	return setmetatable({ _seconds = seconds, _clock = time, _ready = {}, _nextSweep = time() + 60 }, Cooldown)
end

-- True if it can be used now, and starts the wait.
function Cooldown.Try(self: any, key: any): boolean
	if self:Left(key) > 0 then
		return false
	end
	local now = self._clock()
	self._ready[key] = now + self._seconds
	if now >= self._nextSweep then -- once a minute, forget the waits that are over
		self._nextSweep = now + 60
		for other, ready in self._ready do
			if ready <= now then
				self._ready[other] = nil
			end
		end
	end
	return true
end

function Cooldown.Left(self: any, key: any): number
	return math.max(0, (self._ready[key] or 0) - self._clock())
end

function Cooldown.Reset(self: any, key: any)
	self._ready[key] = nil
end

return Cooldown
