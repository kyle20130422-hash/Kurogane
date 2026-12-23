# KUROGANE — Art Asset Register

This file tracks generated, edited and final art assets. An asset is not production-ready merely because a concept image exists.

## Status meanings

- **Concept only:** mood / composition reference; not loaded by the game.
- **In production:** being refined into a consistent game asset.
- **Approved:** reviewed and accepted for game integration.
- **In build:** included in a tested release candidate.

## Current assets

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| CONCEPT-SAKURACHO-001 | \`art/concepts/sakuracho-moodboard.webp\` | Concept only | Establishes Sakuracho atmosphere, lighting and architecture | AI-generated visual concept; small optimized reference image; not a shipping background or screenshot |

## Protagonist

**Reference source:** Creator-supplied \`主角外觀範例圖.webp\` (in the original project reference upload).

**Locked design:** straw hat, blank white mask, navy kimono with red trim, torn brown scarf, black hakama, leg wraps, sandals, single katana and small waist pouch.

No production Sprite sheet has been approved yet.

## Asset record template

For every new asset, add a row with:
- Stable Asset ID.
- Final repository path.
- Status.
- Intended use and target scene.
- Creation tool / method and date.
- Prompt or short production brief.
- Human editing / cleanup notes.
- Provenance and commercial-use review.
- Whether it ships in the Steam build (yes / no).

## Steam AI-content disclosure

Only assets that are actually shipped in the game need to be included in the Steam generative-AI Content Survey as pre-generated content. If any live-generated player-facing content is introduced in the future, document the safety guardrails and disclose it separately. Never claim concept-only files are shipped content.


## 2026-12-22 — Gameplay placeholders (not shipping art)

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| PROTO-PLAYER-VECTOR-001 | `game/scripts/player/player_visual_placeholder.gd` | Prototype only | Player silhouette for movement / hitbox testing | Drawn procedurally in GDScript; not a sprite sheet, not approved final art, not a shipping asset |
| PROTO-BOSS-VECTOR-001 | `game/scripts/bosses/boss_visual_placeholder.gd` | Prototype only | Distinct temporary silhouettes for Dragon-Lion, Tengu and Hashihime | Drawn procedurally in GDScript; no generated images used; must be replaced by original Boss art |
| PROTO-SAKURACHO-BACKDROP-001 | `game/scripts/world/sakuracho_test_arena_art.gd` | Prototype only | Background composition for the combat test arena | Procedural background shapes only; not a final room background or marketing screenshot |
| PROTO-REST-SHRINE-VECTOR-001 | `game/scripts/world/rest_shrine_placeholder.gd` | Prototype only | Save / respawn point visual test | Procedural vector prop; must be replaced by final shrine art |

No generated sprite sheets, character images, Boss images or audio files were created in this milestone. Keep these records separate from approved and shipped art.


## 2026-12-22 — Combat prototype placeholders

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| PROTO-CHAOS-RONIN-VECTOR-001 | game/scripts/enemies/chaos_ronin_visual.gd | Prototype only | Chaos Ronin training enemy silhouette | Drawn procedurally in GDScript; not final art or sprite animation |

No generated sprite or audio assets were added in this combat-and-skills milestone.


## 2026-12-22 — Sakuracho room blockout placeholders

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| PROTO-SAKURACHO-ROOMS-001 | `game/scripts/world/sakuracho_room.gd` | Prototype only | Procedural background silhouettes and independent collision geometry for SK-01 to SK-03 | GDScript-drawn blockout; not final illustration, not a sprite asset, not a shipping-art approval |

No generated images, sprite sheets, animation frames or audio assets were added in this route milestone.


## 2026-12-23 — Protagonist idle / walk sprite atlas prototype

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| PROTO-PROTAGONIST-IDLE-WALK-001 | `game/assets/characters/protagonist_idle_walk_atlas.svg` | Prototype only | Eight-frame 4×2 atlas for grounded idle and walk loops | Hand-authored vector atlas with transparent background; four idle frames and four walk frames; side-facing right; not approved final illustration or final animation polish |

The player scene now uses this atlas for grounded idle and walking. Attacks, parry, dash, hurt, healing and airborne poses continue to use the procedural fallback until their sprite sets are produced. The atlas follows the locked straw kasa, blank white mask, navy kimono with red trim, torn brown scarf, black hakama, leg wraps, sandals, single sheathed katana and waist pouch design. No ImageGen output was integrated as game art in this milestone.


## 2026-12-23 — Protagonist jump / fall / land sprite atlas extension

| Asset ID | File | Status | Purpose | Notes |
|---|---|---|---|---|
| PROTO-PROTAGONIST-AIR-001 | \`game/assets/characters/protagonist_idle_walk_atlas.svg\` | Prototype only | Four-frame jump/rise, fall and landing animation rows | Extends the existing transparent atlas to 4×5; reuses the locked character design and is routed by grounded transitions and vertical velocity. Not approved final art. |

The air-state extension is hand-authored vector artwork in the same SVG atlas. It does not modify player movement physics or hitbox behavior. Human review of timing, silhouette and landing feel remains required.
