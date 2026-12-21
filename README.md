# KUROGANE — 黒鉄

A browser-based **2D side-scrolling action-adventure / Metroidvania** set in an original East Asian dark-fantasy world.

The player is a masked wandering samurai who travels through a world caught between gods and demons. A sentient, purely malevolent Chaos has infected both sides. The goal is to cleanse the hosts and remove Chaos, restoring the world's former unstable balance rather than creating a simple peace.

## Play

The current playable prototype is a static Canvas 2D page with no build step or external runtime dependency.

- **GitHub Pages:** Open **Settings → Pages**, choose **Deploy from a branch**, select **main** and **/ (root)**, then save.
- **Local:** Serve the repository folder over HTTP:

  \`\`\`powershell
  py -m http.server 8080
  \`\`\`

  Then open http://localhost:8080 in a modern browser.

## Current prototype

- 2D side-scrolling movement and camera.
- Katana combo, jump, dash, timed parry and spirit-based healing.
- A roaming swordsman and an early multi-pattern boss encounter.
- Procedurally drawn placeholder characters, environment and effects.
- Responsive layout with touch controls.

The prototype is a gameplay placeholder. The world is now being redesigned as a connected Metroidvania map; the final protagonist, bosses and environment art will use original artwork supplied by the project creator.

## Canonical design documents

These documents are the current source of truth for planning. When older chat decisions conflict with these files, update the documents deliberately before changing the game.

| Document | Purpose |
|---|---|
| [DESIGN_BIBLE.md](DESIGN_BIBLE.md) | Project vision, canon, regions and design index |
| [WORLD_ATLAS.md](WORLD_ATLAS.md) | World topology, room IDs, exits, shortcuts and detailed terrain |
| [STORY_AND_FACTIONS.md](STORY_AND_FACTIONS.md) | History, Chaos, gods, demons, humans, protagonist and story |
| [BOSSES_AND_ENCOUNTERS.md](BOSSES_AND_ENCOUNTERS.md) | Boss roster, attacks, difficulty, purification and folklore references |
| [GAMEPLAY_AND_PROGRESSION.md](GAMEPLAY_AND_PROGRESSION.md) | Combat, traversal abilities, map gates, save points and rules |
| [ART_DIRECTION.md](ART_DIRECTION.md) | Protagonist reference, sprite requirements, scene layers and palettes |
| [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) | Production phases and acceptance criteria |

## Art ownership and style

The creator is drawing the protagonist and environment art. The art guide preserves the supplied straw-hat, white-mask, navy-clothing samurai design. Do not replace it with generated or unrelated character art without approval.

The style target is an original hand-drawn Japanese / East Asian dark-fantasy action game. Hollow Knight and Nine Sols are broad genre and atmosphere references only; no existing game's characters, maps, UI or art assets are to be copied.

## Next production step

Build a room-based world-map blockout from WORLD_ATLAS.md, then integrate the creator's first protagonist sprite sheet and complete the Sakuracho vertical slice.
