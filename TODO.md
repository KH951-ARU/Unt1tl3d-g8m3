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
- [x] Implement damage types (**Impact/Kinetic**, **Acid**, **Fire**, **Ice**, **Lightning**), anti-health tags (**Shield Breaker**, **Armor Buster**), and **Impact** vs. **Blast** delivery tags against red health, blue shield, and yellow armor bars.
- [x] Build the **Primer and Detonator** system so detonating a primed target consumes the primer flag and triggers the detonating suit's combo bonus (**Combo Impact**, **Combo Blast**, **Combo Chains**, or **Combo Aura**).
- [x] Implement the additive inscription bucket feeding into `Base Damage × (1 + Additive Bonuses) × (1 + Critical Bonus) × Defense-Bar Multiplier × Debuff Multiplier`.
- [x] Prototype loadout slots (**2** weapons, **1** melee weapon, **2** offensive Gear abilities, **1** Support Gear slot, up to **6** Components, and consumable Sigils).
- [x] Differentiate the four Javelin archetypes (all-rounder, shielded tank, hovering elemental caster, and high-mobility melee specialist) plus enemy weak points and defence bars.

## 5. Enemy AI & Combat Encounters
- [ ] Create `enemy_base.tscn` with a `CharacterBody3D`, `NavigationAgent3D`, and a `HealthComponent` supporting red health, blue shield, and yellow armor bars.
- [ ] Add weak-point `Area3D` hitboxes with a critical multiplier and wire `enemy_base.gd` into the Primer/Detonator status receiver.
- [ ] Bake a `NavigationRegion3D` in the test arena and verify pathing around obstacles and ledges.
- [ ] Implement **Close-Range Rusher** AI (`IDLE` → `CHASE` → `MELEE_TELEGRAPH` → `STRIKE`) that pressures hovering/grounded players.
- [ ] Implement **Ranged Rifleman** AI with cover-seeking behavior, burst fire, and reload windows.
- [ ] Implement **Shielded Sniper / Elemental Caster** AI with a regenerating blue shield bar, laser sight telegraph, and elemental primer attacks.
- [ ] Implement **Heavy Armored Enforcer** AI with a yellow armor bar, rear weak-point pack, and area-denial slam/mortar attacks.
- [ ] Build `encounter_zone.gd` (`Area3D`) to trigger wave spawns, spawn-portal telegraphs, and an `encounter_cleared` signal when all enemies die.
- [ ] Create physical loot pickups (`health_orb.tscn`, `ammo_drop.tscn`, and rarity-colored gear engrams) with magnetic pull radius on enemy death.

## 6. Flight, Traversal & Camera Feel
- [ ] Add dynamic FOV widening and camera lag/banking during high-speed flight and sharp turns.
- [ ] Implement mid-air quick-dodge / barrel-roll impulse with brief invulnerability frames and heat cost.
- [ ] Add directional melee slam / ground-pound transitions when triggering melee from `FLIGHT` or `HOVER`.
- [ ] Tune collision slide-off angles so brushing canyon walls in flight deflects smoothly instead of halting momentum.

## 7. World, Traversal & Mission Loop
- [ ] Block out `bastion_test_zone.tscn` using CSG/modular terrain with vertical canyon cliffs, flight tunnels, and elevated sniper perches.
- [ ] Add `Area3D` waterfall columns and cooling pools wired to `in_cooling_water` / instant thruster heat reset.
- [ ] Add hazard volumes (`thermal_vent.tscn` for heat spikes and `lightning_pocket.tscn` for shock buildup/forced grounding).
- [ ] Build the **Forge / Loadout Menu** (`forge_ui.tscn`) allowing players to select their Javelin archetype and equip weapons, melee, Gear, Support, Components, and Sigils.
- [ ] Display live calculated stats in the Forge (total armor, shield capacity, combo type, and summed inscription bonuses).
- [ ] Create a minimal **Fort Hub** launch screen (`fort_hub.tscn`) with triggers to open the Forge or launch an Expedition.
- [ ] Build `expedition_manager.gd` to handle mission states (`IN_PROGRESS`, `EVENT_COMPLETE`, `EXPEDITION_END`) and track collected engrams.
- [ ] Place **3** chained world events in `bastion_test_zone.tscn` (e.g., Echo collection, Shaper relic defense, and a mini-boss fight).
- [ ] Build the **End-of-Expedition Summary Screen** revealing decoded loot rarities, rolled inscriptions, and XP gained.

## 8. Save Data, Inventory & Progression
- [ ] Design `SaveGameData` (`Resource`) storing unlocked Javelins, pilot level, crafting materials, inventory items, and saved loadout presets per archetype.
- [ ] Implement `SaveManager` autoload to serialize/deserialize `user://save_data.tres` safely with backup rotation.
- [ ] Build a procedural loot/inscription generator rolling **1–4** random inscriptions based on item rarity (**Common** through **Masterwork/Legendary**).
- [ ] Add an inventory management & salvage screen in the Forge to dismantle unwanted gear into crafting materials and craft Sigils.

## 9. Audio, VFX & Game Feel
- [ ] Add `GPUParticles3D` thruster jet trails, sonic-boom flight entry burst, hover heat shimmer, and water-skim spray particles to `javelin.tscn`.
- [ ] Create world-space status icons/auras above primed enemies (**Fire**, **Ice**, **Acid**, **Lightning**) and distinct **Combo Detonation** burst VFX.
- [ ] Build a pooled floating damage-number spawner color-coded by defense bar (red, blue, yellow) with bold crit/weak-point styling.
- [ ] Add directional off-screen threat indicators and a shield-break screen flash + warning chime.
- [ ] Hook up dynamic thruster jet pitch/loop audio (`AudioStreamPlayer3D`), weapon fire/reload SFX, and adaptive combat vs. free-flight music stems.

## 10. HUD, Settings & Accessibility Polish
- [ ] Expand the combat HUD with Gear cooldown radials, Support Gear charge, Ultimate meter, active Sigil icons, and a compass/waypoint marker.
- [ ] Build a Pause / Settings menu (`settings_menu.tscn`) with mouse/flight sensitivity sliders, invert-Y toggle, FOV slider, and audio bus volume controls.
- [ ] Add keybind rebinding support saved to `user://settings.cfg`.
- [ ] Add colorblind-safe defense bar presets and optional target lock-on / aim-assist toggle for controller play.

## 11. Difficulty Tiers & Replayability
- [ ] Define difficulty presets (**Easy**, **Normal**, **Hard**, **Grandmaster 1–3**) scaling enemy HP/damage multipliers and higher-rarity loot drop weights.
- [ ] Add daily/weekly **Combat Contracts** (`contract_board.gd`) generating randomized objective chains (e.g., combo detonations, elite kills, world events) for bonus crafting materials.

## 12. Stronghold & Vertical Slice Release (`v0.2.0`)
- [ ] Build one structured **Stronghold** dungeon (`tyrant_mine_slice.tscn`) combining two traversal/combat arenas with a multi-phase boss encounter.
- [ ] Run a collision and flight-path audit across all scenes to eliminate geometry snags and out-of-bounds holes.
- [ ] Profile frame times and particle/AI draw calls during peak encounter waves to lock steady 60 FPS.
- [ ] Tune thruster heat capacity, cooldown rates, enemy TTK, and combo multipliers across all four Javelin archetypes.
- [ ] Tag `v0.2.0` and verify the GitHub Actions workflow publishes playable Windows and Linux vertical-slice builds.


