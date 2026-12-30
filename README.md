# SimKit

Three small modules for Roblox simulators and tycoons. No dependencies.

| Module | What it does |
| --- | --- |
| `Loot` | Weighted drops with luck, a pity guarantee and real odds for your UI |
| `Format` | `1234` → `1.23K`, `3725` → `1:02:05` |
| `Receipts` | Robux purchases that never pay out twice and are only confirmed after a save |

## Quick start

```lua
local SimKit = require(game.ReplicatedStorage.SimKit)

local relics = SimKit.Loot.new({
	{ name = "Stone", weight = 99 },
	{ name = "Sky", weight = 1, rare = true },
}, { pity = 100 })

local item, misses = relics:roll(2, data.misses) -- 2x luck
data.misses = misses

label.Text = SimKit.Format.short(1234567) -- "1.23M"
```

See `examples/Server.server.lua` for purchases.

## Install

- **Rojo:** build or sync with `default.project.json`.
- **By hand:** make a ModuleScript called `SimKit` in ReplicatedStorage and paste in
  `src/init.lua`. Add `Loot`, `Format` and `Receipts` as ModuleScripts inside it.

## Tests

`lua tests/run.lua`, using Lua 5.4. They also run on every push.

## License

MIT
