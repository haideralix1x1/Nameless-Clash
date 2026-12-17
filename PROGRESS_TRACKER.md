# Nameless Clash — Project Progress Tracker

Use this file to track completed work, remaining batches, and temporary testing changes across PCs (Home / Office).

> [!IMPORTANT]
> ## BETA RELEASE CONFIGURATION (`ProfileManager.BETA_RELEASE_MODE = true`)
> Controlled by the **`Beta Mode`** toggle in **Nameless Studio** (`scripts/PoseEditor.gd`, persisted in `assets/data/release_config.json` and loaded once at startup in `scripts/ProfileManager.gd`). Uncheck **`Beta Mode`** in Nameless Studio when launching full release.
> - **NC Shop & Crates Pages:** NC Shop opens with **`COMING SOON`**. Crates & Daily keeps the daily bonus row available while crate content displays **`COMING SOON`**.
> - **Disabled Buttons (Visible, Non-Interactive):**
>   - Buy NC (`+` / NC pill tap / `+ NC` buttons in Shop & Crates)
>   - Crate tab buttons (`SUPPLY CRATE` / `PREMIUM CRATE`)
>   - Customization `Glasses` & `Mask / Beard` slot buttons
> - **Shop & Customization Content Filtered to HD Beta Set:**
>   - **Gear Shop:** Only **HD Hats (14)** and **HD Hairs (28)** are shown (`BETA_HD_HAT_IDS`, `BETA_HD_HAIR_IDS`).
>   - Shop `GLASSES & MASKS` tab is interactive but displays `NO ITEMS` in Beta Mode.
> - **Beta Weapon Shop:** Shop `WEAPONS` tab is available for browsing, purchasing gun skins with existing NC, and equipping owned skins. Buying NC remains disabled in Beta Mode.
> - **Daily Login Bonus:** The `COLLECT +10 NC` button is active in Beta Mode and can be claimed once per day.
>   - **Customization (`AvatarGarage.gd`):** Only **9 character presets** (`Cole`–`Vance`, excluding `Rose` and `Spectre`) and **HD Hairs / HD Hats** appear; no glasses or beards.

## Workflow Rules
1. **Sync on "fetch from git" / "fetch latest":** Pull latest from `origin/main`, read `PROGRESS_TRACKER.md` immediately, and continue from the unchecked `[ ]` items.
2. **Never repeat `[x]` items:** Always keep this file updated as items are completed and push it to GitHub.
3. **Target Asset Standard (All Assets Except Maps — Agents, Characters, Hats, Hairs, Glasses, Beards, Accessories):**
   - **Resolution & Trim:** Tight-cropped with **zero empty border pixels**, **`~420px` longest side** (`384–420px`), transparent lossy **`.webp`** (`quality ~0.88`, typically **15–30 KB** per asset), stored in **`<category>/hd/`** (e.g. `hairs/hd/`, `hats/hd/`, `beards/hd/`, `glasses/hd/`), and **delete the old blurry file** (and `.import`) from the parent folder.
   - **Art Style:** All remaining `[ ]` upgrades (Hairs, Hats, Beards, Glasses, Characters, Agents, Accessories, **and all Faces/Heads `faces/hd/face_*`**) must match the **16 locked HD Standard Reference Hairs** (`shop_hair_0, 1, 3, 4, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 19, 20`) — **bold pure-black `#0A0A0A` outer and feature ink outlines** (never thin, soft, or brown/colored outlines; existing `face_46`–`face_59` must also be updated to bold black outlines), hard-edged cel-shading, zero blur/gradients. These 16 standard assets are final and **never re-enhanced**.
   - **Anchor Safety:** Always automatically compensate `s`, `ox`, `oy` in `assets/data/asset_pivots.json` so anchors and visual size never shift.

---

