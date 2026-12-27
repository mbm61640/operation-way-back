# AGENTS.md — Developer & AI Agent Guide for OPERATION: WAY-BACK!

Welcome! Read this document first before editing code or generating assets for **OPERATION: WAY-BACK!** (Godot Engine 4.8, GDScript, `gl_compatibility` Desktop + WebAssembly).

---

## 1. Critical Art & Visual Rule: ZERO Code-Drawn Polygons!
- **NEVER draw game objects, characters, maps, weapons, crafting parts, relics, food icons, trees, buildings, projectiles, or vehicles using `draw_colored_polygon()`, `draw_polygon()`, or geometric primitives.**
- Every visual asset in the game MUST be a hand-painted 1990s Cartoon Network / *Codename: Kids Next Door* gouache illustration (`.jpg` stage painting or chroma-keyed transparent `.png` cutout sprite) stored under `godot/assets/`:
  - `godot/assets/side_bg/` — 9 painted California stage illustrations folded into L-shaped 3D Pop-Up Storybook Dioramas + `ui_california_map.jpg`
  - `godot/assets/diorama_props/` — 8 painted 3D foreground/midground diorama cutout props (`prop_toy_chest`, `prop_coffee_table`, `prop_picket_tire_swing`, `prop_soda_vending`, `prop_gas_pump_island`, `prop_diner_booth`, `prop_redwood_stump`, `prop_2x4_crate`)
  - `godot/assets/side_sprites/` — 7 spine-registered & sole-aligned Boy animation frames (`char_kid_idle_0..1`, `char_kid_pickup`, `char_kid_walk_0..3`), `char_dad`, `char_mom`, `char_rick`, `char_flo`, `char_ranger`, and `side_wagon`
  - `godot/assets/ui_icons/` — 27 painted 2×4 Armory Payloads (`part_*`), Gadgets (`part_*`), Throwables (`throw_*`), 90s Kid Relics (`relic_*`), and Shop Menu items (`shop_*`)
  - `godot/assets/highway/` — 42 painted first-person backseat weapons (`wep_*`), 3D physical projectiles & wreckage (`proj_fizz_mortar`, `proj_jawbreaker_slug`, `proj_hydro_jet_orb`, `proj_firework_star`, `debris_wheel_tire`, `debris_turret_scrap`, `hazard_oil_barrel`, `fx_comic_explosion`), vehicles (`enemy_*`), Goliath Mk-IV Boss (`enemy_goliath_boss`, `hwy_boss_crane`), and California highway landmarks (`hwy_goldengate_tower`, `hwy_redwood_trunk`, `hwy_lifeguard_surf`, `hwy_fruit_stand`, `hwy_sasquatch_sign`, `hwy_rolling_log`, `hwy_pelican_turret`)
- **Asset Loading Rule (`WebAssembly` & `.exe` Export Compatibility):** Always load textures via `PropSpriteLoader` (`get_side_bg`, `get_diorama_prop`, `get_side_sprite`, `get_ui_icon`, `get_highway_tex`), which prioritizes packed `ResourceLoader.load(res_path)` in exported `.pck`/WASM builds and supports live disk loading during local editor iteration.

---

## 2. True 3D Godot 4.8 Architecture (`godot/scripts/` & `godot/shaders/`)
- **`autoload/GameState.gd`**: Unified game state consolidating 30+ named 1990s pickups (`LOOT_CATALOG`) into **2 core currencies** (`scrap: int` for 2×4 Armory crafting/repairs/throwables, and `cash: int` for shops/arcade/diner). Holds `CHASSIS` (6), `PAYLOADS` (6), `GADGETS` (6), `THROWABLES` (3), `RELICS` (8), `CAR_RADIOS` (3), `CALIFORNIA_LEGS`, and `next_leg_sabotage` (carrying parking-lot vehicle pranks directly into highway combat).
- **`autoload/Juice.gd`**: Centralized game-feel singleton providing trauma-based `Camera3D` shake, FOV kicks, screen punch borders, and Movie-Maker-safe hit-stop/slow-mo.
- **`autoload/MusicEngine.gd` & `autoload/AudioSynth.gd`**: 100% procedural 22,050 Hz stereo `AudioStreamGenerator` playing 90s surf-spy rock, warm Rhodes/funk exploration grooves, V8 station-wagon engine/road-seam audio, tire blowouts, car-on-car sideswipe crunches, coin bounces, and `[RMB]` counter-reflect parries.
- **`shaders/`**:
  - `diorama_cutout.gdshader` & `diorama_stage_surface.gdshader`: Spatial toon shaders (`/ PI` Lambertian normalized, `TONE_MAPPER_AGX`) with real `DirectionalLight3D` shadow casting/receiving, hit-flash, foliage sway, and outer-rim-only golden interaction highlights.
  - `highway_road.gdshader` & `highway_fx_beam.gdshader`: True 3D curved/hilly California asphalt & terrain shader + volumetric police spotlights, chopper search-beams, and sonic shockwave rings.
