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
| Jump / unlocked double jump | Space | A |
| Katana combo | J / left mouse | X |
| Directional slash | W + J (up) / S + J in air (down) | Left stick + X |
| Ground dodge / unlocked air dash | Shift | B |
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

## Traversal abilities

- **浮葉步 — Double jump:** found on the elevated platform in SK-02. Press the jump button again while airborne to perform one additional jump. It refreshes on landing.
- **月影步 — Air dash:** found high in SK-03; use the double jump to reach it. Press the dodge button while airborne to dash horizontally. It refreshes on landing and after a successful downward pogo hit.
- Both abilities are saved in the existing skill progression and survive death and game restarts. They use the already-remappable Jump and Dodge actions, so no extra key binding is required.

## Player health

The player starts with five discrete heart masks. Standard attacks remove one heart; heavy Boss attacks can remove two. Resting at the shrine restores hearts and spirit.

## Protagonist sprite prototype

- `assets/characters/protagonist_idle_walk_atlas.svg` is a transparent 4×19 atlas containing 19 four-frame actions: idle, walk, jump, fall, land, three-step katana combo, upslash, downslash, dash, parry, focus heal, hurt, death, respawn, Wind Slash, Sky Cleave and shrine interaction.
- The player visual router sends every currently implemented action through the atlas. The old procedural character visual remains disabled during normal play.
- Directional slash: hold W / Up while attacking for an upslash; hold S / Down while airborne and attacking for a downward strike. A downward hit bounces the player upward (pogo).
- This is a complete first-pass vector animation prototype for the current moveset, not final approved production art. Future traversal upgrades need their own gameplay and animation implementation.

## Temporary art notice

The player, Chaos Ronin, Bosses, shrine and environment currently use code-drawn vector placeholders. They are not final art, sprite sheets or animation frames. No generated image assets have been added in this milestone.

## Validation status

Code is committed to GitHub; automated Godot 4.8 import, main-scene smoke test and Windows export must pass before this milestone is called build-verified. A successful automated build is not a substitute for human visual and gameplay review.

The creator does not need to learn GDScript or manually create nodes. Development agents handle scenes, scripts, configuration, asset integration and builds. The root-level `index.html` is a separate browser prototype and is not the final Steam product.


## 自訂按鍵

遊戲畫面右上角有「按鍵設定」按鈕，可在遊玩時暫停並重新指定移動、跳躍、攻擊、閃避、彈刀、治療、秘技和互動操作。支援鍵盤以及滑鼠左鍵、右鍵、中鍵。重複綁定時，舊操作會自動解除；控制器映射保持不變。設定會保存至 \`user://kurogane_input_bindings.json\`，也可以一鍵恢復預設。


The traversal ability implementations and the two first-route collectible relics are prototypes. Their placement, animation timing and reachability still require human playtesting.