## Image Generation Quota Reset Times (Logged Dec 10, 2026)
- **Account 2 (Current):** Hit quota at `2026-12-10 11:04:34 AM PKT` (`3h 55m 01s` cooldown) -> **Resets at `2026-12-10 02:59:35 PM PKT`**
- **Account 1 (Previous):** Hit quota at `2026-12-09 10:39:26 PM PKT` (`14h 24m 26s` cooldown) -> **Resets at `2026-12-10 01:03:52 PM PKT`**
- **Dante (`dummy_urban`) HD:** **5 / 5 Done** (`skin`, `head`, `torso`, `hands`, `legs` all upgraded to `2x` HD in `assets/sprites/modular/presets/hd/`).
- **Vance (`dummy_stealth`) HD:** **5 / 5 Done** (`skin`, `head`, `torso`, `hands`, `legs` all upgraded to `2x` HD in `assets/sprites/modular/presets/hd/`).
- **Morgan (`pirate`) HD:** **3 / 5 Done** (`skin`, `torso`, `hands` upgraded to `2x` HD in `assets/sprites/modular/presets/hd/`; `head` and `legs` queued for next quota).

---

## 1. List 1 — Trimmed WebP Conversion (201 / 201 Done — 0 Remaining)

All modular shop cosmetics are trimmed (zero empty pixels) and converted to transparent `.webp` with automatic `s`/`ox`/`oy` anchor compensation in [asset_pivots.json](assets/data/asset_pivots.json) (includes both standard-res and HD items).
- [x] **Hairs** (`assets/sprites/modular/hairs/`): `shop_hair_0.webp` – `shop_hair_89.webp` (**90 / 90**)
- [x] **Hats** (`assets/sprites/modular/hats/`): `shop_hat_0.webp` – `shop_hat_44.webp` *(excluding removed `shop_hat_31`)* (**44 / 44**)
- [x] **Beards** (`assets/sprites/modular/beards/`): `shop_beard_0.webp` – `shop_beard_25.webp` (**26 / 26**)
- [x] **Glasses** (`assets/sprites/modular/glasses/`): `shop_glasses_0.webp` – `shop_glasses_40.webp` (**41 / 41**)

---

## 2. List 2 — HD Crisp Upgrade Queue (16 / 201 Done — 185 Remaining)

Only items upgraded to crisp HD (`~384–512px` longest side or native crisp HD) are marked `[x]` here.
**Order:** Hairs → Hats → Beards → Glasses. Do NOT repeat `[x]` items.

### Hairs (`assets/sprites/modular/hairs/`) — 16 / 90 Done (Locked HD Standard Set), 74 Remaining
- [x] `shop_hair_0.webp`
- [x] `shop_hair_1.webp`
- [ ] `shop_hair_2.webp`
- [x] `shop_hair_3.webp`
- [x] `shop_hair_4.webp`
- [ ] `shop_hair_5.webp`
- [x] `shop_hair_6.webp`
- [x] `shop_hair_7.webp`
- [x] `shop_hair_8.webp`
- [x] `shop_hair_9.webp`
- [x] `shop_hair_10.webp`
- [x] `shop_hair_11.webp`
- [ ] `shop_hair_12.webp`
- [x] `shop_hair_13.webp`
- [x] `shop_hair_14.webp`
- [x] `shop_hair_15.webp`
- [x] `shop_hair_16.webp`
- [ ] `shop_hair_17.webp`
- [ ] `shop_hair_18.webp`
- [x] `shop_hair_19.webp`
- [x] `shop_hair_20.webp`
- [ ] `shop_hair_21.webp`
- [ ] `shop_hair_22.webp`
- [ ] `shop_hair_23.webp`
- [ ] `shop_hair_24.webp`
- [ ] `shop_hair_25.webp`
- [ ] `shop_hair_26.webp`
- [ ] `shop_hair_27.webp`
- [ ] `shop_hair_28.webp`
- [ ] `shop_hair_29.webp`
- [ ] `shop_hair_30.webp`
- [ ] `shop_hair_31.webp`
- [ ] `shop_hair_32.webp`
- [ ] `shop_hair_33.webp`
- [ ] `shop_hair_34.webp` – `shop_hair_72.webp` *(39 new hairs — needs HD upgrade)*
- [ ] `shop_hair_73.webp` – `shop_hair_81.webp` *(9 new hairs — pending HD confirmation)*
- [ ] `shop_hair_82.webp` – `shop_hair_89.webp` *(8 new hairs — pending HD confirmation)*

