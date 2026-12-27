# AGENTS.md — Developer & AI Agent Guide for OPERATION: WAY-BACK!

Welcome! Read this document first before editing code or generating assets for **OPERATION: WAY-BACK!** (Godot Engine 4.8, GDScript, `gl_compatibility` Desktop + WebAssembly).

---

## 1. Critical Art & Visual Rule: ZERO Code-Drawn Polygons!
- **NEVER draw game objects, characters, maps, weapons, crafting parts, relics, food icons, trees, buildings, or vehicles using `draw_colored_polygon()`, `draw_polygon()`, or geometric primitives.**
- Every visual asset in the game MUST be a hand-painted 1990s Cartoon Network / *Codename: Kids Next Door* gouache illustration (`.jpg` backdrop or chroma-keyed transparent `.png` sprite) stored under `godot/assets/`:
  - `godot/assets/side_bg/` — 9 painted 2.5D walkable California stage backdrops + `ui_california_map.jpg`
  - `godot/assets/side_sprites/` — 7 spine-registered & sole-aligned Boy animation frames (`char_kid_idle_0..1`, `char_kid_pickup`, `char_kid_walk_0..3`), `char_dad`, `char_mom`, `char_rick`, `char_flo`, `char_ranger`, and `side_wagon`
  - `godot/assets/ui_icons/` — 27 painted 2×4 Armory Payloads (`part_*`), Gadgets (`part_*`), Throwables (`throw_*`), 90s Kid Relics (`relic_*`), and Shop Menu items (`shop_*`)
  - `godot/assets/highway/` — 34 painted first-person backseat weapons (`wep_*`), vehicles (`enemy_*`), Goliath Mk-IV Boss (`enemy_goliath_boss`, `hwy_boss_crane`), and California highway landmarks (`hwy_goldengate_tower`, `hwy_redwood_trunk`, `hwy_lifeguard_surf`, `hwy_fruit_stand`, `hwy_sasquatch_sign`, `hwy_rolling_log`, `hwy_pelican_turret`)
- **Asset Loading Rule (`WebAssembly` & `.exe` Export Compatibility):** Always load textures via `PropSpriteLoader` (`get_side_bg`, `get_side_sprite`, `get_ui_icon`, `get_highway_tex`), which prioritizes packed `ResourceLoader.load(res_path)` in exported `.pck`/WASM builds and supports live disk loading during local editor iteration.

---

