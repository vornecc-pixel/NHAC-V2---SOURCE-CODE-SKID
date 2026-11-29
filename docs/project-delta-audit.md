# Project Delta integration audit

This is an implementation inventory, not a claim of runtime compatibility.
The source references are the user's supplied `pin.reta.txt`,
`backtrack_v1.7c.txt`, and Gamesense UI attachment. Roblox, Project Delta,
and the Real executor are not available in the local test environment.
Features using game modules, remote arguments, hooks or server validation
require in-game testing after game updates.

## Source mapping and limits

| Area | Current implementation | Important limits |
| --- | --- | --- |
| UI/configs | Gamesense UI, scrollable sections and popups; configs in `gamesense/Configs` | One-shot TP kill is not saved or activated by a config. |
| Player ESP | Backtrack-inspired layout, Pin.Reta features such as high K/D marker | Not every Backtrack ESP control or Pin.Reta material/visibility style has an equivalent. K/D is not proof of cheating. |
| Target selection/HUD | Pin.Reta-style target acquisition and HUD, restyled to match Gamesense | Display-only fallback may show a player outside aim FOV; combat filters remain separate. |
| Gun/aim | Pin.Reta CreateBullet and FireProjectile hooks; Backtrack wallbang and obstruction/sprint attribute behavior | Experimental. Cached functions and changed APIs may prevent hooks working; server may reject shots. Wallbang only intercepts Bullet-stack raycasts. The wall-tilt spring override is not implemented. |
| Tracers | Pin.Reta-inspired tracer styles, shot origin follows the client-selected manipulated origin | Visualization is an intended client path, not proof of server trajectory or a confirmed hit. |
| Inventory | Pin.Reta selection strategy, replicated inventory, item icons and nested contents; Gamesense-style panel | Cannot read items the game has not replicated. Item valuation is an estimate. |
| Skin selection | Pin.Reta local unlock folders and ChangeSkin interception with guarded UpdateSkin calls and appearance rollback | Client-only, does not grant ownership; current game UpdateSkin contract and correct asset replication are unknown. A successful Lua call alone does not prove a skin rendered. |
| Movement/desync | Pin.Reta-inspired speed, fly, water, no-fall, fake lag, anti-aim, underground pulse, timed teleport and freecam | Experimental client behavior, not a verified anti-cheat bypass. Other transform-owning options can conflict. |
| Visuals | Pin.Reta-inspired world, viewmodel, third-person, sounds and hit feedback | Feedback is heuristic. Gun chams hide textures and conflict visually with skins. Freecam ghost/replication-focus behavior is not yet ported. |

## Known gaps, not an exhaustive parity claim

The source contains additional controls and implementation detail that are not
fully integrated: Backtrack report/join/leave and world-event notifications,
its complete ESP option matrix, and Pin.Reta's exact crosshair styles,
per-element ESP transparency and full freecam ghost
and streaming behavior. Some previously supplied requests explicitly removed
session-data and output windows; those have not been restored. Unimplemented
and source-version-dependent behavior should not be represented as complete.

The focused mock tests run with `LUAU=/path/to/luau python3 tests/delta_regressions.py`.
They do not establish executor compatibility, skin rendering, anti-cheat bypass,
server-side hits, or full game feature parity.