- **`world/ExplorationRoom.gd`, `InteractiveProp.gd`, `PhysicalLoot3D.gd`, `characters/KidHero.gd`, `KidRig.gd`, `NpcCharacter.gd`, & 9 Stage Scripts**:
  - True `Node3D` L-Folded Pop-Up Storybook Dioramas (`Camera3D`, `DirectionalLight3D` cast silhouette shadows, `OmniLight3D` CRT/neon/sunbeams, foreground/midground 3D cutout props you physically walk behind, `RigidBody3D` bouncing loot fountains, and **Parked Rival Ambush Vehicle Sabotage**).
  - 9 California Stages: `KidBedroom.gd`, `HouseInterior.gd`, `HomeYard.gd`, `GasStationLot.gd`, `MiniMartInterior.gd`, `BixbyOverlook.gd`, `DinerLot.gd`, `DinerInterior.gd`, and `RedwoodOutpost.gd`.
- **`highway/HighwayShooter.gd`, `HighwayWorld3D.gd`, `DuelVehicle3D.gd`, `CombatProjectile3D.gd`, `GoliathBoss3D.gd`**:
  - True `Node3D` Backseat Vehicle-Duel Arena with `[A]/[D]` bench-seat slide-lean (shifting `Camera3D` lateral sightlines around armored bull-bars and dodging bumper-rams/spotlights), `[SPACE]` vinyl-seat duck-cover + `PERFECT DUCK!`, and `[RMB]` Finger-Gun Sonic Shockwave rocket counter-reflection.
  - 100% physical 3D projectiles (`CombatProjectile3D` + `Trail3D`), deliberate 1–2 car close-range duels, 3-part vehicle destruction (`LEFT TIRE` blowout + rim sparks + `Trail3D` skidmarks, `RIGHT TIRE`, `WEAPON MOUNT` shatter), Car-on-Car Sideswipe Crashes, 5 distinct 2-attack KND duelists, and the 3-phase 3D `GOLIATH MK-IV` Logging-Mech Final Boss.
- **`ui/ExplorationHUD.gd`, `ArmoryWizardView.gd`, `CaliforniaMapView.gd`, `WeaponRenderer.gd`**: Unobstructed floating top-bar cards, comic found-item cards, 4-step 2×4 Tactical Armory Wizard, and 1994 Illustrated California Coast Road-Trip Atlas.

---

## 3. Running, Movie Maker `.mp4` Playtesting & CI/CD
- **Launch Playable Window:** `PLAY_GODOT_GAME.bat` (or `UPDATE_AND_PLAY.bat`)
- **Headless Import Check:** `Godot_v4.8-stable_win64_console.exe --headless --import --path godot`
- **Live Movie Maker Video + Audio Playtest Loop (`.avi` → FFmpeg `.mp4`):**
  - Exploration Diorama Capture: `Godot_v4.8-stable_win64_console.exe --path godot --fixed-fps 30 --quit-after 270 --write-movie explore.avi -- --movie-explore`
  - Highway Vehicle-Duel Capture: `Godot_v4.8-stable_win64_console.exe --path godot --fixed-fps 30 --quit-after 480 --write-movie combat.avi -- --movie-combat`
- **Automated 16-Screen Visual Smoke Capture:** `Godot_v4.8-stable_win64_console.exe --path godot -- --smoke-capture`
- **Automated Gameplay Assertion Test:** `Godot_v4.8-stable_win64_console.exe --path godot -- --action-test`
- **Installed Agent Skills (`.agents/skills/`):** 59 Godot 4.8 & game-design skills (`godot-3d`, `godot-game-feel`, `godot-shaders-vfx`, `godot-physics`, `auditing-game-screen-readability`, `maximizing-game-feel`, `gdmcp`, etc.).
- **CI/CD (`.github/workflows/build-and-deploy.yml`):** Every push to `main` automatically builds and deploys the HTML5 WebAssembly game to **GitHub Pages (`https://mbm61640.github.io/operation-way-back/`)** and uploads `OperationWayBack_Win64.zip` to **GitHub Releases (`latest`)**.