## 2. Project Architecture (`godot/scripts/`)
- **`autoload/GameState.gd`**: Unified V2 game state. Consolidates 30+ named 1990s pickups (`LOOT_CATALOG`) into **2 core currencies** (`scrap: int` for 2×4 Armory crafting/repairs/throwables, and `cash: int` for shops/arcade/diner). Holds `CHASSIS` (6), `PAYLOADS` (6), `GADGETS` (6), `THROWABLES` (3), `RELICS` (8), `CAR_RADIOS` (3), and `CALIFORNIA_LEGS` (branching `CA-1` vs `US-101` 615-mile journey).
- **`autoload/MusicEngine.gd` & `autoload/AudioSynth.gd`**: 100% procedural 22,050 Hz stereo `AudioStreamGenerator` playing 90s surf-spy rock, exploration funk, V8 station-wagon engine/road-seam audio, and backseat ducking low-pass muffle.
- **`autoload/SceneManager.gd`**: Fade-transition switcher across all 9 walkable stages + `"highway_leg"`.
- **`characters/KidHero.gd`, `KidRig.gd`, `NpcCharacter.gd`**: 2.5D belt-scroller controller with Y-depth scaling (`0.88x..1.08x`), per-room `light_tint` grounding, dual foot-pinned contact shadows, 7-frame hand-drawn boy gait, stepping Dad, and skating Flo.
- **`world/ExplorationRoom.gd`, `InteractiveProp.gd`, & 9 Stage Scripts**:
  1. `KidBedroom.gd` (LA Bedroom — SNES easter egg & stashes)
  2. `HouseInterior.gd` (Living Room & Kitchen — Mom's Lost Wagon-Keys `$10` Quest)
  3. `HomeYard.gd` (Backyard Treehouse HQ Relic Picker, Garage 2×4 Armory & Driveway Wagon)
  4. `GasStationLot.gd` & `MiniMartInterior.gd` (Mile 195 Morro Bay 99¢ Surf-Gas & Rick's Mart + Arcade Minigame)
  5. `BixbyOverlook.gd` (Mile 260 Big Sur & Bixby Creek Bridge Scenic Vista + Brass Telescope)
  6. `DinerLot.gd` & `DinerInterior.gd` (Mile 345 Monterey Bay Chrome Star Diner, Flo & Wurlitzer Mixtape Jukebox)
  7. `RedwoodOutpost.gd` (Mile 560 Humboldt Drive-Thru Redwood, Sasquatch Statue & Ranger Gus)
- **`ui/ExplorationHUD.gd`, `ArmoryWizardView.gd`, `CaliforniaMapView.gd`, `WeaponRenderer.gd`**: 2-currency HUD, comic found-item cards, 4-step 2×4 Tactical Armory Wizard, and 1994 Illustrated California Coast Road-Trip Atlas.
- **`highway/HighwayShooter.gd`**: 40-strip winding & hilly pseudo-3D California highway shooter + multi-phase `GOLIATH MK-IV` Logging-Mech Final Boss at Avenue of the Giants.

---

## 3. Running & Automated Visual QA
- **Launch Playable Window:** `PLAY_GODOT_GAME.bat` (or `UPDATE_AND_PLAY.bat`)
- **Headless Import Check:** `Godot_v4.8-stable_win64_console.exe --headless --import --path godot`
- **Automated 16-Screen Visual Smoke Capture:** `Godot_v4.8-stable_win64_console.exe --path godot -- --smoke-capture`
- **Automated Gameplay Assertion Test:** `Godot_v4.8-stable_win64_console.exe --path godot -- --action-test`
- **CI/CD (`.github/workflows/build-and-deploy.yml`):** Every push to `main` automatically builds and deploys the HTML5 WebAssembly game to **GitHub Pages** and uploads `OperationWayBack_Win64.zip` to **GitHub Releases (`latest`)**.

---

## 4. Next Planned Gameplay Milestone: Slower Real-Traffic Pacing & Signature 2-Attack Vehicle Duels
The next major gameplay evolution in `godot/scripts/highway/HighwayShooter.gd` is shifting highway combat away from fast arcade spawn spam toward **deliberate, realistic highway pacing**:
1. **1–2 Pacing Vehicles at a Time (`3x–5x` Higher HP, ~14–25s TTK):** Cars pull up from the horizon, match Dad's speed, flash amber **turn-signal blinkers (`0.8s`)** before smoothly changing lanes, and alternate between `CRUISING`, `ENGAGING` (surging closer for a telegraphed attack), and `RECOVERING`—fishtailing off onto the shoulder with smoking tires when defeated.
2. **Re-Anchored Hype Gauge:** Gain Hype from weak-spot crits, mid-air projectile intercepts, attack wind-up interrupts, and clean `[SPACE]` duck-dodges rather than raw kill count.
3. **2 Learnable Signature Attacks per Vehicle:**
   - **Sedan (*The Tailgater*):** Pop-Up Roof Hatch 3-Burst + Side-Lane Arcing Canister Lob
   - **Minivan (*The Broadsider*):** Sliding Side-Door Twin Bottle-Rockets + Sunroof 4-Piece Junk Fan
   - **Police Cruiser (*The Interceptor*):** Strobe Lightbar Siren Rings (shoot lightbar during tell to stun!) + Tailgate Spotlight Lock (`[SPACE]` Duck)
   - **18-Wheeler Semi (*The Roadblock*):** Exhaust-Stack Air-Horn Concussion Wave (`[SPACE]` Duck) + Rolling Hazard Drop & Heavy Slug
   - **Coastal Chopper (*The Spotter*):** Nose-Dip 3-Flare Volley + Interruptible Sweeping Search-Beam
