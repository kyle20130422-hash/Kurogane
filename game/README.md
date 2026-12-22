# KUROGANE — Godot Production Project

Native production project for the planned Steam release.

- Engine: Godot 4.8 Standard.
- Language: GDScript (not .NET).
- First target: Windows x64.
- Main scene: `scenes/main.tscn`.
- Display target: 1920×1080, 16:9.
- Export preset: Windows Desktop.
- Automated build: `.github/workflows/godot-windows-build.yml`.

## Current development scene

The current main scene is a **development combat test arena**, not a finished story room. It contains the player controller, a rest shrine placeholder and three switchable early Boss encounters.

See [TEST_ARENA_GUIDE.md](TEST_ARENA_GUIDE.md) for controls and test scope.

## Controls

| Action | Keyboard / mouse | Controller |
|---|---|---|
| Move | A/D or arrows | Left stick |
| Jump | Space | A |
| Katana combo | J / left mouse | X |
| Ground dodge | Shift | B |
| Parry | K / right mouse | Y |
| Heal | Q | RB |
| Interact with shrine | E | Start |
| Select Dragon-Lion / Tengu / Hashihime | 1 / 2 / 3 | — |
| Restart encounter | R | — |

## Player health

The player starts with five discrete heart masks, displayed individually rather than as a numeric health bar. Standard Boss attacks remove one heart; heavier moves can remove two. Each successful heal restores one heart and consumes one of the three healing charges.

## Temporary art notice

The player, Bosses, shrine and environment currently use code-drawn vector placeholders. They are not final art, sprite sheets or animation frames. No generated image assets have been added in this milestone. Replace the placeholder visuals with original transparent sprite sheets after the art-generation budget is available; keep gameplay logic independent from visual nodes.

## Validation status

The files are committed to GitHub, but this does **not** mean Godot parsing, in-engine playtesting or Windows export has passed. A contributor must run Godot 4.8 Standard headless import and scene smoke tests, resolve errors, and confirm the Windows artifact before calling this build playable.

## Who needs to open Godot?

The creator does not need to learn GDScript or manually create nodes. Development agents handle scene files, scripts, configuration, asset integration and builds. The creator mainly reviews design direction and tests a packaged Windows build when one is actually available.

The root-level `index.html` is a separate browser prototype and is not the final Steam product.
