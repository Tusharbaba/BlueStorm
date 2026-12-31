# BlueStorm — Crowd Battle

An original mobile-first 3D crowd battle prototype inspired by the broad lane-runner / army-multiplier genre. It uses original procedural commando characters rather than copied Mini Militia assets.

## Prototype features
- Godot 4 project configured for the Mobile renderer
- Drone-style elevated camera
- Blue and red cartoon commando crowds with helmet, visor, backpack and blaster silhouettes
- Three-lane movement using touch swipes or on-screen buttons
- Multiplier gates and crowd growth
- End-of-track army-count victory / defeat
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
This is an early playable prototype, not a finished commercial game. Soldiers are procedural placeholder meshes; combat is currently resolved by army count at the finish rather than full individual shooting / health simulation. Detailed authored environments, animations, audio, optimization, proper reflections and device QA are future milestones. Visual effects and crowd size should be tuned on target Android hardware.
