# ESP architecture and preview — incremental implementation

## Scope and limitations

The active standalone payload is `gamesense_combined.lua`, normalized as `gamesense_overtonight_test.lua`. `ui/` and `scripts/build_overtonight_test.py` provide a separate experimental UI build; the preview currently runs only in the restored UI. The root `gc9.lua`, `nhack_fallen.lua`, `Entities.lua`, `Library.lua`, and `Libraries/` are other source/support implementations, not the runtime ESP of the active standalone build. This is an inspection of the active ESP paths, **not a complete line-by-line inspection of every file in the repository**. It does not establish live behavior or complete feature coverage.

`esp-control-inventory.csv` is a reproducible index of 140 literal ESP-related declarations and computed-flag templates; run `python3 scripts/inventory_esp_controls.py` after changes. It is **not an exhaustive setting list**: generated declarations, non-prefixed settings, indirect calls, and values outside UI declarations can be omitted. In particular the `npc_style_` template expands for names, distance, health, weapon, outline, boxes, box fill, box outline, health bar, skeleton, chams and chams visibility; world style templates expand for corpse, item, vehicle, exit and helicopter. Feature implementations can depend on controls outside the prefix index. The existing `docs/source-control-inventory.csv` compares uploaded source declarations and is likewise not proof of parity.

## Active ESP structure

- `state` holds global flags and settings; `Library.Flags` stores UI controls, and their callbacks mutate `state` or feature-specific tables. `OVXSelectVersion` gates controls. Color and text styling live in `state.espStyles`, `state.espColor`, `state.healthOptions`, `state.chamsEffects`, and NPC overrides in `state.botEsp.settings` / `state.botEsp.color`.
- `overlay` maps tracked player/NPC proxy objects to Drawing text objects; `playerShapes` contains box, fill, outline, health lines/segments/glow, skeleton lines, weapon icon, chams and optional box-gradient/glow resources. `addPlayer`, `removePlayer`, `removeShapes`, player-added/removing hooks and unload manage these resources. Skeleton links select an R15 list or a minimal R6 torso/limb list; both reuse the existing Drawing line pool.
- The player/NPC rendering connection iterates `overlay`, chooses the NPC override table when enabled, projects character parts using the game camera, and writes Drawing/GUI/Highlight instances. It uses `state.formatEspDistance`, `state.formatEspCase`, `state.espColor`, `state.espBoundingBox`, health animation/color/gradient and other helper functions. Range, visibility and replicated data affect results. Several effects have their own update/cleanup helpers rather than an existing feature registry.
- The active character paths include box, fill, outline, box gradients/glow; primary and secondary names; distance, health number/bar/background/outline/gradient/glow/animation; weapon text/icon; skeleton; Highlight chams and effects; body adornment/glow chams; player material chams; and K/D, visible, position-difference and transparent-head flags. Settings include global and per-component colors, opacity, fonts/outlines, box geometry, distance/range, render interval, filtering and NPC overrides, including V3 NPC-specific box/fill gradient endpoints. Not all of these have preview adapters.
- Player detection uses `Players:GetPlayers()` and player-added/removing events. NPC tracking is specifically `Workspace.AiZones` children containing Humanoids, with 0.5-second scanning and reusable proxy objects; it runs only when NPC ESP and Drawing are available. This is not universal NPC discovery. Character rendering expects a Humanoid and root, with NPC upper torso / PrimaryPart fallback. R6 skeleton links are a best-effort torso/limb compatibility mapping; custom rig compatibility and live rendering are not established.
- World ESP is a **separate path**, not a player/NPC variant: corpse, dropped item, vehicle, exit and helicopter categories, text/color/font/size/outline/distance/opacity, optional icon assets, own-corpse style and range. `state.worldEsp.mark`, icon helpers and the world render connection manage objects in `worldOverlay` / `state.worldEsp.icons`. World objects are not previewed by the current character viewport.

## What is implemented now

