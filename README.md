# UNDERGROUND — Circuit Mobile

UNDERGROUND is a mobile-first 3D circuit racing game served as a lightweight web app through GitHub Pages.

## Play
- Published game: https://ddavix063.github.io/O-JOGO-DE-CARRO/
- Repository: https://github.com/ddavix063/O-JOGO-DE-CARRO

## Current game
- One closed road course with 420 sampled points and a 17.5 m road width.
- Three-lap race against five AI opponents.
- Third-person chase camera and alternate camera mode.
- Touch steering, accelerator, brake and handbrake controls; keyboard controls are also available.
- Race position, lap counter, speed, gear, timer, minimap and locally saved best lap.
- Mobile-aware rendering limits pixel ratio and disables expensive shadow maps on lower-power devices.

## Controls
- Touch: left/right, accelerator, brake and drift.
- Keyboard: W/A/S/D or arrow keys; Shift for handbrake; C to switch camera; Escape/P to pause.
- Pause/resume and restart are available from the in-game pause menu.

## Development checks
Run the browser gameplay test with Node.js and Playwright installed:

```sh
node tests/mobile-circuit.mjs
```

The automated test boots the 3D game in mobile and desktop Chromium viewports, checks track/opponent initialization, verifies touch acceleration and steering, checks pause/resume, and verifies the three-lap finish flow.

## Technical notes
- Rendering: Three.js 0.180.0 via jsDelivr.
- No account, backend, or paid service is required to play.
- Best lap is stored locally in the browser.
- The current release is a mobile-first browser game, not a native Android/iOS package. It can be opened in a mobile browser; native app-store packaging is a separate future step.
