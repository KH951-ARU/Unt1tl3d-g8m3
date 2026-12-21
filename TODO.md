# Project Anthem — Development Checklist

## 1. Repository and Git LFS Setup
- [ ] Run `git init -b main` and `git lfs install` inside the folder holding `project.godot`.
- [ ] Add `.gitignore` ignoring `.godot/`, `builds/`, `export/`, compiled binaries (`*.exe`, `*.pck`, `*.zip`, `*.dmg`, `*.apk`, `*.aab`), `*.translation`, `.mono/`, `.DS_Store`, and `Thumbs.db`—keeping `export_presets.cfg` and `.import` files tracked.
- [ ] Add `.gitattributes` enforcing `eol=lf` for Godot text files (`.gd`, `.tscn`, `.tres`, `.godot`, `.import`, `.gdshader`) and routing binary art, audio, fonts, `.scn`, and `.res` files through Git LFS.
- [ ] Create the feature-based folder layout (`addons/`, `assets/`, `entities/`, `levels/`, `systems/`, `ui/`).
- [ ] Commit `.gitattributes` and `.gitignore` first, then make the initial project commit and push to `origin main`.

## 2. Automated Tag Exports (GitHub Actions)
- [ ] In Godot under **Project > Export**, add export presets named `Windows Desktop` and `Linux`, then commit `export_presets.cfg`.
- [ ] Add `.github/workflows/release-exports.yml` with `GODOT_VERSION` and the `barichello/godot-ci` container tag matched to your installed Godot version (from **Help > About**, switching to the `mono-` image and `.mono` template path if using C#/.NET).
- [ ] On GitHub, open **Settings > Actions > General > Workflow permissions**, enable **Read and write permissions**, and save.
- [ ] Push a `v`-prefixed tag (such as `v0.1.0`) to verify that zipped Windows and Linux builds publish to a GitHub Release.

## 3. Playable Movement Prototype
- [ ] Add Input Map actions under **Project > Project Settings > Input Map**: `move_forward`, `move_back`, `move_left`, `move_right`, `jump`, `toggle_flight`, `toggle_hover`, `ascend`, and `descend`.
- [ ] Build `javelin.tscn` with a `CharacterBody3D` root, `CollisionShape3D` (`CapsuleShape3D`), placeholder `MeshInstance3D`, and `CameraPivot` -> `SpringArm3D` -> `Camera3D`.
- [ ] Attach `javelin_controller.gd` handling `GROUND`, `FLIGHT`, and `HOVER` states, zero fall damage, and thruster heat overheat/cooldown rules.
- [ ] Drop `javelin.tscn` into a test scene with a flat `StaticBody3D` floor, a `DirectionalLight3D`, and an `Area3D` water volume wired to `in_cooling_water`, then test with `F5`.
- [ ] Add a minimal HUD showing the thruster heat bar, overheat state, and current movement mode.

## 4. Core Combat and RPG Systems
- [ ] Implement damage types (**Impact/Kinetic**, **Acid**, **Fire**, **Ice**, **Lightning**), anti-health tags (**Shield Breaker**, **Armor Buster**), and **Impact** vs. **Blast** delivery tags against red health, blue shield, and yellow armor bars.
- [ ] Build the **Primer and Detonator** system so detonating a primed target consumes the primer flag and triggers the detonating suit's combo bonus (**Combo Impact**, **Combo Blast**, **Combo Chains**, or **Combo Aura**).
- [ ] Implement the additive inscription bucket feeding into `Base Damage × (1 + Additive Bonuses) × (1 + Critical Bonus) × Defense-Bar Multiplier × Debuff Multiplier`.
- [ ] Prototype loadout slots (**2** weapons, **1** melee weapon, **2** offensive Gear abilities, **1** Support Gear slot, up to **6** Components, and consumable Sigils).
- [ ] Differentiate the four Javelin archetypes (all-rounder, shielded tank, hovering elemental caster, and high-mobility melee specialist) plus enemy weak points and defence bars.
