# UNDERGROUND — Unreal Engine 5.9

An open-world driving prototype built in C++ for Unreal Engine 5.9. The project generator creates the source, gameplay modules and a Windows packaging entry point.

## Play loop

Explore a 5×5 city with imported CC0 Brazilian buildings, asphalt roads, intersections and sidewalks. Drive through ambient traffic, take repeatable pickup/drop-off contracts, manage fuel, refuel at the gas station, and use the city workshop for repairs and mechanical upgrades. Day/night lighting and police pursuit are active in the city.

A paved link road connects the city grid to a separate asphalt race circuit beyond the city. The circuit includes barriers, a start/finish stripe, a pit apron, a garage and five AI rivals. The street checkpoint race in the city remains available as well.

The player car has an imported low-poly body, tinted windows, body-kit and wheel-package upgrades, five engine presets, a six-speed automatic transmission, nitro, collision damage and paid repairs. Three additional vehicle models can be purchased, switched and resold at the workshop.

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
- B — buy the next vehicle at the city workshop or circuit pit garage
- M — switch between owned vehicles at the city workshop or circuit pit garage
- V — sell the selected non-starter vehicle at the city workshop or circuit pit garage
- Gamepad — right trigger accelerate, left trigger reverse, left stick steer, right shoulder brake, B handbrake, Y nitro, Menu reset

Dealership catalog: Electric Coupe — $18,000; Taxi Sport — $22,000; Utility Truck — $28,000. Resale returns 70% of the purchase price.
- Delivery — drive into the pickup marker, then follow the marker to the drop-off
- Street race — follow the city race checkpoint markers; it is legal during daytime and becomes an illegal high-reward event at night
- Circuit race — drive to the separate circuit and follow its five checkpoints; the dedicated track event remains legal

## Included systems

- Physics-driven player car with mass-aware four-wheel raycast spring/damper suspension, wheel-contact telemetry and chase camera
- Five-by-five city grid with CC0 Brazilian houses, shops, gas station, workshop, vegetation, asphalt tiles, intersections and sidewalks
- Diverse ambient traffic (cars, electric cars, taxis, ambulance, trucks, buses and service vehicles) following block-based road loops
- Dynamic day/night lighting and police pursuit
- Fuel consumption, low-fuel power reduction and paid refueling
- Repeatable road-based delivery contracts with credits and XP
- City street circuit with five checkpoints and career rewards
- Separate asphalt race venue with barriers, pit apron, garage, five AI rivals and its own five-checkpoint race event
- CC0 player-car body and rival-car meshes, tinted glass, headlights and tail lights
- Three purchasable vehicle models with persistent ownership, switching and resale
- Three body-kit levels and three wheel packages
- Five paid engine-swap profiles, engine and tire upgrades, paint controls and automatic transmission
- Nitro boost with recharge
- XInput-compatible gamepad driving controls
- Collision damage and paid repairs
- Career profile, credits, XP, reputation, garage ownership and save/load

## Generate and open the project

From the repository root in PowerShell, run one command:

```powershell
powershell -ExecutionPolicy Bypass -File .\UnrealProject\Build-UNDERGROUND-Project.ps1
```

The generator runs Setup and all 30 gameplay modules in order, downloads the CC0 source assets and prepares the Unreal project. Then:

1. Open `UnrealProject\UNDERGROUND.uproject` in Unreal Engine 5.9.
2. On Windows, use Visual Studio 2022 with the C++ desktop workload and a Windows 10/11 SDK. Let Unreal Build Tool compile the project.
3. Import the CC0 city and car models by running `UnrealProject\Import-CC0Assets.bat`. If Unreal is installed outside its default path, open the project and use **Tools → Execute Python Script**, selecting `UnrealProject\Import-CC0Assets.py`. Restart the editor after import.
4. After the C++ project compiles successfully, run `UnrealProject\Package-UNDERGROUND-Win64.bat` to build, cook, stage and archive a Win64 Shipping build into `UnrealProject\Builds\Windows`.

## Validation status

GitHub Actions runs the PowerShell generators, checks generated source files and key system integrations, and uploads the generated Unreal project artifact. The runner does **not** have Unreal Engine 5.9 installed, so it cannot run Unreal Build Tool, launch the Editor, simulate driving or produce a verified Windows executable. The CC0 assets are included as source GLBs and must be imported in the Unreal Editor. This is an advanced prototype, not yet a fully compiled or playtested final game; the AI rivals are scripted track-followers and the Unreal C++ build still needs verification in UE 5.9.
