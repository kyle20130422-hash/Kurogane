# KUROGANE — Player Animation Set

This document defines the current protagonist action atlas and routing.

## Atlas
- Source: \`assets/characters/protagonist_idle_walk_atlas.svg\`
- Transparent SVG, 1024×4864, 4 columns × 19 rows, 256×256 per cell.
- 76 authored frame cells using the locked kasa / blank mask / navy kimono / red trim / brown scarf / black hakama / leg wraps / sandals / single katana silhouette.
- Direction is authored facing right and mirrored by the Visual node for left-facing actions.

## Animation rows
| Row | Animation | Playback |
|---:|---|---|
| 0 | idle | Loop |
| 1 | walk | Loop |
| 2 | jump / rise | One-shot |
| 3 | fall | Loop |
| 4 | landing | One-shot |
| 5–7 | horizontal slash combo 1–3 | One-shot |
| 8 | upslash | One-shot |
| 9 | downslash | One-shot |
| 10 | ground dash | One-shot |
| 11 | parry | One-shot |
| 12 | spirit focus / heal | Loop |
| 13 | hurt / knockback | One-shot |
| 14 | death | One-shot |
| 15 | respawn | One-shot |
| 16 | Wind Slash | One-shot |
| 17 | Sky Cleave | One-shot |
| 18 | interact / shrine bow | One-shot |

## Controls and combat
- Horizontal attack: J / left mouse / controller X; retains the three-step combo.
- Upward attack: hold W / Up or the left stick upward while attacking.
- Downward air attack: hold S / Down while airborne and attacking. Uses a downward hitbox and bounces the player upward on contact with an enabled enemy / Boss hurtbox.
- F Wind Slash, G Sky Cleave, Q heal, K parry, Shift ground dash, Space jump, E interact.
- Directional attacks use their own hitbox geometry; sprite animation is not used as a damage detector.

## State routing priority
Death → respawn → dash → hurt → parry → heal → active skill → melee attack → interact → landing → jump/fall → walk/idle.

One-shot animations are keyed to an action sequence token so repeated attacks of the same combo stage restart correctly. The old procedural vector character remains in the scene as a hidden fallback only.

## Status
Prototype animation artwork. Automated build validates SVG import, GDScript parsing, scene startup and Windows export. Human review is still required for animation readability, pivots, clipping and combat feel.
