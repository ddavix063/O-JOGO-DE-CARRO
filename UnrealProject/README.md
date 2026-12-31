# UNDERGROUND — Unreal Engine 5.9 prototype

The Unreal implementation is separate from the existing browser and Unity versions.

## Included modules
- Physics-driven starter car and chase camera.
- Engine torque curve, six-speed automatic gearbox and speed/RPM/gear HUD.
- Deterministic graybox city blockout.
- Persistent player profile, credits, XP, level and reputation.
- Garage vehicle ownership, purchase and selection logic.
- Checkpoint-based race event flow with career rewards.
- Ambient traffic director and moving traffic vehicles.
- Paint color, engine performance and tire-grip upgrades.
- Timed delivery jobs with success/failure and career rewards.
- Dynamic day/night lighting cycle.
- Wanted heat, five wanted levels and police pursuit vehicles.

## Controls
- W/S: accelerate / reverse
- A/D: steer
- Space: brake
- Left Shift: handbrake
- R: reset car

## Setup
Run these scripts from the repository root in order:
1. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1
2. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module2.ps1
3. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module3.ps1
4. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module4.ps1
5. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module5.ps1
6. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module6.ps1
7. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module7.ps1
8. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module8.ps1
9. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Upgrade-UE59-Module9.ps1

Then open UnrealProject/UNDERGROUND.uproject in Unreal Engine 5.9. Let Unreal Build Tool compile the C++ module and press Play.

## Validation status
GitHub Actions validates the generated project descriptor, expected source files and module integration, then uploads the generated project artifact. It does not compile C++ with Unreal Build Tool or run the game in Unreal Editor. A real editor build, vehicle handling test, save/load test, race flow test and packaged Windows build are still required.

This is a playable-foundation prototype, not the finished open-world game. The current car, traffic, police and city use primitive placeholder meshes.
