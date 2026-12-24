# RIFT HUNTER

2D Action Roguelite / Survival / RPG for Android, built with Godot 4 and GDScript.

## Project direction

- World: The Shattered Realms
- Visual direction: Dark Fantasy
- Target: Android, portrait orientation (9:16)
- Combat: move with a virtual joystick; automatic attacks are suspended while moving and begin when the player stops.
- Core run: arena → waves → experience → choose one of three upgrades → boss → rewards → permanent progression.

## Current foundation

The `develop` branch contains:
- Godot 4 project configuration and a placeholder portrait arena.
- Player movement with a touch joystick and desktop arrow-key fallback.
- One placeholder enemy with health and death state.
- Nearest-target automatic attack while the player is stationary.
- Headless contract tests for joystick output, enemy health and nearest-target selection.

This is an early mechanics prototype, not a finished game. Art, waves, experience, upgrade selection, bosses, persistent progression and save data are not implemented yet.

## Open in Godot

1. Install Godot 4.5.1 (the version pinned in CI).
2. Clone this repository and check out the `develop` branch.
3. In Godot Project Manager, import the folder containing `project.godot`.
4. Run the project with F6/F5 or the editor's Run Project button.

## Local validation

From the repository root:

```bash
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/test_joystick.gd
godot --headless --path . --script res://tests/test_combat.gd
godot --headless --path . --quit-after 3
```

The GitHub Actions validation workflow runs the same import, test and startup checks on pushes and pull requests.

## Android export prerequisites

For local Android export, install the matching Godot 4.5.1 export templates, a supported JDK, and Android SDK command-line/build tools. Configure the Android SDK and Java SDK paths in Godot Editor Settings and install the Android export template matching the exact Godot editor version.

CI packaging must use the same pinned Godot version and matching export templates. Do not commit keystores, passwords, signing credentials, or local SDK paths. Store release signing values in GitHub Actions secrets only when a signed release build is introduced.

## Repository workflow

- `main`: stable branch.
- `develop`: integration branch for active work.
- Keep changes small and verify the project before merging.
