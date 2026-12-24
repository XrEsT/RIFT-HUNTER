# RIFT HUNTER Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first runnable Android-oriented Godot 4 vertical slice with touch movement, stop-to-attack combat, a damageable enemy, and CI validation.

**Architecture:** Keep the player controller, touch joystick, target selection/attack logic, and enemy health as separate scenes/scripts. The main scene composes these pieces; automated checks validate project import and a small headless gameplay test scene.

**Tech Stack:** Godot 4, GDScript, Godot headless CLI, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-25-rift-hunter-foundation-design.md`

## Global Constraints

- Target platform: Android.
- Orientation: portrait 9:16.
- Engine: Godot 4.
- Language: GDScript.
- Movement uses a virtual joystick.
- Automatic attacks are suspended while moving and enabled when stationary.
- Keep the project runnable after each task; no credentials or signing keys in Git.

## Review Focus

- No enemy in range: player must not throw errors or attack an invalid target.
- Multiple enemies at equal/near distance: target selection must be deterministic and select the nearest valid target.
- Touch released or cancelled: joystick must return to neutral and movement must stop.
- Enemy reaches zero health: it must be removed/disabled exactly once; repeated damage must not cause errors.
- Headless CI: scenes and scripts must validate without requiring a physical Android device.

---

### Task 1: Godot project skeleton and main scene

**Files:**
- Create: `project.godot`
- Create: `scenes/main.tscn`
- Create: `scripts/main.gd`
- Create: `README.md`

**Interfaces:**
- Main scene root is `Main` (Node2D) and is configured as the project main scene.
- `scripts/main.gd` owns only the initial start/play scene flow; gameplay systems remain in their own components.

- [ ] **Step 1: Create the minimal project configuration** with portrait viewport settings, renderer defaults suitable for Android, and `scenes/main.tscn` as the main scene.
- [ ] **Step 2: Add a visible placeholder arena and main scene controller**; avoid importing external assets.
- [ ] **Step 3: Run headless project validation** using `godot --headless --editor --path . --quit`.
- [ ] **Step 4: Run the main scene headlessly** using `godot --headless --path . --quit-after 3`; confirm clean startup and exit.
- [ ] **Step 5: Commit** as `chore: create Godot project foundation`.

### Task 2: Player movement and mobile joystick

**Files:**
- Create: `scenes/player/player.tscn`
- Create: `scripts/player/player_controller.gd`
- Create: `scenes/ui/virtual_joystick.tscn`
- Create: `scripts/ui/virtual_joystick.gd`

**Interfaces:**
- Player exposes `get_move_vector() -> Vector2` and `is_moving() -> bool`.
- Joystick exposes `get_output() -> Vector2`; output is normalized and clamped to unit length.
- Desktop keyboard input is permitted as a development fallback; touch joystick remains the Android control.

- [ ] **Step 1: Add a headless test scene** that verifies joystick output is zero at rest and clamped to length 1 for an over-range input.
- [ ] **Step 2: Run the test** and confirm the expected initial failure because the joystick script/API is not implemented.
- [ ] **Step 3: Implement joystick input handling** in `scripts/ui/virtual_joystick.gd`, including touch release/cancel reset and pointer ownership so unrelated touches do not move the stick.
- [ ] **Step 4: Implement player movement** in `scripts/player/player_controller.gd`; normalize diagonal movement and expose the specified methods.
- [ ] **Step 5: Run the headless test and main-scene smoke test**; manually verify touch behavior on an Android device when available.
- [ ] **Step 6: Commit** as `feat: add player movement and touch joystick`.

### Task 3: Nearest-target automatic attack and enemy health

**Files:**
- Create: `scenes/enemies/basic_enemy.tscn`
- Create: `scripts/enemies/enemy_health.gd`
- Create: `scripts/combat/auto_attack.gd`
- Modify: `scenes/main.tscn`
- Modify: `scripts/player/player_controller.gd`

**Interfaces:**
- Enemy health exposes `take_damage(amount: float) -> void`, `is_alive() -> bool`, and signal `died`.
- Auto-attack exposes `find_nearest_target(candidates: Array[Node2D], origin: Vector2, max_range: float) -> Node2D` and `try_attack() -> void`.
- Player movement state is the single source of truth for whether attacks are permitted.

- [ ] **Step 1: Add headless tests** for no-target behavior, nearest-target selection, max-range rejection, movement suppression, and enemy death at zero health.
- [ ] **Step 2: Run the tests** and confirm they fail before implementation.
- [ ] **Step 3: Implement enemy health** with positive-damage validation and one-shot death signaling.
- [ ] **Step 4: Implement nearest-valid-target selection** with a stable tie-break rule (scene-tree order) and range checking.
- [ ] **Step 5: Connect attack gating to player movement**: while moving, do not acquire/fire; while stationary, acquire the nearest living target and apply a clearly marked placeholder damage value and cooldown.
- [ ] **Step 6: Run all headless gameplay tests** and the main-scene smoke test; verify an enemy can be defeated without runtime errors.
- [ ] **Step 7: Commit** as `feat: add stop-to-attack combat loop`.

### Task 4: GitHub Actions validation and Android build preparation

**Files:**
- Create: `.github/workflows/validate.yml`
- Create: `.github/workflows/android-build.yml`
- Modify: `README.md`

**Interfaces:**
- Validation workflow runs on pushes and pull requests targeting `main` and `develop`.
- Android workflow uses the Godot 4 export template and documented Android SDK/JDK setup; signing secrets are optional for a debug APK and must be read only from GitHub Actions secrets/variables.

- [ ] **Step 1: Add validation workflow** that installs a pinned Godot 4 version, imports the project headlessly, and runs the project's headless test entry point.
- [ ] **Step 2: Add Android export workflow** with explicit checks for required export templates and Android SDK/JDK configuration; do not commit credentials.
- [ ] **Step 3: Document local validation, Android export prerequisites, and required repository configuration** in `README.md`.
- [ ] **Step 4: Inspect workflow YAML and run local headless checks**; verify the workflow fails with an actionable message when export prerequisites are absent.
- [ ] **Step 5: Commit** as `ci: add Godot validation and Android export workflow`.

---

## Completion Gate

The foundation is complete only when the project opens and runs headlessly, the movement/attack rules pass automated tests, an enemy can be defeated, and CI validation is green. Android packaging is complete only after the configured workflow produces an APK artifact; do not report an APK as available before that run succeeds.
