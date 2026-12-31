# UNDERGROUND — Unreal Engine 5.9

A separate Unreal Engine 5.9 C++ prototype. The build scripts generate the project source in a clean checkout.

## Play loop
The game starts in a generated city blockout with a physics-driven starter car. A five-checkpoint street circuit starts automatically. Drive through the checkpoint posts in order to finish and receive credits and XP. A delivery contract is also active: drive to the pickup marker, then to the drop-off marker, to earn $1,800 and 220 XP. The HUD displays speed, gear, RPM, race progress and career balance.

## Controls
- W / S — accelerate / reverse
- A / D — steer
- Space — brake
- Left Shift — handbrake
- R — reset car
- 1 — buy engine upgrade ($2,500)
- 2 — buy tire grip upgrade ($2,000)
- 3 — buy and cycle to the next engine preset ($8,000)
- C — cycle paint color
- P — raise wanted heat and trigger police pursuit
- H — repair collision damage for $1,000 at the workshop
- 1/2/3 — buy upgrades or swap engine presets at the workshop
- 3 — swap engine preset for $8,000 (I4, V6, V8, turbo I4 or rotary)
- F — refuel at the gas station near the west side of the city (price depends on how empty the tank is)
- E — accept another randomly generated delivery contract after completing one
- Delivery — drive into the yellow pickup marker, then follow the delivery marker to the drop-off

## Included systems
- Physics-driven car pawn and chase camera
- Torque curve and six-speed automatic transmission
- Speed, RPM and gear HUD
- 5×5 aligned city blocks with CC0 Brazilian houses, shops, gas station, workshop, asphalt roads, intersections, sidewalks and vegetation (after the included Interchange import step)
- Procedural graybox fallback when optional assets are not imported
- Career profile, credits, XP, reputation and save/load
- Garage ownership and vehicle purchase/select APIs
- Five-checkpoint race circuit with automatic rewards
- Ambient traffic vehicles routed through continuous one-way loops, using the CC0 car mesh when imported
- Engine and tire upgrades, paint color controls and five paid engine-swap profiles
- Repeatable randomized pickup-to-drop-off delivery contracts with career rewards and live HUD objective
- Collision damage that reduces engine output, with paid repairs and tuning restricted to the city workshop
- More detailed car silhouette: hood, deck, bumpers, grille, side skirts, spoiler, mirrors, headlights and tail lights
- Automatic headlight and tail-light switching at night
- Timed delivery-job API
- Dynamic day/night lighting
- Wanted heat and police pursuit system with road-level police spawns

## Generate the project
Run from the repository root in PowerShell:
1. `powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1`
2. Run `Upgrade-UE59-Module2.ps1` through `Upgrade-UE59-Module21.ps1` in numeric order using the same command pattern.
3. Open `UnrealProject\UNDERGROUND.uproject` in Unreal Engine 5.9 and let Unreal Build Tool compile.
4. To package a Windows build after the Unreal C++ project compiles successfully, run `UnrealProject\Package-UNDERGROUND-Win64.bat`. It uses Unreal Automation Tool to build, cook, stage and archive a Win64 Development build into `UnrealProject\Build\Win64`.
5. To use the included CC0 city/car models, run `UnrealProject\Import-CC0Assets.bat` after installing Unreal Engine 5.9 at its default path. Otherwise, open the project and use **Tools → Execute Python Script**, selecting `UnrealProject\Import-CC0Assets.py`. Restart the editor after import so the city generator can load the meshes.

## Honest validation status
GitHub Actions runs all PowerShell generators, checks generated source files and key system integration, and uploads the generated project artifact. It does **not** have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate the car or package a Windows executable. The starter player car, police vehicles and checkpoint markers still use primitive placeholder meshes. The city and ambient traffic can use the included CC0 models after the import step. This is a playable-foundation prototype, not a polished final game.
