--!strict
--[[
Spring: natural movement for cameras, UI and weapons. Unlike a tween, you can
change the goal in the middle and nothing jumps.

	local spring = Spring.new(0)          -- also works with Vector3, Vector2...
	spring.Goal = 100
	RunService.RenderStepped:Connect(function(dt)
		frame.Rotation = spring:Step(dt)
	end)

Speed: how fast. Damping: 1 stops without bouncing, 0.3 bounces a lot.
]]

local Spring = {}
Spring.__index = Spring

function Spring.new(start: any, speed: number?, damping: number?)
	return setmetatable({
		Position = start,
		Velocity = start * 0,
		Goal = start,
		Speed = speed or 12,
		Damping = damping or 1,
	}, Spring)
end

-- Uses the exact solution, so it gives the same result at 30 or 240 frames per second.
function Spring.Step(self: any, dt: number): any
	local d, w = self.Damping, self.Speed
	local offset, velocity = self.Position - self.Goal, self.Velocity
	local fade = math.exp(-d * w * dt)

	if d >= 1 then -- no bounce (above 1 is treated as 1)
		fade = math.exp(-w * dt)
		local push = velocity + offset * w
		self.Position = self.Goal + (offset + push * dt) * fade
		self.Velocity = (velocity - push * (w * dt)) * fade
	else
		local wave = w * math.sqrt(1 - d * d)
		local cos, sin = math.cos(wave * dt), math.sin(wave * dt)
		local push = (velocity + offset * (d * w)) * (1 / wave)
		self.Position = self.Goal + (offset * cos + push * sin) * fade
		self.Velocity = ((push * wave - offset * (d * w)) * cos - (offset * wave + push * (d * w)) * sin) * fade
	end
	return self.Position
end

return Spring
