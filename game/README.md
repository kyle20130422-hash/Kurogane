# KUROGANE — Godot Production Project

This is the native production project for the planned Steam release.

- Engine baseline: Godot 4.8 Standard.
- Language: GDScript.
- First target: Windows x64.
- Main scene: \`scenes/main.tscn\`.

## Who needs to open Godot?

The creator does **not** need to install Godot, learn GDScript or open this project in the editor. The assistant handles project files, scripts, scenes, settings, imports and build preparation. The creator only needs to review design decisions and run a packaged Windows test build when one is provided.

The steps below are optional for contributors who specifically want to inspect the project in the editor: download Godot 4.8 Standard (not the .NET edition), import this folder's project file in Godot Project Manager, then run the main scene.

The current scene is only a boot scaffold. It does not yet contain the player, world map or combat systems. The root-level \`index.html\` is a separate browser prototype retained for quick reference.

See \`../TECHNICAL_ARCHITECTURE.md\`, \`../ART_PRODUCTION_PIPELINE.md\` and \`../STEAM_RELEASE_PLAN.md\` before adding production systems.
