# UNDERGROUND — Unreal Engine 5.9

An open-world driving and street-racing prototype built as a separate Unreal Engine 5.9 C++ project.

## Play loop

UNDERGROUND is now a focused closed-circuit racing game, not an open-world city. It generates one asphalt circuit with a long main straight, sweeping bends, safety barriers, road markings, a start/finish stripe and a pit garage. Five AI rivals circulate the same track. Complete the five checkpoints to earn credits and XP, then spend the winnings on performance and visual upgrades.

The player car uses a physics-driven chassis and chase camera. Garage progression includes engine upgrades and swaps, tire grip, paint, body kits, wheel packages, damage repair and nitro. The imported CC0 car model is used when the optional asset import is completed; primitive body parts remain as a fallback.

## Controls
- W / S — accelerate / reverse
- A / D — steer
- Space — brake
- Left Shift — handbrake
- R — reset car
- N — activate rechargeable nitro
- 1 — engine upgrade
- 2 — tire grip upgrade
- 3 — engine swap
- C — cycle paint color
- 4 — purchase next body kit
- 5 — purchase next wheel package
- 6 — buy/select V8 Muscle ($15,000)
- 7 — buy/select Turbo Track ($22,000)
- H — repair collision damage
- Tuning and repairs — use the pit garage beside the start/finish straight

## Included systems
- One closed asphalt circuit with straight, curves, barriers and pit garage
- Five AI rival cars on separate lanes
- Five-checkpoint race with credits and XP rewards
- Physics-driven player car and chase camera
- Engine torque curve and six-speed automatic transmission
- Speed, RPM, gear, nitro and career HUD
- Engine upgrades and five engine swap profiles
- Buy/select V8 Muscle and Turbo Track cars with distinct engine, mass and grip profiles
- Tire grip upgrades, three body-kit levels, three wheel packages and paint customization
- Hood, bumpers, grille, side skirts, spoiler, mirrors, headlights, tail lights and tinted windows
- Collision damage and paid repairs
- Career profile, credits, XP, reputation and save/load

## Generate the project

Run from the repository root in PowerShell:

1. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1
2. Run Upgrade-UE59-Module2.ps1 through Upgrade-UE59-Module26.ps1 in numeric order using the same command pattern.
3. Open UnrealProject\UNDERGROUND.uproject in Unreal Engine 5.9 and let Unreal Build Tool compile.
4. Run UnrealProject\Import-CC0Assets.bat, or use Tools → Execute Python Script and select Import-CC0Assets.py. Restart the Editor after import so the city and traffic constructors can resolve the meshes.
5. After a successful Editor compile and asset import, run UnrealProject\Package-UNDERGROUND-Win64.bat to cook and package the Windows Shipping build. The default output folder is UnrealProject\Builds\Windows. Set UE_5_9_ROOT if Unreal Engine 5.9 is installed outside the default Epic Games folder.

## Honest validation status

GitHub Actions runs all PowerShell generators, checks generated source files and key system integration, and uploads the generated project artifact. It does not have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate the car or package a Windows executable. The city and traffic use CC0 models after the import step; some player-car and AI-rival geometry remains primitive-based. The AI rivals are scripted track-followers, not advanced racing opponents. Unreal compilation and in-editor driving still need verification.
