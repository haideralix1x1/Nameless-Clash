# Nameless Clash — Project Progress Tracker

Use this file to track completed work, remaining batches, and temporary testing changes across PCs (Home / Office).

## Workflow Rules
1. **Sync on "fetch from git" / "fetch latest":** Pull latest from `origin/main`, read `PROGRESS_TRACKER.md` immediately, and continue from the unchecked `[ ]` items.
2. **Never repeat `[x]` items:** Always keep this file updated as items are completed and push it to GitHub.
3. **Target Asset Standard (All Assets Except Maps — Agents, Characters, Hats, Hairs, Glasses, Beards, Accessories):**
   - **Resolution & Trim:** Tight-cropped with **zero empty border pixels**, **`~420px` longest side** (`384–420px`), transparent lossy **`.webp`** (`quality ~0.88`, typically **15–30 KB** per asset), stored in **`<category>/hd/`** (e.g. `hairs/hd/`, `hats/hd/`, `beards/hd/`, `glasses/hd/`).
   - **Art Style:** Crisp 2D cartoon vector look matching `shop_hair_0/1/3/6/7.webp` — bold pure-black `#0A0A0A` ink outlines, hard-edged cel-shading, zero blur/gradients.
   - **Anchor Safety:** Always automatically compensate `s`, `ox`, `oy` in `assets/data/asset_pivots.json` so anchors and visual size never shift.

---

## 1. List 1 — Trimmed WebP Conversion (201 / 201 Done — 0 Remaining)

All modular shop cosmetics are trimmed (zero empty pixels) and converted to transparent `.webp` with automatic `s`/`ox`/`oy` anchor compensation in [asset_pivots.json](assets/data/asset_pivots.json) (includes both standard-res and HD items).
- [x] **Hairs** (`assets/sprites/modular/hairs/`): `shop_hair_0.webp` – `shop_hair_89.webp` (**90 / 90**)
- [x] **Hats** (`assets/sprites/modular/hats/`): `shop_hat_0.webp` – `shop_hat_44.webp` *(excluding removed `shop_hat_31`)* (**44 / 44**)
- [x] **Beards** (`assets/sprites/modular/beards/`): `shop_beard_0.webp` – `shop_beard_25.webp` (**26 / 26**)
- [x] **Glasses** (`assets/sprites/modular/glasses/`): `shop_glasses_0.webp` – `shop_glasses_40.webp` (**41 / 41**)

---

## 2. List 2 — HD Crisp Upgrade Queue (54 / 201 Done — 147 Remaining)

Only items upgraded to crisp HD (`~384–512px` longest side or native crisp HD) are marked `[x]` here.
**Order:** Hairs → Hats → Beards → Glasses. Do NOT repeat `[x]` items.

### Hairs (`assets/sprites/modular/hairs/`) — 28 / 90 Done, 62 Remaining
- [x] `shop_hair_0.webp`
- [x] `shop_hair_1.webp`
- [x] `shop_hair_2.webp`
- [x] `shop_hair_3.webp`
- [x] `shop_hair_4.webp`
- [x] `shop_hair_5.webp`
- [x] `shop_hair_6.webp`
- [x] `shop_hair_7.webp`
- [x] `shop_hair_8.webp`
- [x] `shop_hair_9.webp`
- [x] `shop_hair_10.webp`
- [x] `shop_hair_11.webp`
- [x] `shop_hair_12.webp`
- [x] `shop_hair_13.webp`
- [x] `shop_hair_14.webp`
- [x] `shop_hair_15.webp`
- [x] `shop_hair_16.webp`
- [x] `shop_hair_17.webp`
- [x] `shop_hair_18.webp` *(already crisp)*
- [x] `shop_hair_19.webp`
- [x] `shop_hair_20.webp`
- [x] `shop_hair_21.webp`
- [x] `shop_hair_22.webp`
- [ ] `shop_hair_23.webp`
- [x] `shop_hair_24.webp`
- [x] `shop_hair_25.webp`
- [ ] `shop_hair_26.webp`
- [ ] `shop_hair_27.webp`
- [x] `shop_hair_28.webp`
- [x] `shop_hair_29.webp`
- [ ] `shop_hair_30.webp`
- [ ] `shop_hair_31.webp`
- [ ] `shop_hair_32.webp`
- [x] `shop_hair_33.webp`
- [ ] `shop_hair_34.webp` – `shop_hair_72.webp` *(39 new hairs — needs HD upgrade)*
- [ ] `shop_hair_73.webp` – `shop_hair_81.webp` *(9 new hairs — pending HD confirmation)*
- [ ] `shop_hair_82.webp` – `shop_hair_89.webp` *(8 new hairs — pending HD confirmation)*

