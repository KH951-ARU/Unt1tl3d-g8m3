# Project Anthem — Development Checklist

## 1. Repository and Git LFS Setup
- [x] Run `git init -b main` and `git lfs install` inside the folder holding `project.godot`.
- [x] Add `.gitignore` ignoring `.godot/`, `builds/`, `export/`, compiled binaries (`*.exe`, `*.pck`, `*.zip`, `*.dmg`, `*.apk`, `*.aab`), `*.translation`, `.mono/`, `.DS_Store`, and `Thumbs.db`—keeping `export_presets.cfg` and `.import` files tracked.
- [x] Add `.gitattributes` enforcing `eol=lf` for Godot text files (`.gd`, `.tscn`, `.tres`, `.godot`, `.import`, `.gdshader`) and routing binary art, audio, fonts, `.scn`, and `.res` files through Git LFS.
- [x] Create the feature-based folder layout (`addons/`, `assets/`, `entities/`, `levels/`, `systems/`, `ui/`).
- [x] Commit `.gitattributes` and `.gitignore` first, then make the initial project commit and push to `origin main`.

## 2. Automated Tag Exports (GitHub Actions)
- [x] In Godot under **Project > Export**, add export presets named `Windows Desktop` and `Linux`, then commit `export_presets.cfg`.
- [x] Add `.github/workflows/release-exports.yml` with `GODOT_VERSION` and the `barichello/godot-ci` container tag matched to your installed Godot version (from **Help > About**, switching to the `mono-` image and `.mono` template path if using C#/.NET).
- [x] On GitHub, open **Settings > Actions > General > Workflow permissions**, enable **Read and write permissions**, and save.
- [x] Push a `v`-prefixed tag (such as `v0.1.0`) to verify that zipped Windows and Linux builds publish to a GitHub Release.

## 3. Playable Movement Prototype
- [x] Add Input Map actions under **Project > Project Settings > Input Map**: `move_forward`, `move_back`, `move_left`, `move_right`, `jump`, `toggle_flight`, `toggle_hover`, `ascend`, and `descend`.
- [x] Build `javelin.tscn` with a `CharacterBody3D` root, `CollisionShape3D` (`CapsuleShape3D`), placeholder `MeshInstance3D`, and `CameraPivot` -> `SpringArm3D` -> `Camera3D`.
- [x] Attach `javelin_controller.gd` handling `GROUND`, `FLIGHT`, and `HOVER` states, zero fall damage, and thruster heat overheat/cooldown rules.
- [x] Drop `javelin.tscn` into a test scene with a flat `StaticBody3D` floor, a `DirectionalLight3D`, and an `Area3D` water volume wired to `in_cooling_water`, then test with `F5`.
- [x] Add a minimal HUD showing the thruster heat bar, overheat state, and current movement mode.

## 4. Core Combat and RPG Systems
- [ ] Implement damage types (**Impact/Kinetic**, **Acid**, **Fire**, **Ice**, **Lightning**), anti-health tags (**Shield Breaker**, **Armor Buster**), and **Impact** vs. **Blast** delivery tags against red health, blue shield, and yellow armor bars.
- [ ] Build the **Primer and Detonator** system so detonating a primed target consumes the primer flag and triggers the detonating suit's combo bonus (**Combo Impact**, **Combo Blast**, **Combo Chains**, or **Combo Aura**).
- [ ] Implement the additive inscription bucket feeding into `Base Damage × (1 + Additive Bonuses) × (1 + Critical Bonus) × Defense-Bar Multiplier × Debuff Multiplier`.
- [ ] Prototype loadout slots (**2** weapons, **1** melee weapon, **2** offensive Gear abilities, **1** Support Gear slot, up to **6** Components, and consumable Sigils).
- [ ] Differentiate the four Javelin archetypes (all-rounder, shielded tank, hovering elemental caster, and high-mobility melee specialist) plus enemy weak points and defence bars.

## 5. Enemy AI & Combat Encounters
- [ ] Build a reusable base enemy scene (`enemy_base.tscn`) with a `NavigationAgent3D`, health/shield/armor bar component, weak-point hitboxes (`Area3D`), and status-effect receiver.
- [ ] Implement basic enemy archetypes: close-range rusher, ranged rifleman, shielded sniper/caster, and heavy armored unit.
- [ ] Add an encounter spawner (`encounter_zone.gd`) supporting wave triggers, spawn-portal telegraphs, and completion signals.
- [ ] Implement loot drops (health/ammo pickups and rarity-tiered gear/weapon engrams) on enemy defeat.

## 6. World, Traversal & Mission Loop
- [ ] Block out a vertical test arena (`bastion_test_zone.tscn`) featuring canyon cliffs, waterfalls/cooling pools, elevated sniper perches, and indoor/outdoor transitions.
- [ ] Add environmental cooling & hazard triggers (waterfall mist, thermal vents, and lightning/weather pockets affecting thruster heat).
- [ ] Build a simple **Forge / Loadout Menu** UI to swap Javelin archetypes, weapons, Gear abilities, and Components before launching a mission.
- [ ] Wire up a minimal mission loop: **Fort Hub / Forge** → **Expedition Drop-In** → **2–3 World Events / Boss Encounter** → **End-of-Expedition Loot Summary**.

## 7. Audio, VFX & Game Feel
- [ ] Add thruster jet trails, sonic-boom flight entry burst, hover heat shimmer, and water-skim spray particles (`GPUParticles3D`).
- [ ] Create distinct visual and audio telegraphs for **Primer** status icons/auras and **Combo Detonation** chimes + screen feedback.
- [ ] Add floating damage numbers color-coded by defense bar (red, blue, yellow) and critical/weak-point hits, plus directional hit-indicator arcs.
- [ ] Hook up dynamic thruster jet pitch/loop audio, weapon fire/reload SFX, and combat vs. free-flight music stems.

## 8. Vertical Slice Release (`v0.2.0`)
- [ ] Run a performance and collision pass across all flight paths to fix snagging geometry or out-of-bounds gaps.
- [ ] Balance thruster heat capacity, cooldown rates, and combo damage multipliers across all four Javelin archetypes.
- [ ] Tag `v0.2.0` and verify the GitHub Actions workflow publishes playable Windows and Linux vertical-slice builds.

