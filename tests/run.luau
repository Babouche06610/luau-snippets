-- Run with: luau tests/run.luau
local Cleaner = require("../src/Cleaner")
local Cooldown = require("../src/Cooldown")
local FormatNumber = require("../src/FormatNumber")
local FormatTime = require("../src/FormatTime")
local Grid = require("../src/Grid")
local RateLimiter = require("../src/RateLimiter")
local Retry = require("../src/Retry")
local Signal = require("../src/Signal")
local Spring = require("../src/Spring")
local StateMachine = require("../src/StateMachine")
local Tables = require("../src/Tables")
local WeightedRandom = require("../src/WeightedRandom")

local checks = 0
local function same(got: any, wanted: any)
	checks += 1
	if not Tables.equal(got, wanted) then
		error(`got {got}, wanted {wanted}`, 2)
	end
end
local function near(got: number, wanted: number, margin: number)
	checks += 1
	if math.abs(got - wanted) > margin then
		error(`got {got}, wanted about {wanted}`, 2)
	end
end

do -- Tables first: the other tests use it
	assert(not Tables.equal({ a = 1 }, { a = 1, b = 2 }) and not Tables.equal({ a = 1, b = 2 }, { a = 1 }))
	local original = { a = { b = 1 } }
	local copy = Tables.copy(original)
	copy.a.b = 2
	same(original.a.b, 1)
	local DEFAULTS = { coins = 0, music = true, pets = {}, stats = { wins = 0, losses = 0 } }
	local save = Tables.fill({ coins = 50, music = false, stats = { wins = 3 } }, DEFAULTS)
	same(save, { coins = 50, music = false, pets = {}, stats = { wins = 3, losses = 0 } })
	table.insert(save.pets, "cat")
	same(#DEFAULTS.pets, 0)
	same(Tables.map({ 1, 2 }, function(n) return n * 2 end), { 2, 4 })
	same(Tables.filter({ 1, 2, 3 }, function(n) return n ~= 2 end), { 1, 3 })
	same({ Tables.find({ 5, 6 }, function(n) return n == 6 end) }, { 6, 2 })
	same(Tables.count({ a = 1, b = 2 }), 2)
	local shuffled = Tables.shuffle({ 1, 2, 3, 4, 5 })
	table.sort(shuffled)
	same(shuffled, { 1, 2, 3, 4, 5 })
	local first = { 0, 0, 0 }
	for _ = 1, 30000 do
		first[Tables.shuffle({ 1, 2, 3 })[1]] += 1
	end
	for i = 1, 3 do
		near(first[i], 10000, 600)
	end
end

do -- Signal
	local signal, heard = Signal.new(), {}
	local first = signal:Connect(function(x) table.insert(heard, "a" .. x) end)
	signal:Once(function(x) table.insert(heard, "b" .. x) end)
	local second
	second = signal:Connect(function(x)
		table.insert(heard, "c" .. x)
		second:Disconnect()
	end)
	signal:Connect(function(x) table.insert(heard, "d" .. x) end)
	signal:Fire(1)
	signal:Fire(2)
	first:Disconnect()
	first:Disconnect()
	signal:Fire(3)
	signal:DisconnectAll()
	signal:Fire(4)
	same(heard, { "a1", "b1", "c1", "d1", "a2", "d2", "d3" })
end

do -- Cleaner
	local cleaner, order = Cleaner.new(), {}
	cleaner:Add(function() table.insert(order, "function") end)
	cleaner:Add({ Disconnect = function() table.insert(order, "connection") end })
	cleaner:Add({ Destroy = function() table.insert(order, "object") end })
	local thread = cleaner:Add(coroutine.create(function() end))
	cleaner:Clean()
	cleaner:Clean()
	same(order, { "object", "connection", "function" })
	same(coroutine.status(thread), "dead")
end

do -- Numbers
	local short = FormatNumber.short
	for number, text in { [0] = "0", [999] = "999", [1000] = "1K", [1500] = "1.5K", [1100] = "1.1K", [999999] = "999.9K",
		[1e6] = "1M", [-2500] = "-2.5K", [1.25e9] = "1.2B", [1e33] = "1Dc", [1e36] = "1000Dc", [12.7] = "12" } do
		same(short(number), text)
	end
	same(short(1234, 2), "1.23K")
	for number, text in { [0] = "0", [999] = "999", [1000] = "1,000", [123456] = "123,456", [1234567] = "1,234,567",
		[-1000] = "-1,000", [1e12] = "1,000,000,000,000" } do
		same(FormatNumber.commas(number), text)
	end
end

do -- Time
	for seconds, text in { [0] = "0:00", [5] = "0:05", [75] = "1:15", [3675] = "1:01:15", [-3] = "0:00", [59.9] = "0:59" } do
		same(FormatTime.clock(seconds), text)
	end
	for seconds, text in { [0] = "0s", [45] = "45s", [60] = "1m", [3700] = "1h 1m", [90061] = "1d 1h", [86405] = "1d" } do
		same(FormatTime.words(seconds), text)
	end
end

do -- WeightedRandom
	local weights = { Common = 70, Rare = 25, Legendary = 5, Never = 0 }
	local seen = { Common = 0, Rare = 0, Legendary = 0, Never = 0 }
	for _ = 1, 100000 do
		seen[WeightedRandom.pick(weights)] += 1
	end
	near(seen.Common, 70000, 900)
	near(seen.Rare, 25000, 900)
	near(seen.Legendary, 5000, 450)
	same(seen.Never, 0)
	same(WeightedRandom.chance(weights, "Rare"), 0.25)
	assert(WeightedRandom.pick(weights, 1) ~= "Never")
	assert(not pcall(WeightedRandom.pick, {}))
end

do -- Cooldown and RateLimiter, with a clock we control
	local now = 100
	local clock = function() return now end
	local ada, linus = {}, {}
	local cooldown = Cooldown.new(3, clock)
	same({ cooldown:Try(ada), cooldown:Try(ada), cooldown:Try(linus) }, { true, false, true })
	now += 1
	same(cooldown:Left(ada), 2)
	now += 2
	same(cooldown:Try(ada), true)
	cooldown:Reset(ada)
	same(cooldown:Try(ada), true)

	local limiter, allowed = RateLimiter.new(5, 1, clock), 0
	for _ = 1, 100 do
		allowed += if limiter:Allow(ada) then 1 else 0
	end
	same(allowed, 5)
	same(limiter:Allow(linus), true)
	for _ = 1, 1000 do -- ten seconds of spam
		now += 0.01
		allowed += if limiter:Allow(ada) then 1 else 0
	end
	near(allowed, 55, 1)

	now += 100 -- everybody left: nothing may stay in memory
	local newcomer = {}
	limiter:Allow(newcomer)
	cooldown:Try(newcomer)
	same({ Tables.count(limiter._players), Tables.count(cooldown._ready) }, { 1, 1 })
	same(cooldown:Try(newcomer), false)
end

do -- StateMachine
	local log = {}
	local round = StateMachine.new("Waiting", {
		Waiting = { to = { "Playing" }, leave = function(to) table.insert(log, "leave for " .. to) end },
		Playing = { to = { "Ended" }, enter = function(from) table.insert(log, "enter from " .. from) end },
		Ended = { to = { "Waiting" } },
	})
	round:Go("Playing")
	same(log, { "leave for Playing", "enter from Waiting" })
	local ok, message = pcall(function() round:Go("Waiting") end)
	assert(not ok and message:find("can't go from Playing to Waiting"))
	same(round.State, "Playing")
	assert(not pcall(StateMachine.new, "A", { A = { to = { "Typo" } } }))
end

do -- Retry
	local calls, waits = 0, {}
	local options = { sleep = function(seconds) table.insert(waits, seconds) end }
	local ok, result = Retry(function()
		calls += 1
		assert(calls == 3, "server is tired")
		return "data"
	end, options)
	same({ ok, result, calls, waits }, { true, "data", 3, { 1, 2 } })
	waits = {}
	ok, result = Retry(function() error("no") end, options)
	same({ ok, waits }, { false, { 1, 2, 4, 8 } })
	assert(tostring(result):find("no"))
end

do -- Spring
	for _, damping in { 0.2, 0.7, 1, 2 } do
		local slow, fast = Spring.new(0, 10, damping), Spring.new(0, 10, damping)
		slow.Goal, fast.Goal = 100, 100
		slow:Step(0.5)
		for _ = 1, 120 do
			fast:Step(0.5 / 120)
		end
		near(slow.Position, fast.Position, 1e-6)
		near(slow.Velocity, fast.Velocity, 1e-6)
		for _ = 1, 600 do
			fast:Step(1 / 60)
		end
		near(fast.Position, 100, 0.01)
		-- the speed must be the real slope of the position
		local spring = Spring.new(0, 10, damping)
		spring.Goal = 100
		spring:Step(0.1)
		local before, speed = spring.Position, spring.Velocity
		near((spring:Step(1e-6) - before) / 1e-6, speed, 0.01)
	end
	local calm, highest = Spring.new(0, 10, 1), 0
	calm.Goal = 100
	for _ = 1, 300 do
		highest = math.max(highest, calm:Step(1 / 60))
	end
	assert(highest <= 100)
end

do -- Grid
	same({ Grid.snap(17.3, 4), Grid.snap(18, 4), Grid.snap(-3, 4) }, { 16, 20, -4 })
	local grid = Grid.new(5, 5)
	same(#grid:Path(1, 1, 5, 5), 9)
	for y = 1, 4 do
		grid:Block(3, y) -- a wall with a gap at the bottom
	end
	local path = grid:Path(1, 1, 5, 1)
	same(#path, 13)
	same({ path[1], path[#path] }, { { x = 1, y = 1 }, { x = 5, y = 1 } })
	for i, square in path do
		assert(grid:IsFree(square.x, square.y))
		if i > 1 then
			same(math.abs(square.x - path[i - 1].x) + math.abs(square.y - path[i - 1].y), 1)
		end
	end
	grid:Block(3, 5)
	same(grid:Path(1, 1, 5, 1), nil)
	grid:Block(3, 5, false)
	same(#grid:Path(1, 1, 5, 1), 13)
	same(#grid:Path(2, 2, 2, 2), 1)
	same(grid:Path(0, 1, 2, 2), nil)
end

print(checks .. " checks OK")
