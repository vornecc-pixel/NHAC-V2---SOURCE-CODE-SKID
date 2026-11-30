# Project Delta integration audit

> **Current status:** Bunnyhop was restored on request; character fly, long jump, jump-height and gravity overrides remain removed from the active payload and generated UI in every tier. Earlier sections below are historical and may describe those former features. Camera-only freecam, speed, no-fall and other movement/desync features remain and are not claimed to be undetectable. Previously injected versions must be unloaded or the game rejoined.

This is an implementation inventory, not a claim of runtime compatibility.
The source references are the user's supplied `pin.reta.txt`,
`backtrack_v1.7c.txt`, and Gamesense UI attachment. Roblox, Project Delta,
and the Real executor are not available in the local test environment.
Features using game modules, remote arguments, hooks or server validation
require in-game testing after game updates.

## Source mapping and limits

| Area | Current implementation | Important limits |
| --- | --- | --- |
| UI/configs | Gamesense UI, Backtrack-inspired Overtonight startup, Pin.Reta-inspired welcome, scrollable sections and configs in `gamesense/Configs` | Startup shows actual stages; the welcome is local and is not an anti-cheat bypass claim. One-shot TP kill is not activated by a config. |
| Player ESP | Backtrack-inspired layout, per-component color and opacity controls, Pin.Reta high K/D marker | Optional player material chams avoid destroying textures and skip invisible/root/tool parts, so appearance differs from Pin.Reta. K/D is not proof of cheating. |
| Target selection/HUD | Pin.Reta-style target acquisition and HUD, restyled to match Gamesense | Display-only fallback may show a player outside aim FOV; combat filters remain separate. |
| Gun/aim | Pin.Reta CreateBullet and FireProjectile hooks; Backtrack wallbang and obstruction/sprint attribute behavior | Experimental. Cached functions and changed APIs may prevent hooks working; server may reject shots. Wallbang only intercepts Bullet-stack raycasts. Targeted wall-tilt, sway and lean spring overrides depend on discovering the matching framework and may be overwritten between update ticks. |
| Tracers | Pin.Reta-inspired tracer styles, shot origin follows the client-selected manipulated origin | Visualization is an intended client path, not proof of server trajectory or a confirmed hit. |
| Inventory | Pin.Reta selection strategy, replicated inventory, item icons and nested contents; Gamesense-style panel | Cannot read items the game has not replicated. Item valuation is an estimate. |
| Skin selection | Pin.Reta local unlock folders and ChangeSkin interception with guarded UpdateSkin calls and appearance rollback | Client-only, does not grant ownership; current game UpdateSkin contract and correct asset replication are unknown. A successful Lua call alone does not prove a skin rendered. |
| Movement/desync | Pin.Reta-inspired speed, fly, water, no-fall, fake lag, anti-aim, underground pulse, timed teleport and freecam with optional ghost/streaming | Experimental client behavior, not a verified anti-cheat bypass. Other transform-owning options can conflict. Streaming focus requires executor/game permissions. |
| Visuals | Pin.Reta-inspired world, viewmodel, third-person, sounds and hit feedback | Feedback is heuristic. Gun chams hide textures and conflict visually with skins. |
| Notifications | Backtrack-inspired replicated report changes, player joins/leaves, flare calls and supply drops; optional global and per-category sound/flashing | Off by default; reports and event signals depend on game replication. Notification sound is an existing Pin.Reta sound, not Backtrack’s downloaded asset. |

## Known gaps, not an exhaustive parity claim

The source contains additional controls and implementation detail that are not
fully integrated: Backtrack's complete ESP option matrix and Pin.Reta's exact
crosshair timing and alternate geometry. Visibility-colored outlines depend on Drawing API
`OutlineColor` support; the health glow and gradient are approximations. The crosshair logo is branded Overtonight, not Pin.Reta. Some previously supplied requests explicitly removed
session-data and output windows; those have not been restored. Unimplemented
and source-version-dependent behavior should not be represented as complete.

The focused mock tests run with `LUAU=/path/to/luau python3 tests/delta_regressions.py`.
They do not establish executor compatibility, skin rendering, anti-cheat bypass,
server-side hits, or full game feature parity.

## Dropdown and startup reliability follow-up

Dropdown and multiselect popup layout uses the requested height rather than a
potentially stale Roblox `AbsoluteSize` immediately after resizing; controls
also place their input button above overlapping labels. Startup yields once to
render, tolerates unavailable blur, and schedules the welcome as soon as the
window exists, with a fallback if later initialization stalls. These changes
have mock coverage, but actual input, rendering, GUI parenting and message
visibility still require an in-game Real 3.2.2 test. Full source parity remains
unverified and the gaps above remain open.

## Source integration follow-up

Added independently configurable text, skeleton and box-outline opacity;
opt-in component colors including health gradient and chams colors; chams
outline transparency; per-event notification sound/flashing switches; and an
Overtonight crosshair logo with separate logo/text colors. Color/opacity
controls have focused mocks, but Drawing API rendering and actual event audio
remain untested in-game. These additions do not complete source parity.

## Additional ESP integration

Added an optional second account/display name line, per-text outline switches
and normal/visibility colors, cached visibility checks, and optional segmented
health gradients with reusable glow drawings. The primary and second name lines can be enabled independently; the existing
account-name switch chooses which appears on each line. Glow and
gradient drawing lifecycle and control callbacks pass mock tests; Drawing API
rendering and visibility checks still need verification in Project Delta.

## Material chams and weapon spring follow-up

Added optional local player material chams (Neon, ForceField, Glass,
SmoothPlastic) with ownership-aware restoration, avoiding destructive removal
of SurfaceAppearance and ignoring invisible/root/tool parts. Existing surface
textures can obscure the effect; this intentionally differs from the source.
Added targeted Backtrack framework spring controls for no sway and instant
lean, and connected wall-touch spring suppression to obstruction removal.
Added a Pin.Reta-style normal crosshair geometry option and mouse positioning.
Mock tests cover restoration, framework discovery and geometry arithmetic;
none of these establish in-game compatibility or full source parity.

## World ESP and additional visuals

Added Backtrack-inspired static/dynamic bounding, distance units, box/fill
gradients and box glow; K/D, visibility, transparent-head and replicated-position
difference flags; corpse-specific formatting plus dropped item, exit, vehicle,
and MI24V markers from the original workspace paths. The observation flags
are not evidence of cheating. Added inventory appearance/drag options and an
incrementally populated source-item multiselect with config-pending support.
World-object icons, exact Backtrack gradient rotation and the complete bot ESP
style matrix remain incomplete, as does full source equivalence. Compile and focused Luau mocks
pass; actual object paths, Drawing behavior, item replication, and performance
still require a live-game test.

## NPC rendering and movement checkpoint

AiZones humanoid models now use the shared player renderer instead of a separate
text-only label. Separate NPC controls cover names, distance, health, weapon,
box, fill, outline, bar, skeleton, highlight and base color; other advanced
styles are still shared with players. Weapon icons use the source
ItemsList/ItemProperties/ItemIcon path and hide when no icon is available.
Added Backtrack-derived long jump, jump height, slope and gravity controls,
reversible swimming-state suppression and opt-in local Health/Drowning
remote interception. These are local/experimental and may be overridden or
rejected by the game; no server-side result or bypass is guaranteed. Mocks
cover tracking, cleanup, configuration and hook scope; live testing is pending.

## Drawing update regression fix

The NPC integration had accessed `isNpc` on Roblox Player instances; nonexistent
Instance members throw, interrupting player rendering. NPC proxy checks now
avoid reading custom fields from instances, and each player is isolated on
error. Crosshair, player/world ESP, camera/viewmodel and watermark updates run
in independent connections. Drawing opacity is initialized explicitly, and the
target line has its own update with an on-screen visual-only fallback when aim
filters find no target (this fallback does not alter the combat target). A
missing Drawing API is reported in the UI and console. Strict-instance, drawing
opacity, line fallback, and renderer-isolation mocks pass; Real/Roblox rendering
still needs live verification.

## Third-person camera and pickup follow-up

Pin.Reta uses Classic fixed zoom and aligns the local root with the horizontal
camera direction while its menu is closed. Third person now adds those behaviors
and uses the live local head as the camera subject (falling back to the
humanoid), with mouse/camera/zoom restoration and freecam/spectate ownership
handling. Head-follow is an adaptation, not a verbatim Pin.Reta camera feature.
The opt-in pickup aura uses Backtrack's DroppedItems/Remotes.Take argument path,
with corpse exclusion and rate limiting. These behaviors pass focused mocks;
actual camera-script interactions, server acceptance and Real support still
require live testing. The source integration remains incomplete.

## Projectile and skin hook safety follow-up

Hit feedback now schedules observation outside the intercepted namecall and
restores the captured namecall method before forwarding the unmodified remote
arguments. The hook is scoped to the replicated ProjectileInflict remote; skin
selection is scoped to the discovered ChangeSkin remote and restores the
captured method when a selection is not handled. Legacy hook managers are
made inert on re-execution. Skin painting is limited to camera viewmodels,
rather than the live character weapon model, to avoid altering gameplay
geometry. The selection remains client-only, and third-person weapon skins
are not applied by this path. Tests exercise both hook-install orders,
argument/return preservation, observer failure, nested method changes, remote
scope and viewmodel-only painting. The reported damage registration issue and
actual skin appearance still require in-game verification; client mocks cannot
prove server registration. Source integration remains incomplete.

## Backtrack world and look-indicator follow-up

Added the horizontal facing/distance look indicator, rendered in a draggable
Gamesense-styled panel. It reports replicated facing, not confirmed aim.
Integrated independent brightness, atmosphere density/offset/colors/glare/haze
and bloom property controls on existing Lighting instances, with restoration
and instance replacement handling. Added reversible terrain material colors
for Grass, Ground, LeafyGrass, Rock and Sand, and separate tree/foliage hiding
using Backtrack's mesh color classification. The latter classification is a
source heuristic and may misclassify game assets. Local mocks cover filtering,
restoration and replacement; actual world assets and rendering need in-game
testing. No session or output windows were added. Full source parity remains
incomplete.

## Crosshair follow-up

Added Backtrack-style target placement as a visual-only fallback, a fixed
rotation offset and independently adjustable length/gap animation for Gamesense
geometry. Existing Pin.Reta geometry and pulse remain separate; target
placement does not change combat targeting. Mock tests cover placement and
fallback, while actual Drawing coordinates and animation remain unverified.

## Viewmodel and selective interface controls

Added a separately managed Backtrack-style viewmodel Highlight and selective
local GUI removals for the original Flashbang, Parallax, Visor, Gas Mask,
inventory and blur paths, plus optional MainGui/ServerInfo hiding. Gas-mask
audio is muted and restored rather than forcibly stopping it; property
restoration respects subsequent external changes. The highlight does not change
weapon textures or projectile hooks. Focused mocks pass, but paths and actual
visual effects require live verification. Full source parity is still incomplete.

## Hit impact and whiz follow-up

