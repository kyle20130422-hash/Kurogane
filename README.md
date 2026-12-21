# KUROGANE — 黒鉄

A browser-based 2D action-adventure prototype set in an original, haunted East Asian shrine world. The game combines side-scrolling exploration, katana combos, precision parries, dodging, and boss encounters.

## Play

This is a static browser game with no build step or package installation.

- **GitHub Pages:** Open **Settings → Pages**, choose **Deploy from a branch**, select **main** and **/ (root)**, then save.
- **Local:** Serve the repository folder over HTTP:

  ```powershell
  py -m http.server 8080
  ```

  Then open http://localhost:8080 in a modern browser.

The game is written in Canvas 2D and has no external runtime dependencies.

## Controls

| Input | Action |
|---|---|
| A / D or ← / → | Move |
| Space / W / ↑ | Jump |
| Shift | Dash (uses spirit) |
| J / X / left mouse | Katana combo |
| K / C / right mouse | Timed parry |
| E | Heal (uses spirit) |
| P | Pause / resume |

Touch controls are available on narrow screens.

## Prototype features

- Side-scrolling shrine path with layered parallax scenery, moonlight, torii, lanterns, sakura trees, platforms, and drifting petals.
- Procedurally drawn original samurai, wandering ronin, and masked oni-style shrine warden.
- Three-step katana combo, jump, dash, spirit resource, healing, and precision parry.
- One roaming swordsman encounter and a multi-phase boss duel.
- Boss patterns include frontal slash, forward rush, ground-targeted heavy strike, and an enraged two-hit combo.
- Health and spirit HUD, boss health bar, telegraph warnings, impact particles, hit feedback, and victory / defeat / retry screens.
- Responsive layout with touch buttons.

## Art and asset status

All current characters, backgrounds, effects, and animation are drawn procedurally with Canvas 2D. They are original placeholders for gameplay development, not final hand-painted production art or imported sprite sheets. No assets from Hollow Knight, Nine Sols, or other existing games are included.

## Current scope

This is the first 2D playable prototype. It contains one short traversal section, one roaming enemy, and one boss arena. Future iterations can add hand-drawn sprite sheets, more connected rooms, exploration abilities, weapons, bosses, sound design, and save points.
