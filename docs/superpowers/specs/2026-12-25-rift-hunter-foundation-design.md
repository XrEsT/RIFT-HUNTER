# RIFT HUNTER — Foundation Design

**Status:** Approved project direction; foundation implementation details prepared for review.
**Engine:** Godot 4
**Language:** GDScript
**Target:** Android, portrait orientation (9:16)
**Genre:** 2D Action Roguelite / Survival / RPG
**Visual direction:** Dark Fantasy

## 1. Product direction

RIFT HUNTER is a mobile 2D action roguelite set in The Shattered Realms: fractured dimensions threatened by ancient rulers. The player controls a hunter who closes rifts, defeats enemies and bosses, and uncovers the cause of the world's collapse.

The game takes inspiration from the readable, immediate combat loop of Archero while establishing its own setting, progression, enemies, weapons and abilities.

## 2. Core combat contract

- The player moves using a virtual joystick.
- While the player is moving, automatic attacks are suspended.
- When the player stops, the character automatically selects the nearest valid enemy and attacks.
- Combat must remain readable on a portrait mobile screen.
- The initial implementation must keep movement and attack selection separate so either can be tested independently.

## 3. Run loop

Arena → enemy waves → experience → choose one of three random upgrades → boss → rewards → permanent progression.

During-run progression uses random upgrades, synergies and weapon evolution. Between runs, the player receives persistent progression. The foundation milestone does not implement the complete progression economy.

## 4. Foundation milestone scope

The first implementation milestone establishes a clean, reproducible Godot project and a minimal playable vertical slice. It includes:
- Godot project configuration for portrait mobile play.
- A main scene and basic start/play flow.
- A player scene with touch joystick movement.
- A placeholder arena and a clear camera setup.
- A minimal enemy target that can be detected by the player.
- Automatic attack behavior that starts only when movement stops.
- Basic validation in CI and an Android export workflow whose required SDK/JDK/export-template configuration is documented.

The foundation is not intended to deliver final art, monetization, online services, full progression, a content pipeline, or a complete campaign.

## 5. Architecture principles

- Use small GDScript components with explicit responsibilities.
- Keep gameplay logic independent from UI presentation where practical.
- Use placeholder shapes and simple effects until mechanics are verified.
- Prefer Godot-native features; avoid unnecessary third-party dependencies.
- Keep the project runnable after each milestone.
- Protect working behavior with focused tests or reproducible manual checks before extending it.

## 6. Repository and delivery

- Repository: `XrEsT/RIFT-HUNTER` (private).
- `main` is the stable branch; `develop` is the integration branch.
- Work should be committed in small, reviewable changes.
- GitHub Actions should validate project import/headless startup on pushes and pull requests.
- Android APK packaging should be automated once the repository's Android export environment is configured. Secrets and signing credentials must never be committed.

## 7. Acceptance criteria for the foundation

1. The project opens in Godot 4 without parse or import errors.
2. The main scene starts and displays a portrait arena.
3. The player can move with touch input; desktop input may be provided for testing.
4. Movement suspends automatic attacks; stopping enables nearest-target automatic attacks.
5. The minimal enemy can receive damage and be defeated.
6. CI reports project validation success for the configured Godot version.
7. Android export prerequisites and any required repository secrets are documented; the workflow must fail clearly rather than silently produce a misleading artifact when prerequisites are missing.

## 8. Non-goals and deferred decisions

Final character designs, weapon catalogue, exact damage/balance values, boss roster, permanent progression economy, save migration, audio, localization, ads, purchases and store release are deferred to later design and implementation milestones.