Added a Backtrack-inspired hit-position marker with material, color, opacity
and lifetime controls, driven by the existing deferred projectile observer and
client confirmation sounds. It is not a general ballistic impact trace or
proof of server damage. Added a reversible volume override for replicated
`SFX/Whiz` sound templates. Focused mocks cover opt-in behavior, bounded
marker cleanup and volume restoration; gameplay and audio remain unverified.

## Trader helpers

Added Backtrack-inspired local-only Boss/Jake reveal and selected trader
positioning around the local character, with position, collision and visual
restoration controls and unload cleanup. These operate on client-side model
properties only: they do not unlock server trades or guarantee that a moved
trader remains interactable. The source paths and replication behavior require
live testing. Full source integration remains incomplete.

## Weapon animation and inventory sorting

Added Backtrack's viewmodel Use/UseAlt/Stab animation speed control, scoped to
local animation tracks and restored on disable; it does not establish faster
server-accepted attacks and may also affect other animations with those names.
Added confirmed-button inventory/vault sorting with Backtrack's category order
and InventoryMove arguments. Sorting is opt-in, rate-limited by replicated slot
confirmation, cancels on conflicting inventory changes or a two-second
unconfirmed move, and never asserts server success based only on firing a
remote. This does send real server requests and may rearrange items; test only
when that is intended. Mocks cover ordering, swaps, missing confirmation and
animation lifecycle. Game-specific slot conventions and server behavior remain
unverified. This checkpoint does not complete full source parity.

## Landmine and vehicle actions

Added one-shot, confirmed landmine touch attempts and the source UAZ
enter/exit request sequence. Actions are cancellable and disabled by default;
landmine touches pair begin/end calls and may harm the local character. Vehicle
selection excludes occupied vehicles and checks for new occupants before each
request. These utilities only report attempts, not successful detonation or
vehicle relocation. Executor APIs, game paths and server behavior require
live verification; the UAZ requests can affect server state and should be used
only intentionally. Integration remains incomplete.

## Hitmarker customization

Added configurable cross, plus, box and diamond marker shapes, color, size,
lifetime and screen-center or confirmed hit-location placement. The latter
projects the existing client-confirmed feedback position and hides when it is
off-screen; it does not establish server damage registration. Geometry,
projection and fading are covered by focused mocks. Roblox Drawing behavior,
feedback timing and the previously reported damage issue remain unverified in
game. Full source integration remains incomplete.

## Multi-use follow-up

Added opt-in Backtrack-inspired multi-use: a game-originated `Consume`
FireServer call is forwarded unchanged, then up to three extra zero-argument
requests are deferred, matching the source's repeat-call convention. Copies
are restricted to RemoteEvents under the current character or replicated
Remotes folder, rate-limited, and cancelled on disable/unload. This sends real
server requests and may consume items; successful repeated use is not assumed.
Focused mocks cover forwarding, scope, rate limiting and cancellation. The
actual Consume location, server behavior and hook interactions still need live
Roblox testing; this narrower scope may exclude a legitimate game remote.
Full integration and the reported damage-registration issue remain unverified.

## Local appearance follow-up

Added Backtrack-inspired local self material chams for direct character
MeshParts and equipped ItemType model meshes, with color, material,
transparency, and an option to hide those equipped clothing meshes. Hitboxes
are excluded; material/color/local transparency and detached surface
appearances are restored on disable, character replacement or unload, while
external property changes are preserved when detected. This does not replace
or clear Shirt/Pants templates, so it is not full clothing-removal parity.
Added viewmodel clothing hiding for Shirt/Gloves ItemType models through the
existing reversible viewmodel manager, independent of hiding all arms. Mocks
cover filtering, restoration, external updates and respawn; actual viewmodel
and character structures and appearance are unverified in Roblox. Integration
and the reported damage-registration issue remain incomplete/unverified.

## Crosshair gradient follow-up

Added Backtrack-inspired inner/outer crosshair colors and opacity plus outline
color/opacity. The existing Drawing crosshair approximates each source GUI
spoke gradient with eight reusable line segments; it is not the exact
UIGradient renderer, and rainbow applies to the normal crosshair rather than
the selected gradient endpoints. Segments hide on disable or missing camera
and are removed on unload. Geometry, interpolation and lifecycle pass focused
mocks; actual Drawing rendering and performance remain unverified in Roblox.
Full source integration and the reported damage-registration issue remain
incomplete/unverified.

## Further combat and overlay integration

Added Backtrack-inspired double tap to the shared CreateBullet hook, opt-in and
restricted to calls with a recognized ammo name and AimPart. It attempts a
second local CreateBullet invocation before the ordinary one, retaining the
ordinary return values and restoring the redirected AimPart frame. Unlike the
source's unfiltered duplicate, unrelated calls are not doubled. An error in the
extra call is ignored so the normal call still runs. It is not proof of a
second server-authorized shot; gameplay and compatibility with the executor's
hook implementation are unverified. A newer hook manager disables the old
manager on reload; previously installed wrappers cannot safely be unhooked.

Added opt-in solid FOV fill and outline with colors/opacity (not Backtrack's
rotating FOV gradients), and target-line origin, gradient, color, opacity,
thickness and outline controls using pooled Drawing segments. The line's
visual-only fallback remains separate from combat targeting. Added target HUD
health-dependent colors and hitmarker outline controls. Added target-player
and distance-limit switches plus center, mouse and world-distance sorting;
FOV filtering remains centered on the screen even when sorting by mouse.
Focused mocks cover these lifecycles, sorting and bullet dispatch; actual
Drawing rendering, server behavior and the damage-registration report remain
untested in Roblox. Remaining source features and parity gaps are not exhausted
by this checkpoint.

## Peek controls

Added opt-in hold-key sky and target peek pulses based on Backtrack's vertical
and target-relative movement. The implementation uses the character root
CFrame only, not the source Classic/PivotTo mode or camera-look behavior.
It stops on release, timeout, death, respawn, disable, unload, loss of target,
or conflicting movement modes. Restoration only occurs when the root remains
near the applied position; an external move is not overwritten, but this also
means a large physics displacement can prevent return to the saved position.
These options physically move the local character and may be unsafe or rejected
by the server; test only deliberately. Focused mocks cover pulses, timeout,
cancellation and ownership, not live physics, replication or anti-cheat.

## Backtrack tracer options

Added a separate Backtrack-inspired beam tracer style with the source texture
IDs, two colors and endpoint opacities, near/far curves, optional curve sign
randomization, segment count and texture speed. Existing Pin.Reta styles and
manipulated-origin selection remain available. Active tracer folders are
capped at 100 and are cleaned up on disable/unload. The beam is a local
visualization of the intended path, not a server-confirmed projectile. Mocks
cover settings, manipulated origin and bounded cleanup; actual curve direction,
texture availability and rendering need Roblox testing. Full integration and
the damage-registration report remain unresolved.

## Categorized hitsounds

Added independent headshot, body and kill sound overrides with sound, volume and
pitch controls using Backtrack's original MainGui sound IDs. The existing
combined hit-sound setting remains a fallback for head/body when their
individual override is off. Replacement is local and does not hook projectile
remotes; original sound properties are restored when still owned by the
script. Confirmation handling retains the original sound ID when a kill sound
is replaced. Mocks cover categorization, fallback, audio-volume interaction,
restoration and confirmation. Actual event ordering, sounds, damage behavior
and executor compatibility require Roblox testing. Full integration remains
incomplete.

## Player priority and multiple hitboxes

Added Backtrack-inspired Enemy/Neutral/Friendly session labels for selected
players, optional enemy priority, and friendly filtering using replicated
`Clans` membership. Explicit Enemy labels override clan-friend classification;
manual selected-player priority remains stronger than enemy ranking, but cannot
bypass the friendly filter. Friendlies are excluded by default. If clan data
is missing, only explicit labels can be used; labels are session-only and are
not saved in configs. The same selection is used for visual HUD fallback as
well as combat. Added optional multi-hitbox selection and ranking with existing
visibility, distance and FOV checks; an empty selection yields no target.
Corrected the `HeadTopHitBox` casing in the picker. Mocks cover classification,
refresh, priority and hitbox filtering, but real clan schema and targeting
behavior require live verification. Full source integration is still incomplete.

## Auto shoot and ESP text case

Added Backtrack-inspired auto shoot with configurable acquisition delay and
interval, using short simulated mouse pulses. It requires silent aim, a
visible selected target, no focused text input, and a closed menu; it shares
click ownership with the existing trigger/TP controls and cancels on disable or
missing camera. It generates real mouse input and does not guarantee a
server-accepted shot. The 50 ms pulse and frame-driven timing approximate the
source rather than duplicating its yielding click task. Added optional Original,
Uppercase, Lowercase and Titlecase formatting for player/NPC and world ESP
labels; capitalization uses Lua's basic string casing. Mocks cover timing,
cancellation and formatting. Real executor input, event timing, ESP rendering,
and the reported damage issue still require live testing; full source parity
remains incomplete.

## Aim-assist method and world icon options

Added Backtrack-inspired Camera/Mouse aim-assist method selection. Mouse mode
uses `mousemoverel` with the existing frame-scaled aim-speed control, skips
off-screen targets, and disables aim assist on an input error rather than
changing the camera. Camera and mouse assist now pause while the menu is open.
The executor API and actual sensitivity/input behavior remain unverified.

Added per-category world ESP icon toggles, color, size and manually supplied
Roblox asset IDs. Dropped-item icons can instead use replicated
`ItemsList/ItemProperties/ItemIcon` when available. Icons are independent of
text visibility and are hidden or destroyed with their objects. The original
Backtrack icon assets were not available in the supplied source; category icons
therefore need user-supplied IDs and do not establish exact visual parity.
Mock tests cover method isolation, icon lookup, visibility and cleanup. Live
Roblox rendering, damage registration, and full source integration remain
unverified/incomplete.

## Viewmodel transparency and pitch visualization

Added independent arm and gun chams transparency controls using local
transparency modifiers, composed with the saved modifier and restored by the
existing viewmodel manager. Hide-arms and clothing removal take precedence.
This is local appearance and is not identical to Backtrack's direct
Transparency writes; skins and chams can still conflict visually.

Added an opt-in, third-person-only local pitch visualization using the
UpperTorso Waist joint and replicated UpAngle or a custom visual value. It
restores the joint on disable, character replacement, freecam or unload when
it still owns the applied value. Unlike the source's custom-pitch remote
behavior, this does not spoof server pitch or intercept UpdateTilt. Focused
mocks cover transparency, joint lifecycle and external changes; actual rig,
visual appearance and damage registration remain unverified in Roblox. Full
source integration remains incomplete.

## Custom pitch and animation

Added an opt-in Backtrack-inspired custom-pitch namecall hook scoped to the
current replicated Remotes/UpdateTilt RemoteEvent and game-originated
FireServer calls. It rewrites the first four arguments as in the source,
forwards remaining arguments and return values, and becomes inert on disable
or unload. It intentionally does not rewrite executor-originated anti-aim
calls. Projectile/feedback hook coexistence is covered in both mocked hook
orders; live method semantics, server acceptance and the reported damage
problem remain unverified.

