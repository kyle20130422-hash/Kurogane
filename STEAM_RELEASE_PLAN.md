# KUROGANE — Steam Release Plan

**Version:** 0.4  
**Final destination:** Steam store release  
**First launch platform:** Windows x64  
**Other platforms:** Linux / Steam Deck and macOS only after device testing and build validation.

## 1. Release definition

The final product is a complete, paid-quality 2D action-adventure / Metroidvania game, not the current browser prototype.

A release candidate must include:
- Complete main story and final Boss encounter.
- Finished region map with no progression soft-locks.
- Finished player and Boss animations.
- Save / load and recovery tested.
- Keyboard and controller support.
- Settings, localization, accessibility options and credits.
- All music, SFX, UI, visual effects and final art.
- A Windows build tested outside the editor and launched through Steam itself.

## 2. Platform and executable format

- First target: Windows 10/11 x64.
- Export from the Godot production project.
- Ship a Windows game folder containing \`Kurogane.exe\`, game data (\`.pck\` or exported resources) and required runtime files.
- The game must launch directly without a separate launcher or required online asset download.
- Do not promise Linux / Steam Deck or macOS support until each platform has its own tested build and launch option.

A Steam game does not need to be one single EXE. A normal executable plus its data package and resource files is the intended layout for this project.

## 3. Steamworks integration

Steamworks features are staged, not a prerequisite for early gameplay development.

### First, make a reliable standalone game
- Launch the exported EXE by double-clicking.
- Save locally and recover from a previous save.
- Support controller input without requiring the Steam client.
- Keep core game systems independent from Steam APIs.

### Then add Steam features
- Steam achievements for story milestones, Boss purification and exploration.
- Steam Cloud for save synchronization.
- Steam Input configuration and appropriate button prompts.
- Overlay-aware pause / focus behaviour.
- Optional rich presence only if it adds value.

Steamworks API integration is not required just to distribute a game on Steam. Steam Auto-Cloud can sync configured save paths without a custom Cloud API implementation. More advanced achievements and Steam Input API features can be added after the production game is stable.

## 4. Store page preparation

Prepare original marketing assets:
- Store capsule artwork in every required Steam size.
- Main library capsule, library hero and library logo.
- At least five clear in-game screenshots showing real gameplay.
- A gameplay trailer that matches the actual release build.
- Short description, full description, feature list and supported languages.
- Accurate system requirements, controller support and content disclosures.
- Credits and third-party attribution.

Do not use concept art as a false screenshot. Marketing screenshots should be captured from the real game build.

## 5. AI content disclosure

Steamworks' Content Survey includes a section for generative AI:
- **Pre-generated:** AI-assisted artwork, sound, narrative or localization created during development and included in the shipped game.
- **Live-generated:** Player-facing content generated while the game runs.

Any AI-generated content that ships in KUROGANE must be disclosed accurately in the Steam Content Survey. Keep an asset provenance record and review every final output for rights, originality, quality and consistency with store materials. KUROGANE does not currently plan to include live-generated content.

## 6. Build, depot and review checklist

Before review:
- Set up the Steam app, packages and Windows depot.
- Upload a complete build to SteamPipe and set it live on the default review branch.
- Confirm the build contains all content required to launch and play offline after installation.
- Install the game using the Steam client and launch it with the green Play button.
- Test a full game session through Steam, not only by opening the EXE directly.
- Check save permissions, display settings, controller prompts, audio devices and exit / relaunch behaviour.
- Complete the Content Survey and all store-page disclosures.
- Make sure all advertised features exist in the submitted build.

Steam's review checklist requires a configured depot and build; the default review build must be available through Steam. Steam's documentation also asks developers to verify the game through the Steam client and complete the relevant content survey.

## 7. Coming Soon and release timing

For a first Steam release, current Steam Direct documentation lists:
- A waiting period after paying the app fee before release.
- A publicly visible Coming Soon page for a minimum period before launch.
- Store-page and build review before release.

The current Steam Direct page states a 21-day waiting period and at least two weeks with a public Coming Soon page. These rules and timing must be checked again when the project is actually ready to publish.

## 8. Version and release channels

- \`main\`: active development.
- \`demo\`: optional public demo branch / build when the vertical slice is complete.
- \`release-candidate\`: tested candidate for Steam review.
- Steam default branch: approved production build.
- Keep a tagged source revision for every uploaded Steam build.

## 9. Milestones

1. **Design and visual development:** Complete world map, story, character look, art pipeline and release architecture.
2. **First production vertical slice:** One complete Sakuracho route, one normal enemy, the Dragon-Lion Boss, save point and a polished player animation set.
3. **Playable world blockout:** All regions connected, traversal gates and shortcuts functioning.
4. **Content complete:** All planned regions, bosses, side stories and endings implemented.
5. **Alpha:** All main content present; focus on progression, bugs and performance.
6. **Beta:** Content locked; balance, controls, accessibility, localization and QA.
7. **Steam release candidate:** Windows package, Steam integration, store assets, survey and review checks complete.
8. **Launch:** Publish only after the real Steam build passes installation, launch, save and playthrough checks.

## 10. Definition of done

The project is not "Steam-ready" merely because an EXE exists. It is ready when the full game installs from Steam, launches from Steam, runs without an editor or development environment, preserves saves, supports its advertised controllers and features, and passes Steam's store / build review.
