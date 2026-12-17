# Nameless Clash — Project & Codex Handoff Guide

> **Engine:** Godot 4.7.2 (`Forward Plus`, GDScript)  
> **Repository Root:** `d:\Apps\Nameless-Clash`  
> **Main Scene:** `res://scenes/SplashScreen.tscn` (`SplashScreen` → `TitleIntro` → `MainMenu` → `Lobby` / `Arena`)  
> **Target Platforms:** Android (landscape, primary mobile touch UI) & Windows Desktop (`1920x1080` canvas_items expand, scale `1.68`)

---

## 1. Toolchain, Build & Deployment

- **Godot CLI (Windows):** `D:\Apps\Godot\Godot_v4.7.2-stable_win64_console.exe`
- **Export Preset:** `"Android"` in `export_presets.cfg` → `d:\Apps\Nameless-Clash\build\NamelessClash-release.apk`
- **Export APK (PowerShell):**
  ```powershell
  & "D:\Apps\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "d:\Apps\Nameless-Clash" --export-release "Android" "d:\Apps\Nameless-Clash\build\NamelessClash-release.apk"
  ```
- **Install on Connected Android Phone:**
  ```powershell
  adb devices
  adb -s R3CR50H2P7X install -r "d:\Apps\Nameless-Clash\build\NamelessClash-release.apk"
  ```
- **Desktop Launch / LAN Test:** `Play_PC_Desktop.bat`, `Test_LAN_2_Players.bat`
- **Editor Warning:** If `scripts/MainMenu.gd` or other scripts are open in the Godot Editor, saving from the editor can overwrite external disk edits.
- **Testing Preference:** The user tests directly on device/desktop — do not waste turns running headless verification tests unless requested.

---

## 2. Autoload Singletons (`project.godot`)

1. **`SettingsManager`** (`scripts/SettingsManager.gd`): Persists audio, controls, touch button layout (`btn_knife`, `btn_bomb`, etc.), `gravity_scale`, `jet_speed_scale`, `unlimited_jetpack`, `random_guns_mode`, `economy_mode`.
2. **`ProfileManager`** (`scripts/ProfileManager.gd`): Player profile (`player_name`), unlocked/equipped `archetype_id`, modular avatar parts, gun skins (`get_gun_skin_def`, `get_gun_skin_tint`, `get_gun_skin_badge`), color swatches, `ARCHETYPES`.
3. **`NetworkManager`** (`scripts/NetworkManager.gd`): Match state, LAN/Hotspot UDP discovery & ENet multiplayer, room creation (`host_game(room_name, password)` — defaults to `<HostPlayerName>_Arena` with optional password), `MAX_TOTAL_PLAYERS = 10` (players + bots cap), team assignments (`team_count` 2–5, `bot_team_assignments`), `lobby_bot_roster`, `get_rules_dict()` / `apply_rules_dict()`, Gun Master stages, Chase state (`chase_chaser_id`, `chase_caught_order`, `chase_rematch_roster`, `chase_event` signal with 4 args: `text, col, subject_pid, actor_pid`).
4. **`AchievementManager`** (`scripts/AchievementManager.gd`): Tracks combat/mode achievements and emits `achievement_unlocked`.

---

## 3. Codebase Map (`scripts/` & `scenes/`)

### Menus, Lobby & Styling
- `scripts/SplashScreen.gd` / `scenes/SplashScreen.tscn`: Boot splash animation.
- `scripts/TitleIntro.gd` / `scenes/TitleIntro.tscn`: Intro sequence into Main Menu.
- `scripts/MainMenu.gd` / `scenes/MainMenu.tscn`: Main hub, mode selection, **Match Settings** overlay (`_build_match_settings_overlay`), **Create Local Room** overlay (`_build_local_host_overlay`), Map selector, Restrict Guns grid, Live Mode Demo previews (`ModeDemoArena.gd`, `LocalWifiDemoPreview.gd`).
  - **Settings Layout Convention:** Both Match Settings and Create Local Room are organized into two sections:
    - **`GAME CONFIGURATIONS`** (above Match Type): `TOTAL BOTS:` / `MAX PLAYERS:` + `BOTS:`, all 3 sliders on 1 line (`GRAVITY:`, `JET SPEED:`, `TIMER:`), and `MAP:` + `Unlimited Jetpack` on 1 line.
    - **`MATCH SETTINGS`** (Match Type + mode-specific options underneath): `MATCH TYPE:` / `MODE:`, `TEAMS:` + `YOUR TEAM:` (`Solo (You)` / `You + N`), `WEAPON MODE:` (`LOADOUT` / `RANDOM GUNS` / `MONEY SYSTEM`), `RESTRICT GUNS:`, and Chase variant (`Elimination` vs `Tag Match`).
