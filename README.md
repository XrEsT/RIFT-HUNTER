# RIFT HUNTER

2D Action Roguelite / Survival / RPG for Android and Web, built with Godot 4 and GDScript. The game logic and scenes remain in Godot; Web builds are exported automatically by Godot (no hand-written HTML/JavaScript game code).

## Project direction

- World: The Shattered Realms
- Visual direction: Dark Fantasy
- Target: Android, portrait orientation (9:16)
- Combat: move with a virtual joystick; automatic attacks are suspended while moving and begin when the player stops.
- Core run: arena → waves → experience → choose one of three random upgrades → boss → rewards → permanent progression.

## Current mechanics prototype

The `develop` branch contains:
- Godot 4.5.1 project configuration and a placeholder portrait arena.
- Player movement with a touch joystick and desktop arrow-key fallback.
- Basic enemies with health, death state and an experience reward.
- Nearest-target automatic attack while the player is stationary.
- Sequential enemy waves. The first wave starts with three enemies; each cleared wave adds one enemy.
- Run experience and level progression. The current thresholds start at 10 XP and increase by 5 XP per level.
- HUD labels for current wave, level and experience.
- Headless contract tests for joystick output, combat, experience progression and wave scaling.

This is an early mechanics prototype, not a finished game. The three-choice upgrade screen, distinct weapons and abilities, boss encounters, persistent progression, save data and final art are not implemented yet.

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
godot --headless --path . --script res://tests/test_progression.gd
godot --headless --path . --script res://tests/test_waves.gd
godot --headless --path . --quit-after 3
```

The GitHub Actions validation workflow runs the same import, test and startup checks on pushes and pull requests.

## Play in a browser (Godot Web)

The project includes a Godot **Web** export preset. The browser build is generated from the same Godot scenes and GDScript as Android; HTML/WebAssembly files are export output, not a separate HTML game implementation.

The `Godot Web build and deploy` workflow exports the project and publishes it to GitHub Pages whenever `develop` is updated. After GitHub Pages is enabled for this repository with **Settings → Pages → Build and deployment → Source: GitHub Actions**, the development build URL is:

`https://xrest.github.io/RIFT-HUNTER/`

If the repository is private and GitHub does not offer Pages for the current plan, make the repository public or use a Pages-capable plan/hosting option. The source repository can remain private only where the GitHub account/organization plan supports Pages for private repositories.

## Android debug APK

An Android export preset and a separate GitHub Actions workflow are included. In GitHub, open **Actions → Android debug build → Run workflow** on the `develop` branch. The workflow installs Java 17, Android SDK packages and the Godot 4.5.1 export templates, then uploads a debug APK as a workflow artifact if export succeeds.

The same workflow can also be started by pushing a version tag matching `v*`. A debug APK is for testing; it is not a signed store release.

For local Android export, install the matching Godot 4.5.1 export templates, OpenJDK 17 and Android SDK command-line/build tools. Configure the Android SDK and Java SDK paths in Godot Editor Settings.

Do not commit keystores, passwords, signing credentials, or local SDK paths. Release signing will be configured separately when store distribution is planned.

## Repository workflow

- `main`: stable branch.
- `develop`: integration branch for active work.
- Keep changes small and verify the project before merging.
