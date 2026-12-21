# KUROGANE — Godot Production Project

This is the native production project for the planned Steam release.

- Engine baseline: Godot 4.8 Standard.
- Language: GDScript.
- First target: Windows x64.
- Main scene: \`scenes/main.tscn\`.
- Windows export preset: Windows Desktop.
- Automated build: .github/workflows/godot-windows-build.yml.

## Who needs to open Godot?

The creator does **not** need to install Godot, learn GDScript or open this project in the editor. The assistant handles project files, scripts, scenes, settings, imports and build preparation. The creator only needs to review design decisions and run a packaged Windows test build when one is provided.

The steps below are optional for contributors who specifically want to inspect the project in the editor: download Godot 4.8 Standard (not the .NET edition), import this folder's project file in Godot Project Manager, then run the main scene.

The current scene is only a boot scaffold. It does not yet contain the player, world map or combat systems. The root-level \`index.html\` is a separate browser prototype retained for quick reference.

See \`../TECHNICAL_ARCHITECTURE.md\`, \`../ART_PRODUCTION_PIPELINE.md\` and \`../STEAM_RELEASE_PLAN.md\` before adding production systems.


## Automated Windows test builds

When production files under game/ change, GitHub Actions installs the pinned Godot Standard version on a temporary Windows runner, imports and starts the project in headless mode, then exports the Windows Desktop preset. The EXE/PCK output is uploaded as a short-lived workflow artifact.

The creator does not need to connect a local editor, install an export template or set up a build machine. Automated build success confirms that the project imported and exported; visual quality and gameplay still need a real playtest.
