"""Fast static checks for documented version-tier anchors in both payloads."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
PAYLOADS = ("gamesense_combined.lua", "gamesense_overtonight_test.lua")
MIRRORED_SNIPPETS = (
    ("state.hudDragEnabled, state.hudDragEpoch = true, 0\nlocal targetDrag", "local targetAvatarId = 0"),
    ("local function createHudPanel(title, x, y, onMove)", "-- Backtrack's session-data panel adapted"),
    ('style:Toggle({Name = "Allow HUD dragging"', 'style:Toggle({Name = "Watermark"'),
    ("-- Feature tiers share the integrated payload.", "-- Switch tiers without restarting"),
    ("    -- Backtrack's player and bot categories carry distinct box/fill gradient endpoints.", "    bot.componentOpacity, bot.useComponentOpacity = {}, false"),
    ("function state.espGradientColors(kind, isNpc)", "function state.updateEspBoxGlow"),
    ("function state.healthGradientLayerCount()", "\nlocal function removePlayer(player)"),
    ("function state.updateHealthGlow(shapes, enabled, ratio, isNpc)", "\n-- Reusable health-bar segments"),
    ('    register("box", "Box", function(ctx, settings)', '    register("name", "Name", function(ctx, settings)'),
    ('    register("health", "Health", function(ctx, settings)', '    register("weapon", "Weapon", function(ctx, settings)'),
    ("    -- Backtrack exposes health-bar colors and thickness separately per ESP category.", "    -- Backtrack also configures player/bot health-bar animation separately."),
    ("    function state.healthBarPalette(isNpc)", "    function health.ratio("),
    ("    function health.updateOutline(shapes, visible, style)", '    visual:Toggle({Name = "Animate health bar"'),
    ("    -- Backtrack also configures player/bot health-bar animation separately.", "\n\nend\n-- Share the replicated"),
    ("    function health.ratio(shapes, character, target, now, override)", "    function health.testAnimation"),
    ("    local function ownerFor(flag)", "    local controls = Library.OVXControls or {}"),
    ("local animationOptions = state.botEsp and state.botEsp.healthBarPresentation", "if health and health.ratio"),
    ("local animationOptions = state.botEsp.healthBarPresentation", "if state.healthOptions then ratio"),
    ("                    local animationOptions = state.botEsp.healthBarPresentation and state.botEsp.healthBarPresentation(isNpc)", "                    state.renderSkeleton(shapes, character, camera, cfg.espSkeleton"),
)
DECLARED_FLAGS = (
    "aim_npcs", "aim_part", "aim_parts", "aim_vehicles", "aim_multi_parts", "aim_random_part", "aim_wallbang",
    "instant_hit", "instant_bullet", "gun_rapid", "gun_delay", "gun_fire_modes", "gun_force_auto", "gun_muzzle_attribute", "fov_enabled", "camera_fov", "zoom", "zoom_fov",
    "aim_fov_fill", "aim_fov_gradient", "aim_fov_gradient_spin", "aim_fov_outline", "aim_fov_glow", "aim_fov_glow_gradient",
    "target_status", "target_status_width", "target_status_height", "target_status_offset",
    "bunnyhop", "bunnyhop_power", "bunnyhop_custom_enabled", "bunnyhop_custom_key",
    "crosshair", "crosshair_geometry", "crosshair_gradient", "crosshair_logo", "crosshair_logo_fade",
    "crosshair_animate_length", "crosshair_animate_gap", "crosshair_length_value", "crosshair_gap_value",
    "crosshair_source_resize", "crosshair_pin_timing", "crosshair_pin_resize", "crosshair_pin_speed", "crosshair_name", "crosshair_name_color",
    "world_esp_master", "world_esp_range", "world_leaf_surfaces", "world_foliage", "world_trees", "corpse_esp", "session_data", "session_fields",
    "esp_range", "esp_infinite", "hud_drag_enabled", "hud_snap", "ui_management", "target_info_switch_limit", "target_info_switch_interval",
    "target_health_animate", "target_health_animation_time", "target_health_gradient",
    "target_health_number_animate", "target_info_dual_name", "target_info_weapon_icons",
    "target_info_style_custom", "target_info_style_glow_size", "ui_sound_enabled", "menu_custom_cursor",
    "inventory_refresh", "auto_shoot", "triggerbot", "esp_interval", "esp_health_animate",
    "esp_health_animation_time", "esp_health_curve", "esp_health_gradient_layers",
    "npc_range_enabled", "npc_component_enabled", "npc_opacity_enabled", "npc_font_enabled",
    "npc_health_options_enabled", "npc_health_bar_options_enabled", "npc_health_bar_style_enabled",
    "npc_health_bar_animate", "npc_health_bar_animation_time", "npc_health_bar_curve",
    "npc_health_bar_curve_style", "npc_health_bar_curve_direction",
    "npc_health_bar_background_enabled", "npc_health_bar_outline_enabled", "npc_health_bar_glow_enabled",
    "npc_gradient_colors_enabled", "npc_gradient_opacity_enabled", "ug_limit_enabled", "ug_limit_timeout", "ug_method",
    "hitmarker_world_multi", "vm_highlight_multiplier_enabled", "tracer_hold_fade", "packet_autoshoot", "module_autoshoot",
    "ammo_recoil_override", "cheat_detector", "mod_detector", "mod_detector_invisible_parts", "resolve_sit",
    "ug_alternate_depth", "peek_alternate_offset", "resolver_running_state",
    "server_position_visualizer", "server_position_visualizer_color", "server_position_visualizer_alpha",
    "server_position_visualizer_material", "server_position_third_person_only",
    "vm_muzzle_color_enabled", "vm_muzzle_color", "vm_no_muzzle",
)
EXPECTED = {
    "aim_npcs": 1,
    "aim_part": 1,
    "aim_wallbang": 3,
    "instant_hit": 3,
    "instant_bullet": 3,
    "gun_rapid": 2,
    "gun_delay": 2,
    "gun_fire_modes": 2,
    "gun_force_auto": 2,
    "gun_muzzle_attribute": 2,
    "fov_enabled": 2,
    "camera_fov": 2,
    "zoom": 2,
    "zoom_fov": 2,
    "aim_fov_fill": 2,
    "aim_fov_gradient": 2,
    "aim_fov_gradient_spin": 2,
    "aim_fov_outline": 2,
    "aim_fov_glow": 2,
    "aim_fov_glow_gradient": 2,
    "esp_infinite": 2,
    "esp_range": 1,
    "bunnyhop": 1,
    "bunnyhop_power": 1,
    "crosshair": 1,
    "aim_parts": 2,
    "aim_vehicles": 2,
    "aim_multi_parts": 2,
    "aim_random_part": 2,
    "bunnyhop_custom_enabled": 2,
    "bunnyhop_custom_key": 2,
    "crosshair_geometry": 2,
    "crosshair_name": 2,
    "crosshair_name_color": 2,
    "crosshair_gradient": 2,
    "crosshair_logo": 2,
    "crosshair_logo_fade": 2,
    "crosshair_animate_length": 2,
    "crosshair_animate_gap": 2,
    "crosshair_length_value": 2,
    "crosshair_gap_value": 2,
    "crosshair_source_resize": 2,
    "target_status": 2,
    "target_status_width": 2,
    "target_status_height": 2,
    "target_status_offset": 2,
    "target_info_switch_limit": 2,
    "target_info_switch_interval": 2,
    "target_health_animate": 2,
    "target_health_animation_time": 2,
    "target_health_gradient": 2,
    "target_health_number_animate": 3,
    "target_info_dual_name": 3,
    "target_info_style_custom": 3,
    "target_info_style_glow_size": 3,
    "world_esp_master": 1,
    "world_esp_range": 1,
    "world_leaf_surfaces": 2,
    "world_foliage": 2,
    "world_trees": 2,
    "corpse_esp": 1,
    "hud_drag_enabled": 2,
    "hud_snap": 2,
    "ui_management": 2,
    "world_esp_item": 2,
    "session_data": 2,
    "session_fields": 2,
    "ui_sound_enabled": 2,
    "menu_custom_cursor": 2,
    "inventory_refresh": 2,
    "auto_shoot": 2,
    "triggerbot": 2,
    "esp_interval": 2,
    "esp_health_animate": 2,
    "esp_health_animation_time": 2,
    "esp_health_curve": 3,
    "npc_range_enabled": 2,
    "npc_component_enabled": 3,
    "npc_opacity_enabled": 3,
    "npc_font_enabled": 3,
    "npc_gradient_opacity_enabled": 3,
    "npc_gradient_colors_enabled": 3,
    "ug_limit_enabled": 3,
    "ug_limit_timeout": 3,
    "ug_method": 3,
    "resolve_sit": 3,
    "ug_alternate_depth": 3,
    "peek_alternate_offset": 3,
    "resolver_running_state": 3,
    "hitmarker_world_multi": 3,
    "vm_highlight_multiplier_enabled": 3,
    "tracer_hold_fade": 3,
    "npc_health_options_enabled": 3,
    "npc_health_bar_options_enabled": 3,
    "npc_health_bar_style_enabled": 3,
    "npc_health_bar_background_enabled": 3,
    "npc_health_bar_outline_enabled": 3,
    "npc_health_bar_glow_enabled": 3,
    "npc_health_bar_bottom_color": 3,
    "npc_health_bar_top_color": 3,
    "npc_health_bar_middle_color": 3,
    "npc_health_bar_background_color": 3,
    "npc_health_bar_outline_color": 3,
    "npc_health_bar_glow_color": 3,
    "npc_health_bar_thickness": 3,
    "npc_health_bar_animate": 3,
    "npc_health_bar_animation_time": 3,
    "npc_health_bar_curve": 3,
    "npc_health_bar_curve_style": 3,
    "npc_health_bar_curve_direction": 3,
    "npc_gradient_colors_enabled": 3,
    "npc_gradient_box_top_color": 3,
    "npc_gradient_opacity_enabled": 3,
    "npc_gradient_opacity_fill_bottom": 3,
    "npc_font_enabled": 3,
    "target_info_weapon_icons": 3,
    "target_health_number_animate": 3,
    "esp_health_gradient_layers": 3,
    "crosshair_pin_timing": 3,
    "crosshair_pin_resize": 3,
    "crosshair_pin_speed": 3,
    "ammo_recoil_override": 2,
    "cheat_detector": 2,
    "mod_detector": 2,
    "mod_detector_invisible_parts": 3,
    "module_autoshoot": 3,
    "packet_autoshoot": 3,
    "server_position_visualizer": 3,
    "server_position_visualizer_color": 3,
    "server_position_visualizer_alpha": 3,
    "server_position_visualizer_material": 3,
    "server_position_third_person_only": 3,
    "vm_muzzle_color_enabled": 2,
    "vm_muzzle_color": 2,
    "vm_no_muzzle": 2,
}
V1_BASIC_FLAGS = frozenset({
    "aim_dead_check", "aim_distance_check", "aim_enabled", "aim_fov", "aim_fov_color",
    "aim_manipulation", "aim_manipulation_distance", "aim_max_distance", "aim_npcs", "aim_part",
    "aim_show_fov", "aim_smoothing", "aim_target_friendlies", "aim_target_players", "aim_target_sorting",
    "aim_use_fov", "aim_visibility", "animation_speed", "bunnyhop", "bunnyhop_power",
    "corpse_esp", "crosshair", "crosshair_color", "crosshair_dot", "crosshair_gap",
    "crosshair_outline", "crosshair_radius", "crosshair_thickness", "esp", "esp_box_alpha",
    "esp_box_outline", "esp_boxes", "esp_color", "esp_distance", "esp_health", "esp_health_bar",
    "esp_health_thickness", "esp_names", "esp_outline", "esp_range", "esp_size", "esp_skeleton",
    "esp_weapon", "move_speed", "npc_esp", "npc_separate", "npc_style_color", "npc_style_distance",
    "npc_style_espbox", "npc_style_espboxoutline", "npc_style_esphealthbar", "npc_style_espskeleton",
    "npc_style_health", "npc_style_names", "npc_style_outline", "npc_style_weapon", "ovx_version",
    "silent_aim", "silent_chance", "theme_accent", "trigger_manipulation", "walk_speed", "watermark",
    "watermark_fields", "watermark_text", "world_esp_master", "world_esp_range",
})
EXPECTED.update({flag: 1 for flag in V1_BASIC_FLAGS})
assert set(DECLARED_FLAGS) <= EXPECTED.keys(), "every declared tier anchor must have an expected version"


def tier_tables(source: str):
    start = source.index("-- Feature tiers share the integrated payload.")
    end = source.index("function Library:OVXSelectVersion", start)
    block = source[start:end]

    def strings(name: str) -> set[str]:
        match = re.search(rf"local {name} = \{{([^}}]*)\}}", block, re.S)
        assert match, f"missing {name} tier table"
        return set(re.findall(r'"([^"]+)"', match.group(1)))

    basic_match = re.search(r"local basic = \{(.*?)\n    \}", block, re.S)
    assert basic_match, "missing V1 basic allowlist"
    basic = set(re.findall(r"\b([A-Za-z0-9_]+)\s*=\s*true\b", basic_match.group(1)))
    return strings("v3"), strings("v2"), basic


def inferred_tier(flag: str, tables) -> int:
    v3, v2, basic = tables
    if flag in basic:
        return 1
    if any(marker in flag for marker in v3):
        return 3
    if any(marker in flag for marker in v2):
        return 2
    return 2  # Mirrors the classifier's unclassified-flag default.


reference = None
sources = {}
for filename in PAYLOADS:
    source = (ROOT / filename).read_text(encoding="utf-8")
    sources[filename] = source
    tables = tier_tables(source)
    assert tables[2] == V1_BASIC_FLAGS, f"{filename}: V1 basic allowlist changed without review"
    if reference is None:
        reference = tables
    else:
        assert tables == reference, f"tier allowlists differ in {filename}"
    for flag, expected in EXPECTED.items():
        actual = inferred_tier(flag, tables)
        assert actual == expected, f"{filename}: {flag} is V{actual}, expected V{expected}"
    for flag in DECLARED_FLAGS:
        assert f'Flag = "{flag}"' in source, f"{filename}: expected control flag {flag}"

assert sources[PAYLOADS[0]] == sources[PAYLOADS[1]], "payload files must remain exact mirrors"

# Rapid-fire remains a direct delay in seconds; the wider upper bound covers
# Backtrack's reciprocal FireRate outputs without changing the default.
delay_slider = re.search(
    r'weaponMods:Slider\(\{Name = "Fire delay \(seconds\)", Flag = "gun_delay", Min = ([\d.]+), Max = ([\d.]+), Decimal = ([\d.]+), Default = ([\d.]+)',
    sources[PAYLOADS[0]],
)
assert delay_slider, "missing V2 rapid-fire delay slider"
assert tuple(map(float, delay_slider.groups())) == (0.01, 1.0, 0.01, 0.05), "rapid-fire delay range/default changed"

comparison = (ROOT / "docs/source-feature-comparison.md").read_text(encoding="utf-8")
literal_flags = set(re.findall(r'\bFlag\s*=\s*"([^"]+)"', sources[PAYLOADS[0]]))
documented_flags = set(re.findall(r"`([a-z][a-z0-9_]+)`", comparison)) & literal_flags
assert documented_flags <= EXPECTED.keys(), f"documented feature flags lack tier anchors: {sorted(documented_flags - EXPECTED.keys())}"

for start, end in MIRRORED_SNIPPETS:
    def extract(source: str) -> str:
        begin = source.index(start)
        return source[begin:source.index(end, begin)]
    assert extract(sources[PAYLOADS[0]]) == extract(sources[PAYLOADS[1]]), f"mirrored snippet differs: {start}"

print("PASS exact V1 basic-flag allowlist, reviewed V2/V3 crosshair/underground/UI-management anchors, HUD snap/NPC health-bar parity, and mirrored payload consistency")