Added custom character animation playback using a numeric Roblox asset ID,
looping track, time position and speed. Only the script-created track is
stopped/destroyed; it does not stop other animations as the source sometimes
does. Load failures retry slowly and repeated identical warnings are deduped.
Animations may replicate or be rejected depending on Roblox/game permissions.
Mocks cover creation, replacement, failure, death and cleanup; actual asset
permissions and gameplay require Roblox verification. Full integration remains
incomplete.

## Tomboy comparison and selective integration

The third source overlaps heavily with Pin.Reta and Backtrack. Tomboy's wider,
target-sorted manipulation search and buffered cached origin are useful where
Pin.Reta's five-direction, 15-stud search misses openings. The build now uses a
bounded, resumable adaptation (up to 50 studs; 100 candidates per scan), with
line-of-sight revalidation and a selectable Tomboy-style AimPart rotation or
Pin.Reta-style position-and-rotation. It keeps the existing scoped projectile
and shot-time position hooks rather than importing Tomboy's global synthetic
Raycast hook, broad attribute rewrites or empty-mag RPC suppression. The
Tomboy method does not itself prove that the server accepts the offset or that
tracers/damage match it; both methods need live testing, particularly with
instant hit and wallbang. Long-distance scans can take several intervals.
Old bullet-hook managers are disabled on reload so their prior behavior does
not override the new method.

Added optional Tomboy-inspired rainbow and health-reactive Highlight colors,
fill/outline pulse, pulse speed and saturation. Existing static chams remain
the default. This is not a complete port of Tomboy's chams (visible/occluded
split, strobe and material passes are not included here). Backtrack remains the
basis for ESP layout; Pin.Reta remains the basis for movement and projectile
tracers. Tomboy hitscan, instant Mosin, item finder, other
chams modes and other source-specific behaviors have not been fully ported or
verified. Mock tests and compilation do not establish in-game behavior, server
registration, executor compatibility or anti-cheat bypass; full three-source
parity remains incomplete.

## Tomboy chams follow-up

Added optional visibility-split coloring, team color mode and fill strobing to
the existing Highlight chams. Visibility split uses the same per-character,
quarter-second raycast cache as the ESP visible flag, and forces AlwaysOnTop
while enabled. Rainbow and health colors take precedence over the split;
split takes precedence over team color when occluded. Team color falls back to
the configured fill for NPCs. Strobe takes precedence over fill pulse while
it is off. These are local Highlight effects, not the original material pass;
visibility and actual rendering need in-game verification. The replicated item
finder already exists in this build, despite the preceding comparison listing
it among incomplete Tomboy behaviors; its UI and display differ from Tomboy's.
Full source integration remains incomplete.

## Instant equip camera models

Adjusted the opt-in Pin.Reta instant-equip implementation using Tomboy's
camera-child model discovery: it now checks all camera-owned models rather
than only the first model, excludes the local character, and finds animators
that arrive after the model. Only playing tracks named Equip are advanced.
On disable/unload it restores a track's previous speed only if the current
speed is still the value this feature applied, so later external changes are
not overwritten. This is client animation manipulation; server equip timing,
actual viewmodel structure, and possible effects on other camera-owned models
remain unverified. Mocks cover multiple models, exclusion, unrelated tracks,
and restoration. Full integration remains incomplete.

## Text target status

Added Tomboy-inspired optional text indicating visible, manipulated or hidden
next to the crosshair (or below the FOV circle), with size and offset controls.
The status uses the selected target and the current target's cached
manipulation origin; it describes client-side visibility/search results, not a
server-accepted shot. The existing status bar now updates after manipulation
selection too, avoiding display of a previous target's origin. Drawing
creation, states, positioning, hide and cleanup have mock coverage; actual
Rendering and manipulation/damage require a live test. Source integration
remains incomplete.

## Backtrack transform, inventory and menu integration

Added independent opt-in local-space position and rotation spoofers, static
rotation on three axes, and independently enabled pitch, yaw and roll spin with
speed controls. The rotation is composed with the existing desync transform;
shot-time manipulation takes precedence. Fly, TP kill, peek, underground and
third-person transform owners are kept from running concurrently. Spoofed
transforms use the existing restore/index hook and remain experimental: they
may conflict with game replication, other scripts or anti-cheat, and are not a
verified bypass. Spin speed is frame-time normalized rather than the source's
per-render-frame increment. Avoid enabling these while testing damage unless
the interaction is intentional.

The inventory viewer now has Backtrack-inspired Hotbar, Armor, Miscellaneous
and Containers visibility filters based on replicated Slot and Inventory data,
optional attachment rows, and alphabetical display sorting. Nested container
contents still require Include clothing contents; the panel can only show
replicated items, and the estimated value remains the whole scanned inventory,
not just visible rows. Classification and layout approximate Backtrack rather
than reproducing its grouped/stacked sections.

Added optional menu-open blur and menu tween easing style/direction settings;
blur is independently created and removed, and the Original easing settings
preserve existing behavior. New helpers, preference application, cleanup,
section classification and spoof math have focused mocks and the script
compiles. Real executor, rendering, transform timing and server behavior remain
untested. Full three-source integration remains incomplete.

## Backtrack hit effects, audio and inventory follow-up

Added four selectable Backtrack particle textures (Glow, Shards, Shine, Star)
plus the existing Classic option, multi-selection, independent color and
lifetime. Particles share a bounded total emission count and their temporary
anchors are cleaned on unload. These reuse source asset IDs but approximate
rather than reproduce each source emitter's motion. Hit effects still depend
on heuristic client confirmations and require the experimental feedback hook;
they do not establish server damage registration.

