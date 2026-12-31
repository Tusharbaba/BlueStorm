# BlueStorm — CGI Game Build Plan

## Game target
BlueStorm is a mobile-first 3D crowd-battle game. The intended presentation is a cinematic elevated battlefield with blue and red squads, multiplier gates, forts, a river crossing, helicopters, rain, fog, muzzle flashes, impacts and a final fortress assault.

## Controls
- No on-screen left/right buttons.
- No camera-mode switch.
- One fixed cinematic aerial camera.
- Drag a finger horizontally anywhere on the gameplay screen to steer the blue squad.

## Character asset pipeline
The current procedural box-and-sphere soldiers are placeholders, not final CGI characters. Replace them with rigged GLB characters and real animation clips. A suitable free starting pack is:
- Vinish.Dev Soldiers: https://vinish.dev/free-3d-models/soldiers
- Includes 12 rigged soldier models with Idle, Walk and Run clips.
- CC BY 4.0: keep the creator credit in the game's credits.
- The pack does not include guns; weapon props and firing animations must be added separately.

Credit required by the asset license:
"Infantry Soldier" by vinish.dev (https://vinish.dev/free-3d-models/), CC BY 4.0.

## Development milestones
1. Reliable mobile loading and touch steering; show a useful error message if WebGL or the 3D library cannot load.
2. Import real rigged soldier GLB assets; use instancing/LOD or crowd animation techniques for mobile performance.
3. Animate walking/running and squad movement.
4. Add weapon props, firing, projectiles, hit reactions and defeat animations.
5. Replace placeholder environment with detailed fort, bridge, river, trees, helicopter and weather assets.
6. Add gate multipliers, battle balancing, win/lose states, sound and mobile performance testing.
7. Package an Android build only after the game has been tested on real devices.

## Honest project status
The current GitHub Pages build is an early Three.js prototype. It is not yet a finished CGI game, has not been verified on the user's iPhone, and no APK has been built. A realistic result requires actual GLB assets, animation integration, environment assets and device testing. Do not describe the prototype as complete or tested until those checks pass.
