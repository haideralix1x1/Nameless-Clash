# Nameless Clash — Project Progress Tracker

Use this file to track completed work, remaining batches, and temporary testing changes across PCs (Home / Office).

## Workflow Rules
1. **Sync on "fetch from git" / "fetch latest":** Pull latest from `origin/main`, read `PROGRESS_TRACKER.md` immediately, and continue from the unchecked `[ ]` items.
2. **Never repeat `[x]` items:** Always keep this file updated as items are completed and push it to GitHub.
3. **HD Asset Slicing Rule:** When slicing from original high-res sheets, tight-crop each item at HD (`~384–512px` longest side) as transparent lossy `.webp` (instead of shrinking to `~100px` inside a `256x256` padded canvas) and automatically compensate `s`, `ox`, `oy` in `assets/data/asset_pivots.json` so anchors never shift.

---

## 1. HD Modular Cosmetics Upgrade (13 / 121 Done — 108 Remaining)

All items keep their exact `256x256` framing, `used_rect` position, and [asset_pivots.json](assets/data/asset_pivots.json) anchors (or tight-cropped HD transparent `.webp` with automatic `s`/`ox`/`oy` anchor compensation).
**Next Action (Office PC):** User will provide the original high-res source files/sheets for hats, hairs, glasses, and beards from the Office PC — slice/tight-crop all `[ ]` items directly from those original HD files (no AI image-gen quota needed). Do NOT repeat `[x]` items.

### Hairs (`assets/sprites/modular/hairs/`) — 11 / 34 Done, 23 Remaining
- [ ] `shop_hair_0.png`
- [ ] `shop_hair_1.png`
- [x] `shop_hair_2.png`
- [ ] `shop_hair_3.png`
- [ ] `shop_hair_4.png`
- [x] `shop_hair_5.png`
- [ ] `shop_hair_6.png`
- [ ] `shop_hair_7.png`
- [ ] `shop_hair_8.png`
- [ ] `shop_hair_9.png`
- [ ] `shop_hair_10.png`
- [ ] `shop_hair_11.png`
- [x] `shop_hair_12.png`
- [ ] `shop_hair_13.png`
- [ ] `shop_hair_14.png`
- [ ] `shop_hair_15.png`
- [ ] `shop_hair_16.png`
- [x] `shop_hair_17.png`
- [ ] `shop_hair_18.png` *(already crisp, still queued if doing all)*
- [ ] `shop_hair_19.png`
- [ ] `shop_hair_20.png`
- [x] `shop_hair_21.png`
- [x] `shop_hair_22.png`
- [ ] `shop_hair_23.png`
- [x] `shop_hair_24.png`
- [x] `shop_hair_25.png`
- [ ] `shop_hair_26.png`
- [ ] `shop_hair_27.png`
- [x] `shop_hair_28.png`
- [x] `shop_hair_29.png`
- [ ] `shop_hair_30.png`
- [ ] `shop_hair_31.png`
- [ ] `shop_hair_32.png`
- [x] `shop_hair_33.png`

### Hats (`assets/sprites/modular/hats/`) — 2 / 32 Done, 30 Remaining
*(Note: `shop_hat_31.png` was removed from the project.)*
- [ ] `shop_hat_0.png`
- [ ] `shop_hat_1.png`
- [ ] `shop_hat_2.png`
- [x] `shop_hat_3.png`
- [ ] `shop_hat_4.png`
- [ ] `shop_hat_5.png`
- [ ] `shop_hat_6.png`
- [ ] `shop_hat_7.png`
- [ ] `shop_hat_8.png`
- [ ] `shop_hat_9.png`
- [ ] `shop_hat_10.png`
- [ ] `shop_hat_11.png`
- [ ] `shop_hat_12.png`
- [x] `shop_hat_13.png`
- [ ] `shop_hat_14.png`
- [ ] `shop_hat_15.png`
- [ ] `shop_hat_16.png`
- [ ] `shop_hat_17.png`
- [ ] `shop_hat_18.png`
- [ ] `shop_hat_19.png`
- [ ] `shop_hat_20.png`
- [ ] `shop_hat_21.png`
- [ ] `shop_hat_22.png`
- [ ] `shop_hat_23.png`
- [ ] `shop_hat_24.png`
- [ ] `shop_hat_25.png`
- [ ] `shop_hat_26.png`
- [ ] `shop_hat_27.png`
- [ ] `shop_hat_28.png`
- [ ] `shop_hat_29.png`
- [ ] `shop_hat_30.png`
- [ ] `shop_hat_32.png`

### Glasses (`assets/sprites/modular/glasses/`) — 0 / 41 Done, 41 Remaining
- [ ] `shop_glasses_0.png` through `shop_glasses_40.png` (`0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40`)

### Beards (`assets/sprites/modular/beards/`) — 0 / 14 Done, 14 Remaining
- [ ] `shop_beard_0.png` through `shop_beard_13.png` (`0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13`)

---

## 2. Temporary / Testing Items (Remove Before Final Release)
- [ ] Remove testing FPS counter (`_setup_testing_fps_counter()` / `_process()`) in `scripts/SettingsManager.gd`

---

## 3. Recent Completed Work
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
