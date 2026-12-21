# KUROGANE — 黒鉄

A browser-based 3D samurai action game prototype focused on katana combat and boss duels.

## Play

The game is a static website. No build step or package installation is required.

- **GitHub Pages:** In the repository, open **Settings → Pages**. Choose **Deploy from a branch**, then select **main** and **/ (root)**. Save and wait for GitHub Pages to publish the site.
- **Local:** Serve the repository folder over HTTP, for example with Python:

  ```powershell
  py -m http.server 8080
  ```

  Then open http://localhost:8080 in a modern browser.

The page imports Three.js r170 from jsDelivr, so an internet connection is required when the game loads.

## Controls

| Input | Action |
|---|---|
| W / A / S / D | Move |
| Mouse | Rotate the third-person camera |
| Left mouse button | Katana attack (three-hit combo) |
| Hold right mouse button | Guard; a precisely timed guard can parry |
| Space | Dodge with a short invulnerability window |
| Shift | Sprint |
| Esc | Release the mouse pointer; click the game to capture it again |

## Prototype contents

- Procedurally built Japanese shrine courtyard at night, with torii, lanterns, cherry trees and falling petals.
- Third-person player and an armored oni general built from 3D primitives.
- Katana attacks, a three-step combo, stamina, guarding, parrying and dodging.
- Boss telegraph, attack, recovery, stagger and an enrage phase below half health.
- Player and boss health bars, start screen, victory and defeat states.

## Current scope

This is the first playable prototype. Character meshes and animation are procedural placeholders; there is currently one arena and one boss. Imported character models, polished animation, audio, additional attacks and more stages can be added in later iterations.

## Combat and character update

The current prototype also includes a more detailed procedural samurai silhouette with layered lamellar chest and shoulder armor, hanging skirt plates, articulated elbows, and a curved katana blade. Player attacks use a three-part chamber / strike / recovery animation for the three-hit combo, with a visible slash arc, impact sparks, and camera feedback on hits. The boss weapon arm also has an elbow follow-through.

These are still procedural meshes and procedural animation, not imported motion-capture or hand-authored character assets.

## Boss combat update

The Oni General now selects readable attack patterns: a standard frontal slash, a forward rush, a heavy area slam with a ground warning ring, and a two-hit combo in the enraged phase. Each pattern has a distinct telegraph, active window, hit range, and recovery period. A successful timed guard now creates a stronger parry response and briefly staggers the boss. The restart flow also restores the original title screen text.