Added Arrow and Heart line-based hitmarker shapes (approximations of the
source's externally hosted images), gun replacement pitch with a matching
test button, and ownership-aware restoration of gun sound ID, volume and
pitch. Added optional grouped inventory section headings and independent item,
attachment and heading text colors; this uses the existing replicated inventory
and is not Backtrack's full stacking layout. As before, the reported hit
feedback/damage issue and appearance issues require live verification. Mocks
cover texture selection, emission, cleanup scheduling, marker geometry, sound
restoration, grouping and color callbacks; compiler and regression suite pass.
Full three-source integration remains incomplete.

## ESP presentation batch

Added independent font choices for the name, secondary name, distance, weapon
and health text, and for each of the five world ESP categories (corpse, dropped
item, vehicle, exit and helicopter). Each world category also has an optional
independent text size. Global font and size remain the default. The available
fonts are the executor's four Drawing fonts rather than Backtrack's full font
library; NPCs currently share player text settings.

Added a linear animated health bar with duration, optional background and
outline with independent colors, an optional three-color segmented gradient,
health-number placement and a separate glow color. Added FOV line thickness.
Health animation is a local display approximation, not server data; the
three-color setting applies to the existing segmented gradient. Mocks cover
font fallback/category controls, health interpolation, character replacement,
colors and outline lifecycle. Compilation and regression tests pass; Drawing
support, live performance and actual game rendering remain unverified. These
are individual presentation controls, not a claim of complete source parity.

## Feature hotkeys and target/flag presentation

Added configurable keyboard bindings for 20 existing features (camera/silent
aim, auto shoot, triggerbot, manipulation, anti-aim, fake lag, position and
rotation spoofing, speed, fly, third person, freecam, player/NPC/corpse ESP,
crosshair, target info, inventory and tracers). These are **20 bindings for
existing features**, not 20 newly implemented gameplay mechanics. Each defaults
to unbound and supports toggle or hold. They use the original toggle callbacks;
input is ignored while the menu or a text field is open, and held toggles are
released on focus loss, menu opening, binding changes and unload. If duplicate
keys are assigned, the first listed action wins. Hold mode only turns off an
option it turned on, but cannot distinguish another script independently
setting the same option during the hold. These controls may activate real
input or experimental transform/hook behavior; live key events and game effects
are unverified.

Added Backtrack-inspired animated target-HUD health with configurable easing,
direction and duration, and independent outline/color controls for the four
existing ESP flags plus a shared flag font. Animation resets when the target
changes. Four Drawing fonts are provided rather than Backtrack's font library,
and OutlineColor depends on executor Drawing support. Focused mocks cover
input gating, duplicates, hold/focus cleanup, target changes and easing, plus
flag style callbacks. Compilation and the regression suite pass. No Roblox or
Real runtime was available; full integration and damage behavior remain
incomplete/unverified.

## Inventory, finder, hotkey HUD, fly and skin discovery follow-up

Added Backtrack-style optional leaf-item stacking, replicated CallSign labels,
and nested ObjectValue attachment rows. Stacks only merge matching leaf items
within the same parent container; attached items and containers remain separate.
The finder now walks only replicated Inventory/Attachments hierarchies instead
of matching arbitrary metadata descendants, resolves ObjectValue names and caps
work at 1,000 nodes per player. Added a Pin.Reta/Tomboy-inspired finder glow,
optional hide-when-empty and scan interval. The finder remains limited to
replicated inventories, and its glow is a UIStroke approximation.

Added an optional draggable Gamesense-style feature-hotkey HUD with active-only
and hide-empty options. Added Backtrack-style fly speed multiplier and optional
LeftShift descent while preserving the existing Pin.Reta LeftControl default.
Both fly and any actual server movement remain experimental.

Fixed skin discovery and local unlock-folder population to include Tomboy's
exact `SkinPacks` folder spelling. This repairs one missing source path only;
it does not prove that purchases, selected skins, rendering or damage work on
the live game. Focused mocks cover stacking scope, CallSign and nested
attachments, finder scope, hotkey HUD, fly movement and SkinPacks lookup and
population. Compilation and the regression suite pass. This batch is fewer than
the requested 20 independent new gameplay features; full integration and live
verification remain incomplete.

### Latest integration: skin contract and body adornments

- The skin updater now defaults to the nil-reference `UpdateSkin` convention found in the supplied Pin.Reta/Tomboy sources, with the previous reference convention selectable. It checks for an appearance change and rolls back an unchanged or failed application; a change is not proof that the requested skin rendered correctly. Switching contracts restores painted models. Requires live testing against the current game and executor.
- Added Backtrack-inspired player and NPC body box adornments and separate glow toggles, colors, opacity, glow shading and intensity. These are distinct from the existing Highlight/material chams, operate on recognized direct body parts, follow ESP visibility and Drawing availability, and clean up when hidden or on errors. They are a scoped approximation, not full Backtrack glow parity, and require live rendering and performance testing.
- This batch does not constitute 20 independent gameplay mechanics and does not close the remaining parity gaps in this audit. Skin rendering and damage registration remain unverified in Roblox.

### Body chams source-parity follow-up

Added independently configurable NPC body-adornment styling (main/glow color,
opacity, glow shading and intensity), opt-in so saved player styles remain the
default. Matching Backtrack more closely, head adornments use the source's
fixed head dimensions, glow uses its original Z-index, and intensity scales
color without clipping it to one. The actual Roblox rendering of HDR Color3
values remains unverified. Body adornments are also destroyed when the camera
or Drawing support is unavailable, avoiding stale adornments. Focused mocks
cover the NPC styles, head dimensions, intensity and camera-loss cleanup;
Luau compilation and the regression suite pass. This is not 20 independent
features or full source parity; live gameplay, damage and rendering remain
untested.

### Server utilities follow-up

Integrated Backtrack-inspired buttons to copy the JobId, PlaceId or a safely
quoted same-instance join script, test normal or flashing notifications, and
rejoin the current instance. Rejoining requires two button presses within five
seconds and rejects an empty JobId; executor clipboard and teleport failures
are reported locally. The buttons do not automatically copy or teleport. The
removed output/session windows remain absent. Focused mocks cover quoting,
confirmation expiry and error paths; compilation and regression tests pass.
Roblox teleport and executor clipboard compatibility are not verified. This
batch is fewer than 20 independent features, and parity remains incomplete.

### Predicted shot impact follow-up

Integrated a Backtrack-inspired predicted shot impact marker, with material,
color, opacity and lifetime controls. It is separate from the existing
sound-associated confirmed-hit visualization: it shows only the target point
passed to the existing redirected-shot observer, not an actual collision or
server-confirmed hit. Tracer and predicted impact share a guarded visual
dispatcher; turning one off leaves the other active, with bounded marker
retention and cleanup on disable/unload. Mock tests cover coexistence, settings,
cleanup and the no-target case; the Luau compiler and regression suite pass.
The existing bullet hook and effects must still be tested in the live game,
including whether damage registers with each enabled. This batch is fewer than
20 independent mechanics and does not complete source parity.

### World ESP styling follow-up

Added separate icon opacity for each Backtrack world ESP category (corpse,
dropped item, vehicle, exit and helicopter), plus independent own-corpse text
opacity and icon color/opacity. As in the prior implementation, own-corpse
identification assumes the replicated corpse model is named for the local
player; non-item icons still need asset IDs. World ESP text now hides alongside
icons if the camera or Drawing API is unavailable. The new icon opacities are
independent of text opacity. Mocks cover every category's control, own-corpse
styling and camera-loss hiding; compiler and full regression suite pass. These
are style controls and a cleanup fix, not 20 new mechanics. Actual replication,
asset availability and rendering remain unverified in Project Delta.

### Target dead check and hotkey expansion

Added Backtrack's optional dead check for player/NPC target selection. It is on
by default to preserve prior behavior; turning it off permits targets with a
Humanoid whose health is zero, but does not allow missing Humanoids. Existing
vehicle selection remains unchanged. Added 20 more unbound-by-default
feature-hotkey entries for existing targeting checks, resolvers, weapon mods
and movement options, using the existing toggle/hold safety and HUD. These are
bindings for existing features, not 20 new gameplay mechanics. Duplicate keys
still use the first entry; hold bindings retain the documented ownership
limitation. Focused mocks verify dead-check selection and the expanded hotkeys,
including a static check that each target toggle exists. Compilation and the
regression suite pass; actual game targeting and input remain unverified.

### Notification and sound-preview follow-up

Integrated Backtrack's independent join, leave and report notification
lifetimes and report-volume control; the same optional duration and sound-volume
controls are also available for flare and drop categories. Overrides default
off so existing global settings remain effective. Added explicit local previews
for headshot, body and kill sounds, respecting each style's selected sound,
volume and pitch; a new preview destroys the prior preview and unload cleans it
up. No hit remote is used by previews. Focused mocks cover overrides, fallback,
preview replacement and cleanup; compiler and regression tests pass. Sound
assets and event timing require live testing. This is fewer than 20 independent
mechanics, and full source parity remains incomplete. The original Backtrack
aspect-ratio camera transform was reviewed but not included in this batch.

### Menu organization and adaptive performance

Added visible names to the existing six tabs and split the larger targeting,
ESP/chams, world ESP, movement, viewmodel, inventory, audio and hotkey groups
into separately scrollable named sections. Control flags and callbacks remain
unchanged; existing configurations should continue to load. Section routing is
based on control flags and label names, so some miscellaneous controls remain in
their original sections and this is not a complete manual review of every
control's placement. A static comparison found no existing literal flags removed.

Added an opt-in **Settings → Performance → Adaptive background refresh** mode.
It uses smoothed frame time and hysteresis to lower player/world ESP, inventory
and finder update rates at low FPS while respecting slower user-selected rates.
Camera, aiming, movement, input and hooks are not throttled. Disabling the mode
restores the configured update intervals. The FOV glow also skips redundant
per-frame drawing property writes while disabled. The mode is not an FPS cap or
a guarantee of 60 FPS, and no live 10–60 FPS performance measurements were
possible here. Compilation and focused/full mock regressions pass, including
section routing, saved flag checks, adaptive transitions and glow cleanup. The
reorganized GUI, layout, executor support and performance still require
in-game testing.

### Disabled-feature rendering optimization

Player and NPC ESP now skip shape allocation and character inspection while
their respective ESP is disabled, hiding already-created drawings and chams on
the transition. Skeleton lines are created only when skeleton rendering is
actually enabled; disabled skeletons skip body-part lookups. The crosshair
skips geometry, colors and Drawing property writes while disabled, hiding
existing objects on transition while retaining its spin phase. The two target
status displays reuse one visibility check per render update; shot visibility
checks remain independent because camera aiming may change the camera later in
the frame. Mock tests cover disable/re-enable, lazy skeleton creation, crosshair
cleanup and status visibility caching. Luau compilation and the full regression
suite pass. FPS, memory impact, executor Drawing behavior and in-game visuals
have not been measured or verified; no FPS target is guaranteed.

### Source integration and performance continuation

- Added Backtrack's opt-in aspect-ratio camera matrix scaling with horizontal
  and vertical controls and ownership-aware restore on camera replacement,
  disable and unload. The transform is experimental and can conflict with
  camera aim, freecam or other camera scripts; Roblox CFrame/render behavior is
  not verified. This supersedes the earlier note that it was not included.
- Added an explicit FPS-cap value/apply/restore control for executors exposing
  `setfpscap`. It does not run automatically and cannot increase FPS. Original
  cap restoration requires a working `getfpscap`; if unavailable the UI warns
  that the user must restore manually. External cap changes are not overwritten
  when detected.
- Added Tomboy's feature labelled "Instant Mosin (R7)" under its actual
  operation: an opt-in local RecoilStrength override for all replicated
  `AmmoTypes` children. It uses the source value 1, picks up new ammo entries,
  and restores original or subsequently observed external values when still
  owned. It is not proven to make a Mosin instant or affect server behavior;
  changes can interact with other local scripts and game updates.
- Added Backtrack's health-bar animation test, previewing existing tracked
  health bars without permanently enabling health animations.
- Sound replacement scans now process in batches, coalesce requests, rescan if
  settings changed mid-scan, and cancel before restoration/unload. The initial
  `game:GetDescendants()` still constructs a full list, so this does not remove
  all possible hitches.

Compiler and focused/full regression tests pass, including camera restore,
cap ownership, audio scan cancellation and ammo attribute restoration. Live
performance, executor API support, rendering and combat/damage remain untested.
This is not 20 independent new mechanics and does not complete three-source
parity. Existing known gaps, including exact ESP/crosshair/chams and particle
parity, remain.

## Packet autoshoot and world ESP master follow-up

Added an opt-in experimental Tomboy-inspired packet autoshoot using the source's
FireProjectile and ProjectileInflict calls, with bounded cadence, target and
weapon checks, visibility option, one request in flight and cancellation of
pending inflict on disable/unload. It pauses for triggerbot or mouse auto shoot.
A yielding server invocation cannot be cancelled and can leave the feature busy
until it returns. Manipulated origins are only used while recently refreshed.
Tomboy's apparent prediction and hitscan parameters are unused in its source and
are not implemented here. Remotes cause real game actions: server acceptance,
damage registration and executor compatibility have not been verified.

A default-on world ESP master toggle clears drawings/icons and skips background
world rendering when disabled. Mock tests and compilation do not measure FPS or
verify live rendering. This follow-up is not 20 independent features and does not
complete source parity.

## Tomboy streaming and chams follow-up

Added opt-in force streaming for players whose character root is not currently
available, using the source's replicated `Status.UAC.LastVerifiedPos` and
`RequestStreamAroundAsync`. The integration checks range and vector validity,
rotates between candidates, limits starts to one per half-second with a
per-player cooldown, and allows only one outstanding request. Disable/unload
prevents new requests but cannot cancel an already-yielding Roblox request; if
it never returns the feature stays busy. Streaming is advisory, may increase
bandwidth and memory, and does not guarantee a character will load. This is not
an FPS optimization or a promise of seeing every player.

Added optional outline strobe and rainbow outline, plus source-inspired pulse
intensity for existing Highlight chams. Intensity affects animated transparency;
the existing base transparency and rendering system remain unchanged. These
are adaptations rather than exact Tomboy chams material/rendering parity.
Compiler and regression mocks cover streaming eligibility, throttling,
round-robin, cancellation boundaries, cleanup and chams settings; live
streaming, visual behavior, executor compatibility and performance are not
verified. This follow-up does not add 20 independent mechanics or complete
source parity.

## Tomboy world-visual follow-up

Added the ten Tomboy skybox presets (Default, Nebula, Blue Nebula, Setting
Hills, Blue Aurora, Red Aurora, Pink Vision, Twilight, Distopia and Peaceful)
with None as the inactive default. Existing Sky texture properties are restored
when they still match our writes; changes observed while the preset is active
are retained as the values to restore. A Sky created by the script is removed
on disable if its textures are still owned. Replaced Sky instances are handled
on the next one-second update. Added opt-in hiding of Terrain Clouds with
original-state restoration and replacement detection. Other scripts modifying
the same properties between scans can still conflict; Roblox rendering and
asset availability are unverified. Regression mocks cover preset switching,
external changes, created/replaced skies and cloud restoration, but are not a
live visual test. The presets are options within one feature, not ten separate
mechanics; this work does not meet the 20-feature target or complete parity.

## Experimental OverTonight v2 UI build

The supplied `UI.txt` is staged as `ui/overtonight_v2.lua`, excluding its demo.
`scripts/build_overtonight_test.py` embeds it and `ui/compat.lua` into the
standalone `gamesense_overtonight_test.lua`. The original `gamesense_combined.lua`
remains unchanged as a fallback. The experimental build uses the new menu for
the existing tabs and organized sections; the legacy UI core remains hidden as
the host for the existing HUD, watermark, notifications and cleanup. Those
legacy overlays are not fully restyled to the new UI. Menu visibility is bridged
to the gameplay input guard, and the menu key and unload are bridged as well.

The adapter maps existing flags, controls, callbacks, dynamic lists and the old
config format. Dropdown popups are height-bounded and scrollable; popup placement
is constrained to the viewport; search is debounced; executor UI parenting uses
`gethui` when available. Animation is enabled by default and glow is off; disabling animations skips
Tween creation. Menu scale, compact layout, animation, glow, easing, direction
and speed are exposed in Settings. These changes are not measured FPS improvements.

Luau compilation, adapter mocks, static literal-flag comparison and the existing
regressions against both builds pass. They do not instantiate the real Roblox UI
or establish Real 3.2.2 compatibility, visual correctness, all callbacks, menu
input, saved configuration round trips, or gameplay. In particular, the adapter's
text boxes apply callbacks on focus loss rather than each keystroke; the new
library's list is represented as a dropdown. Test menu navigation, resizing,
search, keybinds, color pickers, dynamic player/item lists, save/load, unload and
combat interactions in-game before using this experimental build. There is no
claim of complete organization, full parity, or performance targets.

### Feature hotkey capture follow-up

In the experimental new-UI build, all existing feature hotkey key selectors
now use the same click-to-bind key style as the menu key instead of a list.
Escape clears a feature key; mouse bindings and right-click mode selection
are supported as described in the follow-up below. Existing feature-key
flags, config values, hotkey ordering and release behavior are retained. The
new UI allows additional keyboard keys, while duplicate bindings still use the
first action. Starting another capture cancels the prior capture, and unload
cancels a pending capture. The original Gamesense fallback is unchanged.
Mock tests cover capture, replacement, clearing and saved flag setters, but
input behavior and config round trips still require live executor testing.

### Mouse bindings, animation and tab organization

The experimental UI now starts with its smooth transitions enabled; Settings
controls animation, easing, direction and speed. Initial control creation avoids
startup tweens and decorative effects update at most 30 times per second while
the menu is open. No Roblox FPS or animation measurements are available.

Feature key controls support right-click selection of Always on, Hold or Toggle.
Always on enables the feature and re-enables it if disabled; a rejected enable
is not repeatedly retried until the mode is changed. Hold releases on input end,
focus loss or menu opening. Mouse buttons 1–5 can be bound when the client
reports them; side buttons navigate back/forward while the menu is open, except
during key capture. Roblox/executor support for buttons 4 and 5 is not guaranteed
and cannot be emulated when no input event is exposed. Menu/other legacy keybinds
remain keyboard-only. Flags and serialized feature key/mode values are retained.

The experimental menu groups combat, ESP, player exploits, game misc and
settings/configs into their respective tabs; existing hotkey controls are routed
by action. Some categories have subjective boundaries: camera, crosshair,
world, viewmodel and game utility controls are under Misc; inventory viewing
and local self chams are under ESP. Legacy HUD and notifications still use the
old style. Mock tests cover routing, key capture and the feature binding engine;
actual input delivery, popup placement, animations, GUI layout, config round
trips, and compatibility with Real 3.2.2 remain unverified in Roblox.

### Inline toggle bindings

In the experimental OverTonight build, the feature hotkey labels are attached
to the right side of their corresponding toggle rows instead of appearing in
separate feature-hotkey sections. After UI construction, remaining flagged
toggles also receive an inline binding, unbound by default. The prior feature
key and mode flags are retained for config compatibility; newly exposed
bindings use the same naming convention. Right-click the inline key for its
mode; Escape clears it. The standalone hotkey HUD remains optional under
Settings. The toggle button's clickable width excludes the inline binding.

The hotkey engine now builds a first-match index lazily after bindings change
instead of scanning all entries for every input, preserving duplicate-key
ordering and Hold/Toggle/Always on behavior. Tests mock row layout and click
regions, dynamic registration, key selection, flags, and the hotkey engine.
Actual placement, hit testing, side-button input and configuration restoration
still require testing in Roblox/Real 3.2.2; no FPS gain has been measured.

## OV-X old UI restoration

The published test and main standalone paths now both use the original
Gamesense UI, with a separate header for the supplied new UI's logo asset and
OV-X branding. A drawn mark is shown while the asset is unavailable. Header
space is reserved above both tab panels and the sidebar; original resizing,
scrolling and dragging remain in place. Movement controls are grouped under
Player, item actions and world/camera controls under Misc, and inventory/look
indicators under ESP. Existing flags remain unchanged. No live Roblox rendering
has been verified. The old UI's feature-hotkey bindings remain in Settings,
not inline on every toggle; the inline keybind interface belongs to the
experimental new UI and has not yet been ported to the restored UI.

Added an opt-in packet-shot visual tracer that uses the existing client tracer
styles and requested manipulation origin after the packet inflict request. It
is not confirmation of a hit or damage. The experimental new UI generator now
writes `gamesense_new_ui_experimental.lua`, not the published test path.
This is a partial integration, not full parity with the three sources; neither
executor behavior nor server acceptance has been tested here.

## Restored UI inline feature bindings

The old UI now attaches a key control to every registered feature toggle,
including dynamically discovered toggles. Left-click captures keyboard or
supported mouse input; Escape clears it. Right-click opens a shared mode picker
for Always on, Hold, or Toggle. Controls reserve space next to color pickers
and keep the existing `feature_key_*` and `feature_key_mode_*` config flags.
The separate per-feature Settings list is removed; the optional hotkey HUD
settings remain. The hotkey engine preserves first-match duplicate behavior,
releases holds on focus loss/menu open, and rejects unavailable keys. Mouse side
buttons depend on what Roblox/executor input events expose. This supersedes the
previous note that inline bindings were not ported. UI behavior and gameplay
still need a real Roblox/Real 3.2.2 test; this update does not establish full
source parity or implement twenty additional source features.

## Tomboy CreateBullet auto shoot

Added an opt-in module auto shooter based on Tomboy's separate
`shoot_weapon` path: it resolves the equipped weapon, magazine AmmoType,
viewmodel AimPart, character weapon and `Modules.FPS.Bullet.CreateBullet`,
then invokes the same argument shape. It uses the existing target selection,
optional visibility check and weapon FireRate multiplier; it pauses while
triggerbot, mouse auto shoot or packet auto shoot is enabled. One request can
be in flight, and generation and object checks prevent firing after a yielded
module load completes if the feature was disabled or the weapon changed.
Requires and CreateBullet can yield and cannot be forcibly cancelled. This
calls a game function that can cause actual shots; silent aim is separately
required for its redirection hook, and hook availability, shot behavior,
server acceptance and damage remain unverified.

The packet-shot visual now follows Tomboy's muzzle origin when available,
while retaining manipulated/freecam origins and leaving the packet direction
unchanged. Tracers are not evidence of server damage. Focused mocks cover
argument shape, visibility, competing shooters, cancellation and muzzle origin;
real Project Delta/Real 3.2.2 testing is still required. This is one additional
mechanic and a tracer fidelity improvement, not twenty mechanics or full parity.

## Backtrack inventory colors and manipulation freshness

Added Backtrack's distinct stack-count and item-amount colors to the inventory
viewer. They color the count/amount portions independently of the item name;
section and attachment colors remain separate. RichText now escapes replicated
item names and callsigns before rendering, including for section and attachment
rows. These controls change display only and cannot expose unreplicated items.

Manipulated-origin checks for triggerbot, projectile hooks, status indicators,
and the short desync shot window now require the same live target and an origin
scanned within 0.2 seconds. Module auto shoot also keeps manipulation target
scanning active when it is the only enabled shooter. This reduces use of stale
positions; it does not establish that shots or manipulation work in-game.
The colors and freshness logic have focused mocks, and both standalone builds
compile and pass regression checks. Rendering, behavior and server acceptance
are unverified in Roblox/Real. These are two appearance options plus safety
and fidelity fixes, not twenty independent source features or full parity.

## Backtrack FOV gradient follow-up

Added an optional GUI FOV gradient modeled on Backtrack's circular Frame,
UICorner, UIStroke and UIGradient arrangement. It has independent left/right
line and fill colors and opacity, plus gradient rotation and spin speed; the
existing fill toggle, radius, line thickness and outline remain in effect. The
legacy Drawing circle remains the default and is hidden while gradient mode is
active. GUI instances are created only on first use, color/opacity sequences
are rebuilt only when settings change, and the overlay is hidden or destroyed
with the existing lifecycle. This relies on the existing Drawing-based FOV
path; it is not a replacement for unavailable Drawing APIs. Backtrack's separate
image-based FOV glow asset has not been ported.

Focused mocks check creation, configuration, caching, hiding and teardown;
Luau compilation and both regression suites pass, but no Roblox renderer or
Real 3.2.2 runtime was available. This is one visualization feature with eleven
related controls, not twenty separate gameplay mechanics. Full source parity,
in-game rendering, performance and server behavior remain unverified.

## Backtrack crosshair UIGradient renderer

Added an optional `UIGradient` renderer for the existing crosshair gradient,
modeled on Backtrack's Frame/UIGradient/UIStroke spokes. It uses the existing
inner/outer colors and opacity, geometry, position, width and outline settings;
the segmented Drawing renderer remains the default. UI spokes and gradient
sequences are created lazily, reused, hidden on disable or renderer change,
and destroyed on unload. GUI outline replaces the Drawing outline in this mode
to avoid one renderer obscuring the other. This is still driven by the existing
Drawing crosshair path and does not provide a no-Drawing fallback. Focused mocks
cover geometry, caching, opacity, outline and cleanup; real GUI rendering,
executor compatibility and performance remain unverified. This one optional
renderer does not complete source parity or the requested twenty-feature batch.

## Backtrack snapline gradient follow-up

Added independent snapline start, end and outline opacity from Backtrack's
visualization settings, multiplied by the existing overall line opacity. The
Drawing gradient interpolates the endpoint opacity across its existing segments.
An optional GUI Frame/UIGradient/UIStroke renderer follows the supplied source's
snapline layout and colors; Drawing remains the default. GUI objects are
allocated lazily, sequences are cached until appearance settings change, and
both renderer paths hide on target loss and clean up on unload. The new renderer
still depends on the existing Drawing-enabled target-line path. Focused mocks
cover endpoint opacity, geometry, reuse and teardown; Roblox rendering and Real
compatibility remain unverified. This update is three appearance controls and
one optional renderer, not twenty separate mechanics or full source parity.

## Backtrack weapon-audio presets

Integrated all 12 Roblox asset IDs from Backtrack's `custom_shoot_sound.sounds`
into the existing Custom gun sound selector: AWP, Bonk, Bow, Deagle, G3SG1,
M4A1 Suppressed, MK23-S, MSR, R8 Revolver, SCAR 20, SPAS-12 and Scout.
They are prefixed `Backtrack` to preserve the existing Pin.Reta choices and
saved config values. The existing local-only sound matching, volume/pitch,
preview, batched scans, and ownership-aware restoration are reused. Roblox may
block or remove audio assets, and names/templates may change with game updates.
Mocks check the exact source IDs, dropdown selection, local replacement and
restoration; playback and executor compatibility are not verified in Roblox.
These are twelve presets for one existing audio feature, not twelve independent
mechanics, and they do not complete the requested twenty-feature batch or full
source parity. Backtrack's other hitsound assets are downloaded externally and
were not available from the referenced GitHub location.

## Source crosshair timing and hitbox spelling

Added an optional Backtrack-style linear, reversing resize phase for the
existing crosshair length/gap animation. The existing smooth animation remains
the default; source timing uses the existing animation speed, and the rotation
speed control now permits negative values for reverse rotation. This is a
frame-time-based adaptation, not an exact reproduction of source frame-rate
behavior. Also reconciled Backtrack's `HeadTopHitBox` and Pin.Reta/Tomboy's
`HeadTopHitbox` spellings in single-part, multi-part, and random target
selection: the requested spelling is tried first and the source alternative
is used only if it is a BasePart. Existing picker/config values are retained.

Mocks cover the linear phase, reversal and hitbox-spelling paths; compilation
and regression suites pass for both standalone builds. Actual hitboxes,
rendering, aim behavior, frame rate and Real compatibility remain unverified.
This adds one animation mode, a reverse-direction option and a source
compatibility fix, not twenty independent features or full parity.

## Pin.Reta target panel K/D and time

Added opt-in target K/D and played-hours fields to the OV-X target panel,
using the supplied Pin.Reta panel's `Kills`, `Deaths`, and `TimePlayed`
attributes and the integration's existing `K_PVP`/`D_PVP` fallbacks. Reads
are limited to known replicated Statistics/WipeStatistics paths and cached for
one second per data instance; missing or unreasonable values display `--`
instead of an invented statistic. The panel grows only when a field is on.
The HUD now skips target selection and visibility checks entirely when hidden.
This differs from Pin.Reta's recursive search, so statistics at other paths
remain unavailable. Mock tests cover data selection, cache, invalid values,
layout and hidden HUD behavior. Compilation and regression suites pass, but
replicated schema, placement, frame rate and Real/Roblox behavior are not
verified. This is two display options and a disabled-state optimization,
not twenty independent features or complete source parity.

### Master-row options (incremental)
The restored UI now limits feature bindings to an explicit master list and adds a rotating gear on those rows. Explicit prefix-matched options in the same section collapse under their master (including NPC ESP); unmatched or separately routed controls remain visible to avoid hiding unrelated settings. Empty gears are dimmed. This is not yet complete grouping for every feature, and the experimental UI does not have the restored UI's gear layout. Existing feature values remain unchanged; old bindings on removed non-master actions are no longer registered. Roblox interaction, animation and side-mouse availability still require in-game verification.

### Expanded master controls
Added explicit master bindings for world ESP categories, finder, independent shooting modes, movement utilities, viewmodel/HUD and hit-feedback features. More feature-prefixed options now collapse under their same-section master, including player ESP and inventory appearance; unrelated and independently mastered controls are excluded. Rapid gear changes invalidate stale fade completions. Some options still reside in different sections or use nonmatching flags and remain visible; empty gears are dimmed. No live Roblox/Real validation was possible, and this is not proof of full source integration or gameplay functionality.

### Compact UI and branding
The restored UI fits section height to its canvas (up to 480 pixels); dragging the section resize grip opts that section out of automatic fitting, and its right-click calculate-height control restores auto sizing. The corpse master now lives with corpse styling, and UI test buttons / the watermark's test-build label were removed. A header feature search opens a collapsed matched group and navigates to the existing control. The ESP preview is an illustrative local mock, not the in-game Drawing renderer; it shows selected player or separate NPC settings and is visible only on the ESP tab while the menu is open. Added a spinning purple-tinted logo glow, a menu-only spinning custom cursor with cursor restoration, and logos on the watermark, target panel and shared HUD panels. Asset availability, cursor ownership, section layout, search navigation and preview fidelity require Roblox/Real testing. Some overlays are not shared panels and do not yet have logos or new transitions; the sidebar icons have not been replaced pending the desired assets. The experimental UI does not reproduce these restored-UI changes.

### UI layout follow-up
Section fitting now uses the list layout's content size, not the scrolling viewport's canvas size, so collapsed groups can shrink; manual sizing remains supported. Player movement is on the right column, hit and weapon audio are routed to Settings, and the requested tab icon assets are installed. Standalone descriptive labels are assigned to hover tooltips while attached color/key controls remain rows. Added a visible fallback glyph when the requested cursor asset does not load. Bunnyhop, movement overrides, rapid-fire delay and transform controls have expanded explicit master grouping. Automated mocks cover the fit calculation and source checks, but asset loading, pointer behavior, tooltip placement, animation, and full organization still need Roblox/Real verification. Some ungrouped controls and separate sections remain.

### Search dropdown and Backtrack glow controls
Rebuilt the restored UI search dropdown under the header field, with a debounced `| SEARCHING... |` state, ranked matches, scrollable results, section paths, dismissal and group-opening navigation. Search now excludes explanatory labels using explicit control metadata: Roblox object names are intentionally masked in executor environments, so testing `Instance.Name` previously failed and also kept some descriptions visible. Added opt-in Backtrack-inspired FOV glow endpoint colors and opacities; these blend the existing Drawing rings radially, not the original image's horizontal UIGradient. Existing glow appearance is unchanged when the option is off. Mocks cover ranking, masked names, search cancellation/selection, and glow interpolation; Roblox input, layout, rendering, and executor behavior remain unverified. This is one presentation feature with controls, not twenty additional mechanics or full source integration.

### Logo, icons and cursor follow-up
Removed the drawn substitute logo and made the supplied logo image visible immediately. The requested tab icon IDs and logo/cursor image IDs are still used directly; if Roblox does not load one, a guarded, shared retry inspects an unparented asset for a decal/image texture without running its contents. This may fail if the executor or asset permissions prevent access, in which case a console warning reports the ID. Cursor now has a separate high-display-order ScreenGui, keeps the regular system cursor visible while its image is unavailable, and restores the previous cursor state on close/unload. Its load/restore behavior and image-resolution fallback are mocked; asset permissions and actual in-game appearance remain unverified. The version field reads `OV-X asset fix 1` when enabled, allowing cached older builds to be distinguished.

### Empty tabs and asset legibility follow-up
Tab images are centered in equal-sized holders, untinted at full brightness, with a contrasting backdrop. The requested logo is enlarged by cropping its transparent padding. A tab transition generation guard prevents a delayed hide from moving a reactivated tab's contents off-screen; its race is covered by a Luau mock. Feature initialization is now protected and reports the stage and error visibly and in the console if it aborts; a loading notice appears if it has not finished after eight seconds. The actual cause of the user's blank tab is not known without a Roblox/Real runtime or its error output; the guard addresses one possible race, not proof that all features initialize. The full script has only compilation and focused mock coverage here.

### Section pages and targeting consolidation
The sidebar now centers larger supplied icon assets without duplicating their baked-in labels. Targeting, its HUD/line/shot-visual options, and timed target teleport share one section, with Targeting/Visuals page buttons; packet and module autoshoot remain independent experimental modes in the Targeting page, not separate tabs or new mechanics. Added two-page organization to player ESP, movement, weapon settings, inventory viewer and crosshair. Shared masters remain accessible on both pages, gear state and feature values are retained, and feature search selects the appropriate page. Other sections are unchanged. Focused mocks cover page switching, hidden gear children and preservation of values; live layout, navigation and gameplay remain unverified in Roblox/Real.

### UI organization follow-up
- World ESP categories and audio/feedback now share paged sections; detectors moved to Settings and item finder controls share the inventory section. Existing flags are retained. Module and packet auto-shoot remain separate masters with their own settings, rather than silently removing their hotkeys.
- Manipulation V1 corresponds to the former Tomboy direction-only origin behavior; V2 corresponds to the former Pin.Reta origin relocation behavior. Old dropdown config values are migrated. Source inspection alone cannot establish which is better in a live server.
- Dropdowns near the bottom prefer a side position; inventory uses a bounded icon grid with textual fallback for missing icons, adjustable row/column limits, and independent pointer movement. Refresh rates below the default may be expensive. Items beyond the configured grid limit are not displayed.
- Sidebar backing removed, search focus handling adjusted and look indicator made transparent. Rendering, search clicks, animations, asset readability, target-dependent HUD transitions and gameplay require live Roblox testing; this pass does not implement every requested HUD transition or tab animation.

### Section pages / gear startup correction
Core gear grouping and section page installation now run immediately after the hotkeys are attached, before optional config and library initialization. Config, search and watermark setup errors are isolated so they cannot prevent this organization. Searchable controls now retain explicit display-name metadata. Earlier initialization failures before hotkey creation are still reported by the startup diagnostic; this ordering change does not prove the cause of a particular live failure without that diagnostic.

### Compact section tabs
Section navigation now uses compact uppercase dark tabs with a purple selected outline, based on the supplied reference while retaining OV-X colors. Targeting has Aim, Silent aim, Trigger, TP kill, Auto shoot, and Visuals pages; packet/module auto-shoot remains on Auto shoot, with its own gear settings. Selected dropdown entries get an accent outline. Live rendering and clicking remain unverified without Roblox.

## Loader version profiles: source review and limitations

The supplied Backtrack source includes ESP styling, inventory viewer, hit sounds, weapon springs, gradients and configuration/UI features; the supplied Pin.Reta source includes target acquisition, inventory, projectile handling, manipulation and skins; Tomboy includes manipulation, module/packet auto-shoot, streaming and material chams. These are feature-coverage observations, not evidence that any implementation is better, compatible, complete, or successful on a live server. Existing implementation mappings and gaps above remain applicable.

The loader offers three feature tiers after successful initialization: V1 Initial (core controls), V2 Expanded (core plus more features such as silent aim, inventory and audio), and V3 Perfect (all integrated controls, including experimental ones). The tiers share one payload: restricted default-off features and restricted masters are turned off when a tier is selected, and their normal toggle, hotkey and config activation paths are blocked. Restricted config settings are skipped; default-on subordinate display/check options are retained to preserve core defaults. Config files are not rewritten. These checks are not a security boundary and have not been verified in Roblox; feature tier membership is based on current control metadata and section classification, so unclassified capabilities and direct internal calls may remain available. Rerun to choose another tier. “Perfect” is a tier name, not a claim of complete source parity or in-game reliability. Any initialization error remains visible rather than falsely presenting the build as ready.

### Pin.Reta crosshair timing continuation

Reviewed the supplied Pin.Reta crosshair controls and render loop (approximately lines 2390–2466 and 2870–2955). Added opt-in source-style rotation/resize phase and reversing logo-fade timing, with a separate resize toggle and speed control. The controls are in the Crosshair section's Motion page and in V3; V1 and V2 retain their existing feature tiers. They only change rendering when Pin.Reta geometry and source timing are both selected, preserving existing configurations. The normal line's distance formulas were already integrated; outline geometry and alternate shape are not reproduced exactly. The source's zero-gap division is guarded and logo alpha clamped for Drawing compatibility. Focused timing and tier mocks cover this incremental work; live rendering and full source parity remain unverified.

### Target weapon/attachment icons and comparison start
Added opt-in Pin.Reta-inspired target weapon icons, up to three weapons and four recognized attachment slots each, using only replicated inventory and item-icon data. The strip is parented to the target panel, clears on target loss/disable, and refreshes at most twice per second (immediately on target change). It is assigned to V3; existing target HUD defaults remain unchanged. Mock coverage exercises icon lookup, clothing exclusion, bounds, refresh and clearing. Actual Roblox rendering, asset replication and target behavior are unverified. See `source-feature-comparison.md` for the initial manual comparison; the rest of the source-by-source comparison is unfinished.

### Backtrack menu behavior continuation
Added opt-in, V2 shared-HUD edge/center snap on release after a 0.75-second drag, keeping live dragging responsive; unlike Backtrack this does not include ghost preview, menu-window snapping or resize snapping. Added opt-in V2 menu click audio in the unified Audio section with an explicit Roblox asset ID and volume; no external audio is automatically downloaded and original Backtrack click presets are not bundled. Mocks cover snap math, click asset validation, menu bounds, throttle and tier gating; actual dragging, GUI insets and audio playback require Roblox verification. The full three-source comparison and remaining integration are still unfinished.

### Pin.Reta target panel colors
Added optional target-panel background, border, accent and glow color/size controls based on Pin.Reta, assigned to V3 and grouped under Target info. Default theme and existing transparency are preserved; health gradients retain priority when enabled. The glow is an approximation using a UIStroke instead of the source's six Drawing outlines. Focused mocks cover opt-in application, theme restoration and tier gating; live Roblox rendering and full source comparison remain unverified.

### Sidebar assets and HUD drag management
Replaced the six tab IDs with the latest supplied `rbxassetid://` values and standardized all icons to a centered 62×62 square in 64px rows, with explicit tab ordering and no extra backing. Asset-internal padding, permissions, and actual appearance need in-game verification. Added a V2 opt-out for dragging shared HUDs and the target panel, preserving enabled-by-default behavior and respecting the separate inventory-drag setting. This is a subset of Backtrack UI Management, not a complete source port.

### Incremental target indicator comparison
Backtrack has a target-update delay and configurable health tween/color behavior. V2 now offers an optional target-panel character switch interval (`target_info_switch_limit` and `target_info_switch_interval`), inherited by V3; V1 retains immediate switching. First acquisition and target loss remain immediate; health and other display fields continue updating. This differs from Backtrack's throttling of target-update calls and is not full parity. Existing V2 health animation uses easing for the bar but displays numeric health immediately; V3 now optionally animates the number. See `source-feature-comparison.md`; Roblox runtime testing and the broader three-source comparison remain outstanding.

### Version picker and navigation refresh
The picker now retains the supplied logo and uses a black/purple halo, tier cards and glossy gradient headings. The reference image is a picture of lettering, not an installable Roblox font asset; built-in GothamBlack with gradient and stroke approximates its style for prominent headings rather than feature controls. Sidebar selection and hover receive purple accents without changing icon bounds. The custom cursor uses a ScreenGui above the intro and remains active while the picker is shown, with the system cursor as the asset-load fallback. Mock tests check selection and cursor lifecycle; real Roblox font appearance, asset loading, input, scaling and rendering remain unverified.

### Incremental watermark and HUD snapping comparison
The watermark now averages frame intervals instead of using the instantaneous reciprocal of one frame, inspired by Backtrack's interval-based FPS counter; existing watermark controls remain V1 and inherited by V2/V3. Tomboy also has a draggable watermark. The existing V2 opt-in HUD snap now includes the target panel (V3 inherits it), after the same 0.75-second threshold used for shared panels. No snap ghost, menu resizing, or watermark snapping is included. Actual FPS display, dragging and viewport/inset behavior require Roblox testing; this is not a complete source comparison.

### Incremental ESP health-bar comparison
Backtrack supplies easing style and direction for its category-specific animated health bars; the inspected Pin.Reta and Tomboy drawing paths instead calculate the current fraction for segmented bars. V2 retains existing linear health animation; V3 adds an opt-in easing curve with direction and several built-in styles. V1 retains basic ESP. The merged controls are shared for player/NPC rendering and are not a full Backtrack implementation. Mocks cover interpolation, interruption and tier gating; live rendering is not verified. Further source features and tier assignments remain under review.

### Incremental target HUD numeric and name comparison
V3 adds optional linear health-number animation when target health animation is enabled, inspired by Backtrack, plus optional `DisplayName (@Name)` player titles inspired by Tomboy. V2 retains immediate health text and account-only names; V1 does not expose target info. Target loss, disabled HUD and character changes reset animation state; the numeric format remains HP/max HP. Tests exercise interruption, fallback, HUD update and tier gating, but Roblox behavior is unverified and the larger comparison remains incomplete.

### Picker, navigation and input clarity
The version picker now crops the supplied logo asset within a visible badge, uses the existing image resolver and displays an OV-X fallback while the image is not loaded. The picker fades in, its outer stroke pulses, and hovered choices animate their border and glow. Asset permission and the actual image's internal content remain dependent on Roblox; the fallback is text, not a replacement logo. Settings is pinned at the bottom of the sidebar and the other tabs scroll if the window is too short. Sky/target peek controls and their movement warning are routed to Combat; the underground resolver remains in Player Exploits. Feature text boxes now show their names and placeholders, including ID and item-name examples. Parenthesized experimental/spring suffixes were removed from feature names without changing flags or removing other cautions; this does not establish that those features are reliable. Mock/source tests and Luau compilation pass; real layout, scrolling, pointer interaction, assets and animations still require Roblox testing.

### Inventory grid and dropdown dismissal
The inventory grid now scrolls vertically and renders all collected rows instead of limiting display to the visible row count. The former 200-row collection cap was removed; nested inventory/attachment traversal remains limited to 32 levels. Enabled section and clothing filters still govern what is collected, and only replicated items can be shown. Missing or unloaded icons use a wrapped text fallback; item hover shows a name and icon stacks show quantities. The scroll position is retained on refresh, clamped after shrinking and reset when the target changes. Dropdowns and multiselects close on an outside click or Escape; clicking their visible anchor still toggles them, including an overlap fallback. Mocks cover 250 collected items, scroll lifecycle, and popup hit testing; in-game wheel input, scaling, icon permissions and screen-inset positioning still need testing.

### Incremental registry-backed 3D ESP preview
Replaced the old silhouette with a ViewportFrame/WorldModel preview and an explicit extensible registry. Six character preview adapters use live state, not a separate settings copy, but they approximate the live Drawing renderer and do not cover all settings/features or world ESP. Existing live ESP was not replaced. The registry only discovers features explicitly registered with it; arbitrary future code is not automatic. See `esp-preview-architecture.md` for the integration API, partial inventory, rig and fidelity limitations, and unverified Roblox behavior. This is not the full universal preview requested.


### Preview color and fidelity follow-up
The player/NPC preview now reads the live flat-color selection and NPC override, uses separately styled colors where enabled, and approximates box gradients/glow, second names, health animation/background and clone-tint chams. The live rendering comparison and remaining gaps are recorded in `docs/esp-preview-architecture.md`; this is not a complete three-source feature parity or an in-game validation. Existing version gating is unchanged.


### ESP appearance organization
Player ESP component color, opacity, font and outline rows are grouped under the matching component toggle using an expandable plus button. The existing controls, flags and callbacks are retained; search opens the owning group and grouped rows follow the owner page. The global Separate ESP colors switch still controls whether component colors are applied. This presentation is for the restored UI; in-game layout remains unverified.


### ESP organization recovery
The ESP appearance grouping is now isolated during initialization: on an error it restores affected rows and layout orders, skips generic ESP regrouping, and logs the failure instead of aborting the remaining script. Explicit ESP groups alone inherit their owner page; other groups keep their existing page assignments. This is a defensive fix, not confirmation of the reported Roblox failure.


### Inventory initialization popup record failure
A user reported `Initialization stopped in inventory: loadstring:2980: attempt to index nil with number`. The referenced line dereferenced a missing MultiBox popup fade record, aborting all remaining initialization. MultiBox and Dropdown now retain their original fade record as a fallback during initialization and subsequent open/close; mocks simulate the missing record. Each execution also captures its own library instead of having asynchronous callbacks resolve a replaced global library during a rerun. The precise reason the record went missing in the reported session is not established; these changes address the observed nil access and a possible cross-run race. Roblox validation is still required.


### Hotkey, icon and preview follow-up
Bound gameplay keys can now activate when Roblox marks input as processed (still blocked while typing, capturing, or the menu is open), with repeat presses suppressed until release and hold release on focus loss. Master options use the gear; component appearance options use plus. The preview shares weapon/equipped-item and icon lookup with live ESP, and supports weapon icon presentation and independent second-name color. See `docs/esp-preview-architecture.md` for remaining preview limitations; complete parity and actual executor input behavior are not verified.


### ESP settings grouping and NPC routing
The Player ESP boxes, health bar, chams, weapon icon, name and distance options are assigned to their corresponding expandable feature controls, including subordinate toggles. Explicit groups follow their owner page and collapse without changing feature values. Section routing checks both flags and visible names, fixing NPC body/glow chams whose generated flags do not contain the literal `npc_` substring. The NPC master groups NPC-only controls in its section; settings still shared by the live ESP remain shared rather than being duplicated. In-game visual interaction and all version combinations remain unverified.


### Notification and watermark styling
Default notifications now stack at the bottom center with purple accents; callers explicitly requesting Top Left retain that placement. The watermark uses the heading font and gradient only for its configurable name; metrics keep their original font and dragging remains supported. Mock layout checks and compilation do not verify Roblox font rendering or screen-safe placement on every resolution.


### Version switching and dropdown selection
Settings now exposes a V1/V2/V3 selector synchronized with the initial picker. Switching down deactivates restricted toggles; switching up does not automatically turn them back on. The version selector is deliberately excluded from saved configs. Dropdown option buttons sit above their item labels, popup hover protects selection from premature outside-click dismissal, and a late item click cannot reopen a dismissed list. Mock tests cover the state transitions; Roblox safe-area, mouse and touch input still require in-game testing.


### V1 usable core
V1 now explicitly includes the existing camera aim basics (FOV, visibility/dead checks, target type, part and speed), player/NPC ESP basics (names, distance, health, weapon, boxes, health bar, skeleton and core colors/range), speed and bunnyhop controls, and a basic crosshair. Players, configurations, watermark and version selection remain available. Higher-tier controls are still present in V2/V3; unclassified flagged controls default to V2 rather than cluttering V1. Switching down disables restricted default-off/master toggles; switching up does not auto-enable them. No feature is enabled automatically by this change. Existing metadata gating is not a security boundary and default-on subordinate behavior is preserved. UI and feature behavior still require Roblox verification.


### Incremental optimization and three-source comparison
The two existing muzzle-effect features previously scanned the same camera descendants separately every 0.1 seconds. They now share a camera-specific snapshot with at most roughly 0.09 seconds of additional staleness, cleared when disabled or unloaded; effects still retain their separate matching and restoration logic. This only reduces duplicate traversals when both features run close together; no FPS improvement has been measured.

Compared Tomboy `tomboy_hook_2.txt` lines 9210–9229 with the existing Pin.Reta-based global hit/gun replacements and Backtrack-style category previews. Added explicit tests for the currently selected global hit and gun sound (V2 and V3), independent of whether replacement is enabled; they use existing selected assets, volume and gun pitch, and clean up the previous preview. Tomboy limits its moan sample to 0.9 seconds; this integration instead uses the existing two-second start and five-second cleanup. The preset/category features already present are not claimed as exact source parity. Asset availability, playback, camera changes and performance remain unverified in Roblox. This is one incremental comparison/integration, not completion of all missing features or full optimization; the literal source inventory is a lead list, not a missing-feature count.


### Three manipulation methods
The manipulation method dropdown now offers V1, V2 and V3 (the overall feature remains in the V3 feature tier). V1 preserves the existing direction-only path; V2 preserves the Pin.Reta-inspired relocated AimPart path. V3 uses the Tomboy-style direction-only hook and target-sorted search, including the source’s 1.5-stud buffer beyond the configured search distance and cached-origin tolerance of two studs. All methods retain the existing bounded, resumed search rather than Tomboy’s full scan in a single frame. V1 already shared much of the Tomboy-inspired search and direction behavior, so V3 is not an entirely separate source script or a guaranteed stronger shot. Switching methods clears stale origin state. Legacy saved `Tomboy` and `Pin.Reta` values still resolve to V1 and V2 respectively to preserve existing behavior. The CreateBullet hook is versioned to retire older managers on re-execution. Mock tests cover selection, switching, buffer/cache and hook direction; live hook behavior and server acceptance are not verified.


### Manipulation follows feature version
The selected overall feature tier now determines manipulation automatically; the separate method dropdown was removed, and legacy saved `manipulation_method` fields no longer override the active tier. Manipulation and required silent aim are accessible in all three tiers. V1 keeps the existing V1 direction-based method and its prior 5–50 slider range; it is a legacy integrated method, not a verified separate source implementation. V2 retains its existing Pin.Reta-inspired method, with the source’s 5–15 range (Pin.Reta lines 1794–1795 and 2101–2103). V3 uses the existing Tomboy-inspired method with Tomboy’s 5–50 search range (Tomboy lines 6513, 7269, 9485); its source-style buffer can extend the selected offset by 1.5 studs. No Backtrack manipulation range was found in the supplied source and none is attributed to it. Each tier remembers its last distance for the current session; saved configs retain the currently selected distance, clamped to the active version on load. Changing tiers invalidates old origin and target state, updates the hook and slider range, and does not automatically enable manipulation or silent aim. The bounded search and hook approximations remain; server acceptance and Roblox UI/config interaction require live testing.


### Fixed version distances and feature keybind interaction
The version picker now sets fixed maximum manipulation search distances: V1 5 studs, V2 15, V3 50. The slider was removed, legacy saved distance/method entries are ignored, and the buffered/cached offset cannot exceed that version’s limit. These are user-selected tier settings, not claims about the original source defaults; the bounded search and live/server caveats still apply.

Feature hotkeys previously ignored all input while the menu was open. Keyboard binds now toggle while the menu is open or closed, but remain blocked while typing or capturing a binding. Mouse binds remain blocked while the menu is open to prevent clicks changing features. A captured key is consumed through release to avoid triggering the just-assigned action; hold binds release on key-up, text focus or window focus loss. Duplicate binds still use the first registered action, the menu key remains reserved, and restricted features cannot be activated. Mocks cover capture, repeat suppression, keyboard toggle with the menu open/closed, processed input, hold and mouse behavior. The precise cause of the user’s report is not confirmed; Roblox/executor keyboard and mouse input still need live verification.


### Incremental source comparison: cursor and notification previews
Added Backtrack-inspired V2/V3 custom menu cursor toggle and normal/flashing notification tests, reusing the existing cursor and notification implementations. The custom pointer defaults to the existing on behavior; disabled or unavailable images use the native cursor during menus, and closing restores the previous mouse icon setting. Notification tests do not subscribe to events. Compatibility buttons can return nil in the experimental UI; metadata attachment is guarded, including the earlier sound test buttons. See `docs/source-feature-comparison.md` for source comparison and parity limits. Roblox UI/input and audio behavior remain unverified; the remaining source inventory is still under review.


### Incremental comparison: resolver timeout and inventory refresh
Compared Pin.Reta, Tomboy and Backtrack underground resolver behavior. The existing resolver remains a short, reversible CFrame pulse and its existing unlimited hold remains the default. V3 adds an opt-in 0.1–3 second timeout, stops/restores the active pulse at expiry and requires releasing X to rearm; V2 retains the earlier behavior. The source Classic/PivotTo method and state changes were not ported. Also expanded the existing V2/V3 inventory refresh maximum to 5,000 ms to cover Backtrack’s range without duplicating the setting or changing the 500 ms default. See `docs/source-feature-comparison.md`. Focused mocks cover timeout/rearm/disable, tier gating and refresh range; character movement, restore conflicts, executor timing, server replication and live inventory behavior are unverified. Full comparison/integration remains unfinished.


### Incremental comparison: multiple hit-location markers
Added opt-in V3 Backtrack-inspired independent hit-position markers to the existing hit feedback system; V1/V2 and the default single marker are unchanged. They are tied to existing observed projectile and matching sound, not verified server damage. Up to six reusable eight-segment line/outline pools are created only after hits, shown at projected hit positions for the configured lifetime and faded for 0.2 seconds; disabling the option or hitmarker and unloading removes them. Hitmarker lifetime range extends to ten seconds with the old default preserved. Compared source behavior and limitations in `docs/source-feature-comparison.md`. Mocks cover tier restrictions, projection, reuse, fade and cleanup; Roblox Drawing behavior, sound pairing and performance remain unverified, and the broader source integration is unfinished.


### Incremental comparison: ESP gradient endpoint opacity
Compared box and fill opacity controls in Pin.Reta, Tomboy and Backtrack. Added opt-in V3 top/bottom gradient opacity multipliers for the existing box and fill renderer, grouped under their feature plus controls. They share the existing player/NPC gradient settings, not independent NPC settings; the registry-backed preview reads the same settings. Flat-color rendering and defaults are unchanged, base box/fill opacity still applies, and V1/V2 hide the new controls. Drawing strips approximate Backtrack’s gradient; source gradient rotation and NPC-specific gradient styles remain missing. Mocks cover tier gating, grouping, lifecycle, endpoint interpolation and both preview entity types; actual Roblox Drawing and GUI behavior remain unverified. Comparison and remaining integrations are incomplete.


### Incremental comparison: skeleton rig coverage
Compared Pin.Reta and Tomboy R15 skeleton links and Backtrack’s R6/R15 body-chams part list. Added a minimal R6 torso/limb mapping to the existing skeleton and its preview as a compatibility extension, not as a claimed source port or a separate ESP. The renderer still uses the original R15 mapping otherwise; its line pool hides stale segments after a rig change. Tracked NPCs also accept Torso as a root fallback. Both entity types use their existing shared or NPC override toggle/color settings, with no new tier controls; the skeleton stays in its existing V1/V2/V3 placement. Mock tests cover R6/R15, player/NPC styles, missing parts, reused lines, disabling and preview; live Roblox and arbitrary custom rigs remain unverified. Other source comparisons and integrations remain unfinished.

- Added opt-in V2/V3 Backtrack-inspired session-data HUD with selectable player count, server time, weather, K/D, kills and deaths. Reads local replicated lifetime statistics and weather defensively; not session-only tracking. Setup is guarded; HUD is destroyed on unload. Mock coverage checks field selection, time, missing data and disable; live replication and rendering remain unverified.

- Compared Backtrack viewmodel highlight multipliers against existing highlight and inspected Pin.Reta/Tomboy viewmodel paths. Added opt-in V3 fill/outline transparency multipliers with clamped output, default-neutral settings and tier-disable behavior. V2 highlight unchanged, V1 minimal; mocks cover lifecycle and tier gating, but Roblox rendering remains unverified.

- Compared Pin.Reta/Tomboy tracer lifetimes and Backtrack's hold-then-fade beam behavior. V3 now offers a 10-second lifetime ceiling and optional Backtrack-style hold/fade with bounded active state and cleanup; default shrink behavior remains unchanged. Mocks cover fade endpoints, eviction, cleanup, and tier gating. Timing and visuals require live verification.

- Compared dynamic ESP bounds and refresh across all three sources. Fixed shared R6 player/NPC dynamic bounds to include torso and limbs while preserving R15 and legacy defaults; expanded V2/V3 interval to 4.1–500 ms for near-Backtrack high refresh without changing 50 ms default. Higher settings can cost performance and are frame/adaptive-limited. Mocks cover R6/R15, missing parts, off-screen bounds and interval callback; live rendering and custom rigs remain unverified.

- Added V2/V3 opt-in NPC-specific ESP render distance after comparing Backtrack's independent category ranges with Pin.Reta/Tomboy infinite-range paths. Off by default; independent limit uses studs and overrides shared infinity only for NPCs. Existing player behavior and V1 shared range remain unchanged. Shared renderer and tier mocks pass; Roblox streaming and rendering unverified. Also added Torso fallback to the preview entity adapter for basic R6 models.

- Compared Backtrack separate NPC/player ESP settings with inspected Pin.Reta and Tomboy shared-renderer paths. Added opt-in V3 flat NPC component colors to the existing renderer and preview; prior single NPC color remains default. Colors are grouped under the corresponding NPC feature options. Gradients, effects and several other style properties remain shared; full NPC styling parity and live rendering are not established. Mocks exercise callbacks, fallback, renderer, preview, section grouping and tier gating.

- Compared Backtrack category-specific ESP alpha with Pin.Reta transparency and Tomboy colorpicker alpha. Added V3 opt-in NPC flat component opacity for text, box/fill and skeleton to the existing live and preview renderers; shared behavior remains default. Gradient, outline, icon, chams and effect opacity remain shared. Mocks exercise zero, fallback, player isolation, preview and grouping; live rendering is unverified.

- Removed active character fly, bunnyhop, long jump, jump-height and gravity overrides across all tiers, including controls, callbacks, runtime, hotkeys, UI routing and tier metadata. Existing configs skip unknown flags. Camera-only freecam and other potentially detectable movement/desync features remain; no undetectability claim. Unload prior injections or rejoin to stop old copies. Mocks and source assertions cover removal and retained movement; live Roblox remains unverified.
- Compared Backtrack's independent NPC text fonts against shared Pin.Reta/Tomboy fonts; added opt-in V3 NPC per-component fonts using shared live/preview settings, with Shared fallback and unchanged defaults. GUI preview font mapping remains approximate; tests cover tier and lifecycle, not live rendering.

- User explicitly requested bunnyhop back. Restored opt-in Pin.Reta-style bunnyhop and power in V1/V2/V3, plus V2/V3 optional alternate hold key and centralized master hotkey. Backtrack's same-named option instead modifies JumpCooldown and was not ported. Character fly, long jump, jump-height and gravity overrides remain removed. Velocity write zeroes horizontal movement; no undetectability claim. Unit mocks cover activation, key, cooldown, tier and disable; live Roblox unverified.

- Compared Backtrack independent player/bot health flag damaged-only visibility and alignment against the existing shared setting and the inspected Pin.Reta/Tomboy neon-bar text paths. Added V3 opt-in NPC-specific health-number visibility and position, with shared fallback and common live/preview resolution. V1/V2 retain shared settings; preview uses an approximate GUI text alignment. Mocks cover changes, fallback, player isolation, grouping, preview and tier downgrade; live rendering remains unverified.