### Hats (`assets/sprites/modular/hats/`) — 0 / 44 Done, 44 Remaining
*(Note: `shop_hat_31.png` was removed from the project.)*
- [ ] `shop_hat_0.webp` through `shop_hat_44.webp` *(excluding removed `shop_hat_31`)*

### Glasses (`assets/sprites/modular/glasses/`) — 0 / 41 Done, 41 Remaining
- [ ] `shop_glasses_0.webp` through `shop_glasses_40.webp` (`0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40`)

### Beards (`assets/sprites/modular/beards/`) — 0 / 26 Done, 26 Remaining
- [ ] `shop_beard_0.webp` through `shop_beard_25.webp` (`0`–`25`)

---

## 3. Temporary / Testing Items (Remove Before Final Release)
- [ ] Remove testing FPS counter (`_setup_testing_fps_counter()` / `_process()`) in `scripts/SettingsManager.gd`
- [ ] Remove temporary `PERF` / `F9` Culling & Performance Debug Toolbar (`culling_enabled` & `debug_cull_visual` in `scripts/NetworkManager.gd`, `_cull_debug_overlay` / `_cull_debug_label` / `_perf_toggle_btn` / `_perf_cull_btn` / `_perf_box_btn` / `KEY_F9` in `scripts/HUD.gd`)

---

## 3B. Zero-Quality-Loss FPS Optimizations (5-Step Plan)
- [x] **Step 1 — Unified Cached Camera Culling (`NetworkManager.gd`, `Arena.gd`, `PlayerController.gd`, `AgentSummon.gd`, `Bullet.gd`):** Cached camera view rect once per frame per viewport (`NetworkManager.get_camera_view_rect()` / `is_pos_in_camera_view()`), wired `_CamCull` & `PlayerController._is_visible_to_camera()` to it, skipped off-screen `PlayerController._draw()`, and gated per-frame `queue_redraw()` on off-screen `AgentSummon` and `Bullet` nodes.
- [x] **Step 2 — Cache Active Player List Once Per Frame (`NetworkManager.gd`, `PlayerController.gd`, `Arena.gd`, `Bullet.gd`, `HUD.gd`, `AgentSummon.gd`, `Bomb.gd`, `Explosion.gd`):** Added `NetworkManager.get_players_cached()` + `invalidate_players_cache()` keyed by process+physics frame and replaced all 110+ per-frame `get_tree().get_nodes_in_group("players")` calls to eliminate per-tick array allocations.
- [x] **Step 3 — Reuse `PhysicsRayQueryParameters2D` & `PhysicsShapeQueryParameters2D` Objects (`NetworkManager.gd`, `Bullet.gd`, `Bomb.gd`, `AgentSummon.gd`, `PlayerController.gd`):** Added shared `NetworkManager.make_ray_query()` and replaced 30+ per-tick `PhysicsRayQueryParameters2D.create()` calls + per-tick `CircleShape2D`/`PhysicsShapeQueryParameters2D` allocations on `Bomb.gd` with reused query objects.
- [x] **Step 4 — Static Map Prop Culling & Atlas Batching (`Arena.gd`):** Tracked all placed map platforms/props/water overlays in `_static_map_visuals` with world bounding rects and toggled `.visible` against the cached camera rect; replaced per-item `ImageTexture.create_from_image(sub)` copies with `Sprite2D.region_enabled = true` on the shared atlas texture to enable GPU draw-call batching and cut VRAM.
- [x] **Step 5 — Eliminate Idle Outline Redraws & Pool Impact VFX (`ModularCharacter.gd`, `Explosion.gd`, `Bullet.gd`):** Removed idle `0.066s` forced enemy-outline redraws in `ModularCharacter.gd` (redrawing only on actual frame/flip or active jetpack-wing motion), skipped off-screen cosmetic bullet impact flashes, and added a 24-slot reusable pool (`Explosion.acquire_impact()` / `reset_impact()`) so rapid-fire impacts create zero per-shot nodes or `queue_free()` spikes.

---

