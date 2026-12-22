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

The main scene is a **development combat test arena**, not a finished story room. It contains the player, a test shrine, the Chaos Ronin training enemy and three switchable Boss encounters.

See [TEST_ARENA_GUIDE.md](TEST_ARENA_GUIDE.md) for controls and test cases. The combat architecture is documented in [COMBAT_AND_SKILLS.md](COMBAT_AND_SKILLS.md).

## Controls

| Action | Keyboard / mouse | Controller |
|---|---|---|
| Move | A/D or arrows | Left stick |
| Jump | Space | A |
| Katana combo | J / left mouse | X |
| Ground dodge | Shift | B |
| Parry | K / right mouse | Y |
| Heal | Q | RB |
| Wind Slash | F | LB |
| Sky Cleave | G | Right-stick click |
| Interact with shrine | E | Start |
| Select Dragon-Lion / Tengu / Hashihime | 1 / 2 / 3 | — |
| Restart encounter | R | — |

## Combat and skills

- Player sword attacks, ordinary enemy attacks and Boss attacks use separate Area2D hitboxes and hurtboxes.
- Each active hitbox records the hurtboxes it has already struck, preventing repeated damage from one swing.
- Chaos Ronin is the first ordinary enemy prototype: patrol, detection, approach, telegraph, slash, recovery, hit-stun and defeat.
- Two active techniques are enabled for testing: Wind Slash and Sky Cleave. Each consumes one spirit charge and has its own cooldown.
- Successful sword hits and parries restore spirit. Healing also consumes one spirit charge and restores one heart after its cast time.
- The skill component supports unlockable techniques and two equip slots; progression/save integration and the skill menu remain future work.

## Player health

The player starts with five discrete heart masks. Standard attacks remove one heart; heavy Boss attacks can remove two. Resting at the shrine restores hearts and spirit.

## Temporary art notice

The player, Chaos Ronin, Bosses, shrine and environment currently use code-drawn vector placeholders. They are not final art, sprite sheets or animation frames. No generated image assets have been added in this milestone.

## Validation status

Code is committed to GitHub; automated Godot 4.8 import, main-scene smoke test and Windows export must pass before this milestone is called build-verified. A successful automated build is not a substitute for human visual and gameplay review.

The creator does not need to learn GDScript or manually create nodes. Development agents handle scenes, scripts, configuration, asset integration and builds. The root-level `index.html` is a separate browser prototype and is not the final Steam product.
