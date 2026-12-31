# UNDERGROUND — Unreal Engine 5.9 prototype

The Unreal implementation is separate from the existing browser and Unity versions.

The generator creates a C++ UE 5.9 project with:
- A physics-driven placeholder car and chase camera.
- Engine torque curve, six-speed automatic gearbox and speed/RPM/gear HUD.
- A deterministic graybox city blockout.
- Persistent player profile, credits, XP, level and reputation.
- Garage vehicle ownership/purchase/selection logic.
- Checkpoint-based race event flow with career rewards.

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

Then open UnrealProject/UNDERGROUND.uproject in Unreal Engine 5.9. Let Unreal Build Tool compile the C++ module and press Play.

## Validation status
GitHub Actions validates that the generator produces the expected project descriptor and source files and uploads the generated project artifact. It does not compile C++ with Unreal Build Tool or run the game in Unreal Editor. A real editor build, vehicle handling test, save/load test, race flow test and packaged Windows build are still required.

This is a playable-foundation prototype, not the finished open-world game. Placeholder primitive meshes are used for the current car and city.