## 4. Recent Completed Work
- [x] **Beta Daily Login NC (`scripts/MainMenu.gd`):** Enabled the daily `COLLECT +10 NC` action in Beta Mode, with once-per-day claim state; crate tabs and purchases remain disabled.
- [x] **Full Player Data Reset (`scripts/ProfileManager.gd`, `scripts/PoseEditor.gd`):** Confirming Reset Player Data now clears current-profile inventory and progress, achievements, and all solo/local/recent-match/top-kills leaderboard records.
- [x] **Shop Gear Preview / Restore Toggle (`scripts/MainMenu.gd`, `scripts/ProfileManager.gd`):** Re-clicking a previewed item clears try-on preview; re-clicking an equipped item restores the character's original part for that slot, including the original hat or hair.
- [x] **Beta Glasses & Masks Empty State (`scripts/MainMenu.gd`):** Made the tab interactive in Beta Mode; it opens the existing `NO ITEMS` state while glasses and masks remain filtered out.
- [x] **Beta Weapon Skin Shop (`scripts/MainMenu.gd`):** Enabled the existing Shop `WEAPONS` tab in Beta Mode, keeping NC purchase controls disabled.
- [x] **Async Scene Loading Bar (`scripts/NetworkManager.gd`):** Added `_load_scene_with_bar()` / `_tick_scene_loading()` using `ResourceLoader.load_threaded_request()` on a top-level `CanvasLayer` (`0%`–`100%` progress bar) across `go_to_arena()`, `go_to_lobby()`, `go_to_main_menu()`, `go_to_avatar_garage()`, and `go_to_settings()`, eliminating black-screen stalls.
- [x] **Shop -> Main Menu Preview Sync (`scripts/MainMenu.gd`):** Wired `_preview.refresh_from_profile()` and `_update_loadout_label()` into Gear Shop equip, buy & equip, unequip, and Weapon Skin Shop equip / buy & equip actions.
- [x] **Enemy-Throw HUD Icon (`scripts/HUD.gd`):** Added `"throw_enemy"` vector icon in `HudBtnIcon._draw()` and switched `_refresh_throw_button()` to use it whenever `grabbed_player_id != 0` instead of the shoe icon.
- [x] **Animated Water (`scripts/Arena.gd`):** Added pure-2D `AnimatedWaterOverlay` (undulating surface waves, swaying light rays, drifting current streaks, rising bubbles) for placed water sprites and interactive splash ripples on `WaterPoolZone` enter/exit (zero shaders).
- [x] **Commando Full HD & Dante Torso HD (`assets/sprites/modular/presets/hd/`):** Upgraded all 5 Commando parts (`commando_skin/head/torso/hands/legs`) and Dante's torso (`dummy_urban_torso.webp`) to crisp HD at exact `2x` bounding-box alignment (preserving all hat/accessory positions) and removed old blurry files; also cleaned stray cuff spikes/scratches on `centurion_legs.webp`.
- [x] **3-Frame Animated Muzzle Flash (`assets/sprites/vfx/bullet_fx_sheet.webp`, `scenes/Player.tscn`, `scripts/PlayerController.gd`):** Packed 3 distinct HD muzzle flash frames, reduced base scale to `0.145`, and added per-shot frame variation + mid-flash frame swap animation.
- [x] **Mobile FPS Optimizations (Pass 2 — Bot AI, HUD, Edge-Fade):** Staggered/cached per-bot enemy LOS scans (`0.12s`–`0.18s`) and reused a single `_bot_ray_query` in `scripts/PlayerController.gd` (cutting ~4,860 raycasts/sec & allocations), gated `_update_stick_and_button_positions()` in `scripts/HUD.gd` to viewport-size changes only (eliminating per-frame Control layout/stick redraws), and bypassed `_add_background_edge_fade()` full-screen shader on mobile/Android in `scripts/Arena.gd`.
- [x] **Agent Icons & Smooth Physics Interpolation:** Fixed `_make_agent_icon()` in `scripts/MainMenu.gd` for single-frame `256x256` agent skins/heads (`SHEET_FRAMES` vs `1`, falling back to `head_tex` when `*_skin.png` is absent), enabled `common/physics_interpolation=true` in `project.godot`, made camera offset lerp delta-based, and called `reset_physics_interpolation()` on respawn in `scripts/PlayerController.gd` to eliminate fast-movement/flying jitter.
- [x] **Match Start 3-2-1 Countdown Freeze:** Added `_start_countdown` (`3.0s`) & `is_match_countdown_active()` in `scripts/Arena.gd`, centered `"GET READY 3..2..1 / FIGHT!"` banner in `scripts/HUD.gd`, and froze player/bot movement, shooting, abilities, and bomb throws in `scripts/PlayerController.gd` during the countdown (skipped in Shooting Range).
- [x] **Mobile FPS Optimizations:** Removed `_make_organic_map_shader()` completely from `scripts/Arena.gd` (eliminating heavy 9-tap/16-hash full-screen fragment shader cost across all platforms) and throttled per-bot `try_bot_interact_nearby()` / `get_bot_pickup_target()` scans in `scripts/PlayerController.gd` (cutting bot-AI arena scans by ~80%).
- [x] **Mix-Lobby Gun Mode Bots:** Updated `_spawn_bot()` & added `_apply_random_custom_bot_avatar()` in `scripts/Arena.gd` so Gun Mode bots spawn as a mix (~55% randomized custom characters with random presets/hats/hairs/beards/colors, ~45% agents), while Agent Clash remains 100% agents.
- [x] **FPS Limit Setting (`60 / 90 / 120`):** Updated `FPS_VALUES` (`[60, 90, 120]`) & `FPS_LABELS` in `scripts/SettingsManager.gd` (auto-disabling desktop VSync when `> 60` FPS is chosen) and added `_add_fps_limit_row()` in `scripts/SettingsMenu.gd`.
- [x] **New Custom Character (`Spectre` / `dummy_shadow`, `part_id = 34`):** Sliced head, torso, hands, and legs to Cole's (`3`) exact `256x256` bounding boxes (`assets/sprites/modular/presets/dummy_shadow_*.png`), cloned Cole's `asset_pivots.json` (`*_3`/`*@3` -> `*_34`/`*@34`) and `pose_overrides.json` (`"3"` -> `"34"`), and registered in `scripts/ModularCharacter.gd` and `scripts/ProfileManager.gd`.
- [x] **Nade Gun & Bomb collision:** Updated `scripts/Bomb.gd` to use `CircleShape2D` (`cast_motion` + `get_rest_info`) + `hit_from_inside` raycast fallback so Nade Gun bombs collide/bounce reliably with players, terrain, and props just like Frag Grenades.
- [x] **Main Menu pedestal breathing animation:** Updated `_draw_hero_stage_pedestal()` in `scripts/MainMenu.gd` so the elliptical rings breathe smoothly in radius, glow, and thickness.
- [x] **Map previews regenerated:** Re-rendered `assets/tilemaps/preview_map_0.webp` through `preview_map_6.webp` (`1120x640`) with all updated HD sprites.
- [x] **Randomize Look:** Updated `scripts/AvatarGarage.gd` so Randomize Look never equips glasses (`face_acc_id = -1`).
- [x] **Removed missing Braided Viking Helm (`shop_hat_31`):** Filtered missing shop assets in `scripts/ProfileManager.gd`.
- [x] **Studio & Rig Fixes:** Fixed rotated part drag controls & Animator-style handles in `scripts/AssetPivotsPanel.gd`, synced torso `pose_overrides` in `scripts/ModularCharacter.gd` & `scripts/SoldierPreview.gd`, added default idle hand fallbacks, updated `_make_dummy_icon()`, and hid dummy preset name under `"Custom Character"` in `scripts/MainMenu.gd`.
- [x] **Shop UI & Bot Loot:** Styled Shop card/preview `BUY` buttons (`scripts/MainMenu.gd`) and fixed bot treasure-box loot pickup (`scripts/Arena.gd`, `scripts/PlayerController.gd`).
- [x] **Agent NC Progression & Achievement Unlocks (`scripts/ProfileManager.gd`, `scripts/AchievementManager.gd`, `scripts/MainMenu.gd`, `scripts/PoseEditor.gd`, `assets/data/coin_economy.json`, `assets/data/achievements_config.json`):** Set NC agent prices to 50, 100, 150, etc. per NC-purchased agent; reserve Draken, Wraith, Pharaoh, Ignis, and Ray Lina for claimable achievements; exclude them from NC purchases and random agent crates; display achievement rewards in the achievement panel.