The previous 2D silhouette was replaced by a `ViewportFrame`, `WorldModel`, dedicated Camera, cloned character and projection based on the viewport dimensions. The panel is visible only while the ESP tab and menu are open. It reuses the clone and per-feature GUI resources, rotates the camera, offers zoom, and updates at most 10 times per second. Cloned scripts are removed, cloned parts are anchored, and original `Archivable` is restored. Target removal or unload cleans up the clone. Selection uses the existing selected player (or local character), the existing NPC registry, or an explicitly supplied custom Humanoid model.

`Library.ESPPreview` provides an explicit feature registry, event subscriptions, dynamic removal, projection, a custom-model adapter and cleanup. Seven compatibility adapters cover box/fill, name (including second name), sample distance, health, weapon text/icon, existing R15 and minimal R6 skeleton links, and approximate clone-tint chams. They read current live player or separate NPC settings at each preview update. Box outline, opacity, gradients and glow; text font and color; and health background, outline, glow and animation are approximated. The health gradient uses the configured segment count and palette through separate GUI frames; it does not reproduce Drawing pixel-for-pixel. Color follows the live renderer: the global color applies unless separate ESP colors are enabled; separately styled NPCs use the NPC color for applicable components. V3 NPC box/fill gradient endpoints and endpoint opacity use the same opt-in resolver as live Drawing. Gradient and effect-specific colors override the flat color as in the live renderer.

**This is not full parity.** Chams tint is not a Highlight outline and may not tint textured appearance like live chams. Health gradients use vertical GUI segments (the same configured layer count as live ESP) but remain a visual approximation; health outline/glow shapes, box sizing modes, text positioning, flags, body adornment/glow, visibility-dependent effects, and other controls remain approximations or unsupported. Distance is a fixed sample. World ESP is separate and not previewed. The registry cannot automatically discover unregistered features. Live ESP remains authoritative; changes here do not replace it. The preview is on the existing ESP tier and respects the existing version gating; this change does not reassign feature tiers or establish exhaustive parity with the three supplied sources.

NPC model selection can use `Library.ESPPreview:SetNPCModel(model)` for any accessible Humanoid Model, rather than assuming a workspace location. Custom models use `:SetCustomModel(model, "Player")` or `:SetCustomModel(model, "NPC")` and the Custom selector. Both require a parented Model with Humanoid and a cloneable hierarchy. They do not add models to the live ESP. R6 models can be cloned/framed and use a basic torso-to-limbs skeleton mapping; exact rendering of R6, R15, custom rigs, lighting and any NPC is unverified in Roblox.

## Registration example

Call after the restored UI has initialized. This is an additional adapter using an existing control; registration does not add or modify a live ESP feature. `getSettings` must return a non-nil value to render; the callback decides whether its feature is enabled. `ctx.object` supports `Frame`, `TextLabel`, and `ImageLabel`; these objects are cached by feature and key, hidden before each update, and destroyed on unregister/unload. Unsupported classes raise an error inside the isolated callback; the built-in clone tint has its own restoration logic; external model-mutating adapters must manage their own lifecycle. Existing features that do not supply compatible callbacks need an adapter like this one.

```lua
local library = getgenv().Library
local preview = library and library.ESPPreview
if preview then
    local ok, reason = preview:RegisterFeature({
        id = "example_name_adapter",
        name = "Existing name indicator",
        category = "Character ESP",
        supports = { Player = true, NPC = true },
        getSettings = function(ctx)
            return ctx.settings -- live player or NPC configuration
        end,
        renderPreview = function(ctx, settings)
            if not settings.names then return end
            local label = ctx.object("name", "TextLabel")
            label.BackgroundTransparency = 1
            label.Size = UDim2.fromOffset(120, 18)
            label.Position = UDim2.fromOffset(ctx.bounds.x, ctx.bounds.y - 36)
            label.Text = ctx.entity.DisplayName
            label.TextColor3 = Color3.new(1, 1, 1)
            label.Visible = true
        end,
    })
    if not ok then warn(reason) end
    -- Later: preview:UnregisterFeature("example_name_adapter")
end
```

`Subscribe(callback)` reports `registered` / `removed` and returns an unsubscribe function. Duplicate IDs are rejected. Unsupported entity types are skipped, and callback errors are isolated. `Destroy()` is idempotent; unload calls it. Renderer/controller do not need edits for new registered adapters, but feature detection and preview correctness depend on the provider's own metadata and callback. This does not provide an automatic bridge for arbitrary future code.

