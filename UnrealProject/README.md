# UNDERGROUND — Unreal Engine 5.9

A separate Unreal Engine 5.9 C++ prototype. The build scripts generate the project source in a clean checkout.

## Play loop

UNDERGROUND is now focused on closed-circuit racing rather than an open city. The game generates one asphalt circuit with long straights, sweeping bends, barriers and a start/finish stripe. Five AI rivals circulate the same track. Complete the five checkpoint gates to receive credits and XP, then spend the winnings on engine, tire and vehicle upgrades.

The player car is still a prototype vehicle built from engine primitive meshes. The next development focus is to turn its visual parts and mechanical tuning into a proper garage customization loop.

## Controls
- W / S — accelerate / reverse
- A / D — steer
- Space — brake
- Left Shift — handbrake
- R — reset car
- N — activate rechargeable nitro
- 1 — buy engine upgrade ($2,500)
- 2 — buy tire grip upgrade ($2,000)
- 3 — cycle engine preset ($8,000)
- C — cycle paint color
- H — repair collision damage ($1,000)
- 4 — purchase the next body kit ($3,500)
- 5 — purchase the next wheel package ($2,800)

## Included systems
- Physics-driven player car and chase camera
- Closed asphalt circuit with straights, sweeping curves, barriers and start/finish stripe
- Five AI rival cars following the circuit
- Tinted windshield, rear window and side windows
- Three purchasable body-kit levels and three wheel packages (keys 4 and 5 at the pit/workshop area)
- Physical pit apron and garage building at the start/finish area; tuning and repairs are restricted to this pit zone
- Five-checkpoint race flow with career rewards
- Torque curve and six-speed automatic transmission
- Speed, RPM, gear and career HUD
- Garage ownership and vehicle purchase/select APIs
- Engine and tire upgrades, paint controls and engine-swap profiles
- Detailed placeholder car silhouette: hood, deck, bumpers, grille, side skirts, spoiler, mirrors, headlights and tail lights
- Collision damage and paid repairs
- Nitro boost with recharge
- Career profile, credits, XP, reputation and save/load
- Legacy delivery, traffic, city, police and day/night modules remain in the source generator for compatibility, but the current game mode no longer spawns the city or its unrelated systems

## Generate the project
Run from the repository root in PowerShell:
1. `powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1`
2. Run `Upgrade-UE59-Module2.ps1` through `Upgrade-UE59-Module25.ps1` in numeric order using the same command pattern.
3. Open `UnrealProject\UNDERGROUND.uproject` in Unreal Engine 5.9 and let Unreal Build Tool compile.
4. To package a Windows build after the Unreal C++ project compiles successfully, run `UnrealProject\Package-UNDERGROUND-Win64.bat`. It uses Unreal Automation Tool to build, cook, stage and archive a Win64 Development build into `UnrealProject\Build\Win64`.
5. To use the included CC0 city/car models, run `UnrealProject\Import-CC0Assets.bat` after installing Unreal Engine 5.9 at its default path. Otherwise, open the project and use **Tools → Execute Python Script**, selecting `UnrealProject\Import-CC0Assets.py`. Restart the editor after import so the city generator can load the meshes.

## Honest validation status
GitHub Actions runs all PowerShell generators, checks generated source files and key system integration, and uploads the generated project artifact. It does **not** have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate the car or package a Windows executable. The starter player car, police vehicles and checkpoint markers still use primitive placeholder meshes. The city and ambient traffic can use the included CC0 models after the import step. This remains an early prototype: the AI cars are scripted track-followers, the player vehicle uses placeholder meshes, and Unreal compilation and in-editor driving still need verification.