### Hats (`assets/sprites/modular/hats/`) — 14 / 44 Done, 30 Remaining
*(Note: `shop_hat_31.png` was removed from the project.)*
- [ ] `shop_hat_0.webp`
- [ ] `shop_hat_1.webp`
- [ ] `shop_hat_2.webp`
- [x] `shop_hat_3.webp`
- [ ] `shop_hat_4.webp`
- [ ] `shop_hat_5.webp`
- [ ] `shop_hat_6.webp`
- [ ] `shop_hat_7.webp`
- [ ] `shop_hat_8.webp`
- [ ] `shop_hat_9.webp`
- [ ] `shop_hat_10.webp`
- [ ] `shop_hat_11.webp`
- [ ] `shop_hat_12.webp`
- [x] `shop_hat_13.webp`
- [ ] `shop_hat_14.webp`
- [ ] `shop_hat_15.webp`
- [ ] `shop_hat_16.webp`
- [ ] `shop_hat_17.webp`
- [ ] `shop_hat_18.webp`
- [ ] `shop_hat_19.webp`
- [ ] `shop_hat_20.webp`
- [ ] `shop_hat_21.webp`
- [ ] `shop_hat_22.webp`
- [ ] `shop_hat_23.webp`
- [ ] `shop_hat_24.webp`
- [ ] `shop_hat_25.webp`
- [ ] `shop_hat_26.webp`
- [ ] `shop_hat_27.webp`
- [ ] `shop_hat_28.webp`
- [ ] `shop_hat_29.webp`
- [ ] `shop_hat_30.webp`
- [ ] `shop_hat_32.webp`
- [x] `shop_hat_33.webp` *(Viking Fury Helm)*
- [x] `shop_hat_34.webp` *(Royal Jester Cap)*
- [x] `shop_hat_35.webp` *(Outback Trail Hat)*
- [x] `shop_hat_36.webp` *(Lion King Mane)*
- [x] `shop_hat_37.webp` *(Bog Witch Hat)*
- [x] `shop_hat_38.webp` *(Master Chef Toque)*
- [x] `shop_hat_39.webp` *(Floppy Bunny Hat)*
- [x] `shop_hat_40.webp` *(Fox Ear Fedora)*
- [x] `shop_hat_41.webp` *(Antler Pine Hat)*
- [x] `shop_hat_42.webp` *(Shark Bite Cap)*
- [x] `shop_hat_43.webp` *(Dragon Scale Helm)*
- [x] `shop_hat_44.webp` *(Hawk Crest Helm)*

### Glasses (`assets/sprites/modular/glasses/`) — 0 / 41 Done, 41 Remaining
- [ ] `shop_glasses_0.webp` through `shop_glasses_40.webp` (`0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40`)

### Beards (`assets/sprites/modular/beards/`) — 12 / 26 Done, 14 Remaining
- [ ] `shop_beard_0.webp` through `shop_beard_13.webp` (`0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13`)
- [x] `shop_beard_14.webp` *(Noble Brown Handlebar)*
- [x] `shop_beard_15.webp` *(Spiky Dark Stache)*
- [x] `shop_beard_16.webp` *(Fluffy Blonde Stache)*
- [x] `shop_beard_17.webp` *(Frosty Wolf Beard)*
- [x] `shop_beard_18.webp` *(Golden Wizard Beard)*
- [x] `shop_beard_19.webp` *(Obsidian Walrus)*
- [x] `shop_beard_20.webp` *(Dark Van Dyke)*
- [x] `shop_beard_21.webp` *(Sleek Black Chinstrap)*
- [x] `shop_beard_22.webp` *(Midnight Spiky Beard)*
- [x] `shop_beard_23.webp` *(Flame Barbarian Beard)*
- [x] `shop_beard_24.webp` *(Silver Sage Beard)*
- [x] `shop_beard_25.webp` *(Golden Puff Beard)*

---

## 3. Temporary / Testing Items (Remove Before Final Release)
- [ ] Remove testing FPS counter (`_setup_testing_fps_counter()` / `_process()`) in `scripts/SettingsManager.gd`

---

## 4. Recent Completed Work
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
