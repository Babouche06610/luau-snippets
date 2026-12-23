<div align="center">

<img src="assets/banner.svg" alt="luau-snippets, by BOX² Studio" width="100%" />

**12 small Roblox modules you will need in every game. Copy one, paste it, done.**

</div>

Each module is a single file with no dependency, so you only take what you need.

1. In Roblox Studio, create a ModuleScript in `ReplicatedStorage` and give it the module's name.
2. Paste the file inside.
3. `local Signal = require(game.ReplicatedStorage.Signal)`

**Tested on every change** with the official Luau command, clocks and randomness included. That is outside Roblox Studio: if something behaves differently in your game, please [tell us](https://github.com/Babouche06610/luau-snippets/issues/new).

| Module | What it does |
| :-- | :-- |
| [**Cleaner**](#cleaner) | Collects what must be cleaned, then cleans it all at once. |
| [**Cooldown**](#cooldown) | Stops something from being used too often, for each player. |
| [**FormatNumber**](#formatnumber) | 1500 -> "1.5K", or 1234567 -> "1,234,567". |
| [**FormatTime**](#formattime) | Seconds into text. |
| [**Grid**](#grid) | Positions on a grid, and the shortest path between two squares. |
| [**RateLimiter**](#ratelimiter) | Ignores players who call a RemoteEvent too fast. |
| [**Retry**](#retry) | Tries again when something fails, waiting longer each time. |
| [**Signal**](#signal) | Your own events. |
| [**Spring**](#spring) | Natural movement for cameras, UI and weapons. |
| [**StateMachine**](#statemachine) | For anything that is always in exactly one state |
| [**Tables**](#tables) | What the table library forgot. |
| [**WeightedRandom**](#weightedrandom) | Common things often, rare things rarely. |

### Cleaner

Collects what must be cleaned, then cleans it all at once. The simple cure for memory leaks: one Cleaner per player, or per round.

```lua
local cleaner = Cleaner.new()
cleaner:Add(part)                               -- will be destroyed
cleaner:Add(part.Touched:Connect(onTouched))    -- will be disconnected
cleaner:Add(function() print("bye") end)        -- will be called
cleaner:Clean()
```

[Copy the module](src/Cleaner.luau)

### Cooldown

Stops something from being used too often, for each player.

```lua
local cooldown = Cooldown.new(3)
if cooldown:Try(player) then
    -- fire the weapon
else
    print("wait", cooldown:Left(player))
end
```

Players who leave are forgotten without you doing anything.

[Copy the module](src/Cooldown.luau)

### FormatNumber

1500 -> "1.5K", or 1234567 -> "1,234,567".

```lua
FormatNumber.short(1500)       --> 1.5K
FormatNumber.commas(1234567)   --> 1,234,567
```

[Copy the module](src/FormatNumber.luau)

### FormatTime

Seconds into text.

```lua
FormatTime.clock(75)      --> 1:15
FormatTime.clock(3675)    --> 1:01:15
FormatTime.words(90061)   --> 1d 1h
```

[Copy the module](src/FormatTime.luau)

### Grid

Positions on a grid, and the shortest path between two squares. For building systems, tower defense and board games.

```lua
local grid = Grid.new(10, 10)
grid:Block(5, 5)
local path = grid:Path(1, 1, 10, 10)   --> { {x=1,y=1}, ... } or nil
Grid.snap(17.3, 4)                     --> 16, the closest multiple of 4
```

[Copy the module](src/Grid.luau)

### RateLimiter

Ignores players who call a RemoteEvent too fast. An exploiter can fire your remotes thousands of times per second. This is the first thing to put at the top of each one, on the server.

```lua
local limiter = RateLimiter.new(5, 1)   -- 5 calls per second
remote.OnServerEvent:Connect(function(player)
    if not limiter:Allow(player) then
        return
    end
end)
```

[Copy the module](src/RateLimiter.luau)

### Retry

Tries again when something fails, waiting longer each time. For DataStores, HttpService, and everything that depends on a server.

```lua
local ok, data = Retry(function()
    return store:GetAsync(key)
end)
if not ok then
    warn("gave up:", data)
end
```

[Copy the module](src/Retry.luau)

### Signal

Your own events. Lets scripts talk without knowing each other.

```lua
local scored = Signal.new()
local connection = scored:Connect(function(player, points)
    print(player, points)
end)
scored:Fire("Ada", 10)
connection:Disconnect()
```

[Copy the module](src/Signal.luau)

### Spring

Natural movement for cameras, UI and weapons. Unlike a tween, you can change the goal in the middle and nothing jumps.

```lua
local spring = Spring.new(0)          -- also works with Vector3, Vector2...
spring.Goal = 100
RunService.RenderStepped:Connect(function(dt)
    frame.Rotation = spring:Step(dt)
end)
```

Speed: how fast. Damping: 1 stops without bouncing, 0.3 bounces a lot.

[Copy the module](src/Spring.luau)

### StateMachine

For anything that is always in exactly one state: a round, a monster, a door. Impossible jumps are refused instead of making strange bugs.

```lua
local round = StateMachine.new("Waiting", {
    Waiting = { to = { "Playing" } },
    Playing = { to = { "Ended" }, enter = function() print("go!") end },
    Ended = { to = { "Waiting" } },
})
round:Go("Playing")   --> go!
round:Go("Waiting")   --> error: can't go from Playing to Waiting
```

[Copy the module](src/StateMachine.luau)

### Tables

What the table library forgot.

```lua
Tables.copy(t)                      -- a full copy, inner tables included
Tables.fill(saved, DEFAULTS)        -- adds what is missing: for old player saves
Tables.equal(a, b)                  -- same content?
Tables.map / filter / find / shuffle / keys / count
```

[Copy the module](src/Tables.luau)

### WeightedRandom

Common things often, rare things rarely.

```lua
local rarities = { Common = 70, Rare = 25, Legendary = 5 }
WeightedRandom.pick(rarities)               --> usually Common
WeightedRandom.chance(rarities, "Rare")     --> 0.25, to show the odds to players
```

The weights don't have to add up to 100. On Roblox, always pick on the server.

[Copy the module](src/WeightedRandom.luau)
## Contribute

You copy the same module in all your games? It probably belongs here. It should be one file, need nothing else, start with a comment that shows how to use it, and have a test in `tests/run.luau`. This page is written from those comments by `python3 build.py`.

New to the language? Start with [luau-by-example](https://github.com/Babouche06610/luau-by-example).

If a module saved you an hour, a star helps the next person find it.

---

**The BOX² Studio team:** Babouche (founder, lead developer) · killian.maro (co-lead developer) · slimecarlate (CMO) · SirMacFrog (designer) · lilayo (administrator)

Made by [BOX² Studio](https://github.com/Babouche06610) · [Discord](https://discord.gg/krqDb83zG6) · [Support us](https://buymeacoffee.com/box2studio) · MIT license. Not affiliated with Roblox Corporation.