## Verification and outstanding work

Mock regression cases cover registry validation, duplicate rejection, removal/cleanup/events, projection math, adapter setting changes/resource reuse, and health-gradient layer parity. Python static checks verify tier classification and mirrored payload snippets; the focused Luau mock suite passes using the temporary `@luau-rs/luau` WASM runner. Full-file Luau compilation remains unverified: that compiler hits its 200-local-register limit on this payload and the `HEAD` baseline. There is no Roblox runtime in this workspace: clone permissions, ViewportFrame/WorldModel rendering, camera projection, R6/R15/NPC/custom rigs, full toggle/color parity, tab visibility, resource cleanup and performance still require in-game validation. Full source inspection, an exhaustive architecture/settings inventory, a registration bridge from all live ESP implementations, remaining preview adapters, dynamic feature removal in a live session, and live tests are outstanding. Do not treat this as a complete universal ESP preview.


### Initialization isolation
Viewport setup is optional and protected: if it throws during startup, the partially created preview panel is destroyed, the error is logged with `[OV-X] ESP preview initialization failed`, and the remaining UI and ESP initialization continue. This protects startup from a preview initialization failure; it does not identify or fix unrelated failures.


Weapon name lookup is shared with live ESP: a character Tool, Holding object, and (for players) replicated EquippedTool are checked in live priority order. Weapon icon lookup uses the same replicated ItemsList asset as live ESP and observes the current icon toggle, size, color, opacity and pixelation; if the game does not replicate a usable item/icon no icon is shown. Player and NPC paths are covered by mocks, not an in-game session.


### R6 skeleton compatibility
The existing player/NPC skeleton now selects R6 links when a model has a Torso and no UpperTorso; otherwise it retains the prior R15 links. The preview uses the same selection. The live Drawing pool hides unused R15 lines when a rig changes to R6, and an NPC without a HumanoidRootPart may use Torso as a final root fallback. This is a compatibility extension to the existing ESP, not a source-derived separate feature; it does not discover arbitrary NPCs or handle every custom rig. Mocks cover player/NPC-style colors, both rigs, missing limbs, line reuse, disabled state and the preview adapter. Actual Roblox models and performance still require verification.

The live dynamic bounding-box helper also supports basic R6 Head/Torso/limbs alongside its original R15 extremities. This does **not** add box-sizing simulation to the 3D preview; its box remains an approximation. Custom rigs and live player/NPC projection still require Roblox testing.

NPC-specific live render distance is available as an opt-in V2/V3 control; the preview uses a fixed sample and does not simulate range culling. The entity adapter now accepts R6 `Torso` as a root fallback when the usual roots are absent, without promising support for arbitrary rigs.

V3 NPC flat component colors use the same settings for live ESP and registered preview adapters (name, distance, weapon, health number, box/fill, skeleton and chams clone tint). They require separate NPC settings and the component-color switch. NPC box/fill gradients and health-bar appearance have their own separate V3 overrides; other gradient/effect paths and styling remain shared. Clone tint is not a Highlight outline; live Roblox and custom rigs remain unverified.

V3 NPC flat component opacity is shared between the live renderer and registered preview adapters when separate NPC settings and its opacity switch are enabled. It covers text, flat box/fill and skeleton, not gradient, glow, icon, outline, health bar or chams opacity; preview still approximates live rendering.

V3 NPC health-bar appearance can override bottom/top/middle palette colors, background, outline/glow colors and thickness, plus background/outline/glow enable switches, when Separate NPC settings and `npc_health_bar_style_enabled` are on. The preview consumes the NPC palette, thickness, background state/color, and NPC outline/glow switches/colors using simple GUI frames; the middle color is used only for segmented health gradients when both the health-gradient and shared three-color-gradient toggles are on. These effects are visual approximations, and health-bar opacity remains shared.

V3 NPC component fonts may independently override shared player fonts for supported text adapters when separate NPC settings and the font switch are enabled. The preview maps Drawing font IDs to approximate Roblox GUI fonts; other NPC styles and live executor rendering are not guaranteed to match.