- `scripts/Lobby.gd` / `scenes/Lobby.tscn`: Pre-match room & **SQUAD SLOTS**. Renders human players and AI bots (`NetworkManager.lobby_bot_roster`) with head portraits (`_make_player_head_icon`), names, and team switching.
- `scripts/AvatarGarage.gd` / `scenes/AvatarGarage.tscn`: Character, skin, hair/hat, and loadout customization.
- `scripts/SettingsMenu.gd` / `scenes/SettingsMenu.tscn`: Audio, graphics, and touch HUD layout editor.
- `scripts/UIStyle.gd`: Shared Layer Lab UI styling, sliders (`style_tactical_slider`), card/layer buttons, and `attach_button_motion` (subtle hover scale `1.015–1.02`).

### Core Gameplay & Combat
- `scripts/Arena.gd` / `scenes/Arena.tscn`: Map loading, spawn system, bot spawning (`_spawn_initial_bots` using `NetworkManager.lobby_bot_roster`, `_spawn_bot`), Gun Master stage progression, Chase catch/tag/soul/lightning logic, Treasure Box & pickup spawns, team visuals & win conditions (First to 100 kills in Team Battle).
- `scripts/PlayerController.gd` / `scenes/Player.tscn`: Player movement, jetpack physics (`gravity_scale`, `jet_speed_scale`, `unlimited_jetpack`), AI bot navigation/combat/detours, weapon firing, universal Combat Knife (`try_knife_attack`, 50% damage), Gun Master Knife+Dash stage, Chase Chaser/Runner/Soul behavior.
- `scripts/HUD.gd`: In-match HUD, virtual joysticks, ability/ult buttons, `_btn_knife` (hidden in Agents & Chase modes; uses bomb slot position in Gun Master), `_btn_bomb`, Gun Master current/next weapon HUD, Team Score banner & grouped team scoreboard modal, Chase event feed (`_on_chase_event` shows `[Actor Head Icon] CAUGHT/TAGGED [Subject Head Icon]`).
- `scripts/ModularCharacter.gd` & `scripts/SoldierPreview.gd`: Layered character sprite rig (legs, torso, head, hair, masks, accessories, team outline).
- `scripts/Weapon.gd`: Weapon definitions, categories (`shotguns`, `snipers`, `explosives`, etc.), agent weapons (`warlord_knife`, etc.), skin/zoom/muzzle settings.
- `scripts/Bullet.gd` / `scenes/Bullet.tscn`: Projectiles, hit detection, explosions/impacts.
- `scripts/Bomb.gd` & `scripts/Explosion.gd` / `scenes/Explosion.tscn`: Throwables (Cluster bombs detonate on contact/impact) and explosion VFX/damage.
- `scripts/AgentData.gd`, `scripts/AgentSummon.gd`, `scripts/AgentPreviewArena.gd`, `scripts/AgentPreviewFX.gd`: Agent Clash roster, abilities, summons, and live preview arena.
- `scripts/PlatformHazardZone.gd`: Map hazard/lightning zones.

### In-App Studio & Authoring Tools
- `scripts/PoseEditor.gd` / `scenes/PoseEditor.tscn` (`Edit Character Poses.tscn`): Character pose & animation editor.
- `scripts/LevelDesignerPanel.gd`: Nameless Studio level/map editor (supports folder-by-folder tile filtering, no auto-collider option, drag/snap, entity scale).
- `scripts/AssetManagerPanel.gd` & `scripts/AssetPivotsPanel.gd`: Asset browser and pivot/region configuration.

---

## 4. Game Modes & Rules Summary

- **Player + Bot Cap:** `10` total (`MAX_TOTAL_PLAYERS`) across Offline, Local Wi-Fi/Hotspot, and Multiplayer.
- **Gun Game:**
  - **Free-For-All**, **Team Battle** (2–5 teams, `max_t` clamped by `1 + bot_count - single_ally_bots`, First to 100 kills wins, blue teammate outlines), **Gun Master** (2 random 14-stage weapon ladders ending in Knife + Dash; no floor pickups/drops/bombs).
  - Weapon modes: **Loadout**, **Random Guns**, **Money System**.
  - **Restrict Guns:** Grid selector with `BLOCK ALL` / `ALLOW ALL` toggle (blocking all leaves Knife + map throwables).
- **Agent Clash:** Unique agent kits (3 abilities + Ultimate), FFA or Team Battle, no knife button on HUD.
- **Chase Mode:** **Elimination Chase** (2 or 5 min timer; caught runners become Souls; Lightning Zone shrinks) and **Tag Match** (2/5/10/15 min timer; tag swaps Chaser). No knife button on HUD.

---

## 5. Assets & Tooling (`assets/`, `tools/`, `Docs/`)

- `assets/data/regional_bot_names.json`: Regional bot name pools used by `NetworkManager.get_regional_bot_names`.
- `assets/tilemaps/`, `assets/sprites/`, `assets/weapons/`, `assets/icons/`, `assets/audio/`, `assets/Layer Lab/`: Game art (including lossy WebP loopable Gothic Caverns tiles/BGs), weapon sheets, UI theme assets, and SFX.
- `tools/`: Helper GDScript/Python/PowerShell asset baking scripts (`bake_map_sheets.gd`, `build_weapon_sheets.ps1`, etc.) and installer script (`NamelessClash_Setup.iss`).
- `Docs/` & `PROGRESS_TRACKER.md`: Existing project notes and progress tracker.
