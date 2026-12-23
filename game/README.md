# KUROGANE — Godot Production Project

Native production project for the planned Steam release.

- Engine: Godot 4.8 Standard.
- Language: GDScript (not .NET).
- First target: Windows x64.
- Main scene: `scenes/main.tscn`.
- Display target: 1920×1080, 16:9.
- Export preset: Windows Desktop.
- Automated build: `.github/workflows/godot-windows-build.yml`.

## Current playable route

The main scene now launches the first three Sakuracho rooms:

- **SK-01 枯橋入口** — starting area and Chaos Ronin training encounter.
- **SK-02 櫻石坡** — short platforming section.
- **SK-03 南町門** — first rest shrine and persistent checkpoint.

The rooms are procedural prototype blockouts with separate collision geometry, not final art. The previous combat / Boss test arena is preserved at `scenes/testing/combat_test_arena.tscn`.

See [SAKURACHO_ROUTE_GUIDE.md](SAKURACHO_ROUTE_GUIDE.md) for route controls and save tests. See [TEST_ARENA_GUIDE.md](TEST_ARENA_GUIDE.md) for the separate combat test scene. The combat architecture is documented in [COMBAT_AND_SKILLS.md](COMBAT_AND_SKILLS.md).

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

Boss selection (1/2/3) and encounter reset (R) are available only in the preserved `scenes/testing/combat_test_arena.tscn` debug scene.

## Combat and skills

- Player sword attacks, ordinary enemy attacks and Boss attacks use separate Area2D hitboxes and hurtboxes.
- Each active hitbox records the hurtboxes it has already struck, preventing repeated damage from one swing.
- Chaos Ronin is the first ordinary enemy prototype: patrol, detection, approach, telegraph, slash, recovery, hit-stun and defeat.
- Two active techniques are enabled for testing: Wind Slash and Sky Cleave. Each consumes one spirit charge and has its own cooldown.
- Successful sword hits and parries restore spirit. Healing also consumes one spirit charge and restores one heart after its cast time.
- The skill component supports unlockable techniques and two equip slots. Unlocked and equipped IDs are saved when changed; the player-facing skill selection menu remains future work.

## Player health

The player starts with five discrete heart masks. Standard attacks remove one heart; heavy Boss attacks can remove two. Resting at the shrine restores hearts and spirit.

## Protagonist sprite prototype

- `assets/characters/protagonist_idle_walk_atlas.svg` is a transparent 4×5 atlas: idle, walk, jump/rise, fall and landing each occupy one four-frame row.
- The player visual router uses the atlas for grounded movement and airborne movement/landing. Combat, parry, dash, hurt and healing retain the existing procedural placeholder until their sprite sets are ready.
- This is the first vector-authored animation prototype, not final approved production art.

## Temporary art notice

The player, Chaos Ronin, Bosses, shrine and environment currently use code-drawn vector placeholders. They are not final art, sprite sheets or animation frames. No generated image assets have been added in this milestone.

## Validation status

Code is committed to GitHub; automated Godot 4.8 import, main-scene smoke test and Windows export must pass before this milestone is called build-verified. A successful automated build is not a substitute for human visual and gameplay review.

The creator does not need to learn GDScript or manually create nodes. Development agents handle scenes, scripts, configuration, asset integration and builds. The root-level `index.html` is a separate browser prototype and is not the final Steam product.
