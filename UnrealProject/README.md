# UNDERGROUND — Unreal Engine 5.9

An open-world driving and street-racing prototype built as a separate Unreal Engine 5.9 C++ project.

## Play loop

Explore a generated city with traffic, a gas station, a tuning workshop, delivery jobs and police patrols. Take repeatable delivery contracts, earn credits and XP, improve the car, then head to the separate closed race circuit east of the city to compete against five AI rivals. The city and circuit are connected by a continuous ground area; the circuit is an additional venue, not a replacement for the open world.

Day/night lighting, wanted heat, traffic, fuel consumption, collision damage, nitro and career progression are part of the current prototype.

## Controls
- W / S — accelerate / reverse
- A / D — steer
- Space — brake
- Left Shift — handbrake
- R — reset car
- N — activate rechargeable nitro
- 1 — buy engine upgrade ($2,500) at the city workshop or pit garage
- 2 — buy tire grip upgrade ($2,000) at the city workshop or pit garage
- 3 — swap engine preset ($8,000) at the workshop or pit garage
- 4 — purchase the next body kit ($3,500) at the workshop or pit garage
- 5 — purchase the next wheel package ($2,800) at the workshop or pit garage
- C — cycle paint color
- H — repair collision damage ($1,000) at the workshop or pit garage
- F — refuel at the gas station west of the city
- E — accept another randomized delivery after completing the current contract
- P — raise wanted heat and trigger police attention

## Included systems
- Open city layout with roads, intersections, sidewalks, houses, shops, a gas station, a tuning workshop and vegetation
- Ambient traffic following block-level city road loops
- Dynamic day/night cycle and automatic vehicle lighting
- Police pursuit and wanted-heat system
- Repeatable pickup-to-drop-off delivery contracts with career rewards
- Separate closed asphalt circuit with straights, sweeping curves, barriers, start/finish stripe and five AI rivals
- Physical pit apron and garage building at the circuit
- Physics-driven player car and chase camera
- Torque curve, six-speed automatic transmission and five engine-swap presets (I4, V6, V8, turbo I4 and rotary)
- Engine/tire upgrades, three body-kit levels, three wheel packages and paint controls
- Tinted windshield, rear window and side windows
- Collision damage, engine limp mode, paid repairs and workshop/pit-garage service zones
- Fuel consumption based on speed and throttle, low-fuel limp mode and paid gas-station refueling
- Rechargeable nitro boost
- Speed, RPM, gear, fuel, nitro, race and career HUD
- Career profile, credits, XP, reputation, vehicle ownership and save/load
- CC0 low-poly Brazilian city and vehicle asset import pipeline with graybox fallback

## Generate the project

Run from the repository root in PowerShell:

1. powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1
2. Run Upgrade-UE59-Module2.ps1 through Upgrade-UE59-Module25.ps1 in numeric order using the same command pattern.
3. Open UnrealProject\UNDERGROUND.uproject in Unreal Engine 5.9 and let Unreal Build Tool compile.
4. Run UnrealProject\Import-CC0Assets.bat, or use Tools → Execute Python Script and select Import-CC0Assets.py. Restart the Editor after import so the city and traffic constructors can resolve the meshes.
5. After a successful Editor compile and asset import, run UnrealProject\Package-UNDERGROUND-Win64.bat to cook and package the Windows Shipping build. The default output folder is UnrealProject\Builds\Windows. Set UE_5_9_ROOT if Unreal Engine 5.9 is installed outside the default Epic Games folder.

## Honest validation status

GitHub Actions runs all PowerShell generators, checks generated source files and key system integration, and uploads the generated project artifact. It does not have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate the car or package a Windows executable. The city and traffic use CC0 models after the import step; some player-car and AI-rival geometry remains primitive-based. The AI rivals are scripted track-followers, not advanced racing opponents. Unreal compilation and in-editor driving still need verification.
