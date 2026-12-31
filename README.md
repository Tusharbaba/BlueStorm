# BlueStorm — Crowd Battle

An original mobile-first 3D crowd battle prototype in the lane-runner / army-multiplier genre. It uses original procedural commando characters rather than copied Mini Militia assets.

## Current prototype features
- Godot 4 project configured for the Mobile renderer
- Elevated drone-style camera
- Procedural blue and red cartoon commandos with helmet, visor, backpack and blaster silhouettes
- Three-lane movement using touch swipes or on-screen buttons
- Multiplier gates and crowd growth
- Final battle phase with visible colored projectiles
- Projectile hits remove individual soldiers; remaining army counts determine the result
- Rain particles, volumetric fog, glow/bloom and wet-look ground material
- No paid assets or external dependencies

## Run on desktop
1. Install Godot 4.3 or newer.
2. Import this folder using the Godot Project Manager.
3. Open `scenes/main.tscn` and press F6, or press F5 to run the project.

## Export to Android
1. Install the matching Godot export templates.
2. Install Android Studio / Android SDK and a compatible JDK.
3. In Godot Editor Settings, configure the Android SDK paths.
4. Add an Android preset in Project > Export.
5. Export an APK and test on a physical Android device.

## Current limitations
This remains an early development prototype and has not yet been run or tested on an Android device. Combat now uses visible projectile nodes and hit-based soldier removal, but it is still a simple prototype rather than a complete tactical combat system. Placeholder procedural models, animation, audio, menus, level progression, performance tuning and device QA remain future milestones. An APK has not been built.


## CGI direction
See [CGI_ASSET_PIPELINE.md](CGI_ASSET_PIPELINE.md) for the target game design, mobile controls, rigged-character asset source, licensing credit and build milestones. The current browser page is still a prototype; the CGI character and animation integration is not complete.
