# UNDERGROUND — Unreal Engine 5.9

An open-world driving prototype built in C++ for Unreal Engine 5.9. The project generator creates the source, gameplay modules and a Windows packaging entry point.

## Play loop

Explore a 5×5 city with imported CC0 Brazilian buildings, asphalt roads, intersections and sidewalks. Drive through ambient traffic, take repeatable pickup/drop-off contracts, manage fuel, refuel at the gas station, and use the city workshop for repairs and mechanical upgrades. Day/night lighting and police pursuit are active in the city.

A paved link road connects the city grid to a separate asphalt race circuit beyond the city. The circuit includes barriers, a start/finish stripe, a pit apron, a garage and five AI rivals. The street checkpoint race in the city remains available as well.

The player car has an imported low-poly body, tinted windows, body-kit and wheel-package upgrades, five engine presets, a six-speed automatic transmission, nitro, collision damage and paid repairs.

## Controls

- W / S — accelerate / reverse
- A / D — steer
- Space — brake
- Left Shift — handbrake
- R — reset car
- N — activate rechargeable nitro
- 1 — buy engine upgrade ($2,500) at the city workshop or pit garage
- 2 — buy tire grip upgrade ($2,000) at the city workshop or pit garage
- 3 — cycle engine preset ($8,000) at the city workshop or pit garage
- 4 — purchase the next body kit ($3,500)
- 5 — purchase the next wheel package ($2,800)
- C — cycle paint color
- P — raise wanted heat and trigger police pursuit
- H — repair collision damage ($1,000) at the city workshop or pit garage
- F — refuel at the west-side gas station
- E — accept another randomized delivery contract after completing one
- Delivery — drive into the pickup marker, then follow the marker to the drop-off

## Included systems

- Physics-driven player car with four-wheel raycast spring/damper suspension, wheel-contact telemetry and chase camera
- Five-by-five city grid with CC0 Brazilian houses, shops, gas station, workshop, vegetation, asphalt tiles, intersections and sidewalks
- Ambient traffic following block-based road loops
- Dynamic day/night lighting and police pursuit
- Fuel consumption, low-fuel power reduction and paid refueling
- Repeatable road-based delivery contracts with credits and XP
- City street circuit with five checkpoints and career rewards
- Separate asphalt race venue with barriers, pit apron, garage and five AI rivals
- CC0 player-car body and rival-car meshes, tinted glass, headlights and tail lights
- Three body-kit levels and three wheel packages
- Five paid engine-swap profiles, engine and tire upgrades, paint controls and automatic transmission
- Nitro boost with recharge
- Collision damage and paid repairs
- Career profile, credits, XP, reputation, garage ownership and save/load

## Generate and open the project

Run from the repository root in PowerShell:

1. `powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1`
2. Run `Upgrade-UE59-Module2.ps1` through `Upgrade-UE59-Module26.ps1` in numeric order using the same command pattern.
3. Open `UnrealProject\UNDERGROUND.uproject` in Unreal Engine 5.9 and let Unreal Build Tool compile. On Windows, install Visual Studio 2022 with the C++ desktop workload and a Windows 10/11 SDK.
4. To use the included CC0 city and car models, run `UnrealProject\Import-CC0Assets.bat` after installing Unreal Engine 5.9 at its default path. Otherwise, open the project and use **Tools → Execute Python Script**, selecting `UnrealProject\Import-CC0Assets.py`. Restart the editor after import.
5. After the C++ project compiles successfully, run `UnrealProject\Package-UNDERGROUND-Win64.bat` to build, cook, stage and archive a Win64 Shipping build into `UnrealProject\Builds\Windows`.

## Validation status

GitHub Actions runs the PowerShell generators, checks generated source files and key system integrations, and uploads the generated Unreal project artifact. The runner does **not** have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate driving or produce a verified Windows executable. The CC0 assets are included as source GLBs and must be imported in the Unreal Editor. This is an advanced prototype, not yet a fully compiled or playtested final game; the AI rivals are scripted track-followers and the Unreal C++ build still needs verification in UE 5.9.
