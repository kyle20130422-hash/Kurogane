# KUROGANE — 黒鉄

An original **2D side-scrolling action-adventure / Metroidvania** set in an East Asian dark-fantasy world. The final product target is a native Windows game distributed on **Steam**.

The player is a masked wandering samurai who travels through a world caught between gods and demons. A sentient, purely malevolent Chaos has infected both sides. The goal is to cleanse the hosts and remove Chaos, restoring the world's former unstable balance rather than creating a simple peace.

## Current builds

### Browser prototype
The root \`index.html\` is a quick Canvas 2D prototype for trying movement and combat ideas.

- **GitHub Pages:** Open **Settings → Pages**, choose **Deploy from a branch**, select **main** and **/ (root)**, then save.
- **Local:** Run \`py -m http.server 8080\` in the repository folder and open http://localhost:8080.

The browser prototype is not the final Steam build.

### Godot production project
The native production project is in \`game/\`.

- Engine baseline: Godot 4.8 Standard (GDScript).
- First release platform: Windows x64.
- Current state: project scaffold / boot scene only; player, exploration, combat and rooms still need to be built.
- **You do not need to install Godot, learn GDScript, or operate the editor.** The assistant handles scene creation, scripting, configuration, asset integration and build preparation.
- Your part is limited to design feedback and, when a Windows test build is provided, launching that game build and reporting what you observe. You do not need to edit project files.
- Open \`game/project.godot\` in Godot 4.8 to inspect the production project.

The eventual Windows release will be a normal game folder containing \`Kurogane.exe\`, game data and required resources. It does not need to be a single-file executable.

A Windows test build is prepared by GitHub Actions using the pinned Godot Standard version. You do not need to install or operate Godot; download and run the build artifact only when gameplay review is requested.

## Visual development

The creator does not need to draw the game. The assistant is responsible for original visual design and asset production, using the supplied protagonist reference as the visual lock.

The first Sakuracho moodboard is stored at [art/concepts/sakuracho-moodboard.webp](art/concepts/sakuracho-moodboard.webp). It is a concept reference, not a finished in-game background or sprite sheet.

![Sakuracho visual concept](art/concepts/sakuracho-moodboard.webp)

All final assets must be original, checked for quality and provenance, and recorded in the art asset register. If AI-generated content is included in the shipped game, it must be accurately disclosed in Steamworks' generative-AI Content Survey.

## Canonical design documents

These documents are the current source of truth. When an older chat decision conflicts with these files, update the documents deliberately before changing the game.

| Document | Purpose |
|---|---|
| [DESIGN_BIBLE.md](DESIGN_BIBLE.md) | Project vision, canon, regions and design index |
| [WORLD_ATLAS.md](WORLD_ATLAS.md) | World topology, room IDs, exits, shortcuts and detailed terrain |
| [STORY_AND_FACTIONS.md](STORY_AND_FACTIONS.md) | History, Chaos, major factions, protagonist and story |
| [MINOR_FACTIONS_AND_CIVILIZATIONS.md](MINOR_FACTIONS_AND_CIVILIZATIONS.md) | Ten local communities, species, guilds and side-story links |
| [BOSSES_AND_ENCOUNTERS.md](BOSSES_AND_ENCOUNTERS.md) | Boss roster, attacks, difficulty, purification and folklore references |
| [GAMEPLAY_AND_PROGRESSION.md](GAMEPLAY_AND_PROGRESSION.md) | Combat, traversal abilities, map gates, save points and rules |
| [ART_DIRECTION.md](ART_DIRECTION.md) | Character design lock, animation and environment art requirements |
| [ART_PRODUCTION_PIPELINE.md](ART_PRODUCTION_PIPELINE.md) | Assistant-led concept, sprite and environment asset process |
| [ART_ASSET_REGISTER.md](ART_ASSET_REGISTER.md) | Asset status, provenance, approval and Steam AI-content tracking |
| [TECHNICAL_ARCHITECTURE.md](TECHNICAL_ARCHITECTURE.md) | Godot architecture, faction state, remote Windows build and Steam integration boundary |
| [STEAM_RELEASE_PLAN.md](STEAM_RELEASE_PLAN.md) | Windows build, Steamworks, content survey, store page and release gates |
| [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) | Production phases and acceptance criteria |

## Art style and ownership

The style target is an original hand-painted Japanese / East Asian dark-fantasy action game. Hollow Knight and Nine Sols are broad genre and atmosphere references only; no existing game's characters, maps, UI or art assets are to be copied.

The supplied protagonist reference remains authoritative: straw hat, expressionless white mask, navy kimono with red trim, torn brown travel scarf, black hakama, leg wraps, sandals, single katana and waist pouch. Do not replace this silhouette with heavy armour or a different weapon.

## Steam release direction

The final release is a complete native Godot game for Steam, beginning with Windows x64. Godot is the development tool, not something the creator is expected to learn or operate. Controller support, persistent saves, Steam Cloud, store artwork, screenshots, trailer, content disclosures, Steam depot packaging and a Steam-client installation/play test are all release requirements. See [STEAM_RELEASE_PLAN.md](STEAM_RELEASE_PLAN.md).

## Next production milestone

Build the first Godot vertical slice in Sakuracho: the final protagonist sprite set, a connected room route, one normal enemy, the Dragon-Lion Boss, a save shrine and a working Windows test export.
