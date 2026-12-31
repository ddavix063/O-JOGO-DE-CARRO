# Third-party 3D assets

The following models are bundled with UNDERGROUND and remain under their original CC0 1.0 public-domain dedication. They may be used, modified and redistributed, including commercially. Attribution is optional but appreciated.

- City/town models: Kayque Rotondo, Retro Town Buildings Low Poly 3D — https://github.com/kayquer/retro-town-buildings-low-poly-3d
- Vehicle models: Kayque Rotondo, Rally Cars Low Poly 3D Models — https://github.com/kayquer/rally-cars-low-poly-3d-models
- Race props: Kayque Rotondo, Race Track & Street Props Low Poly 3D — https://github.com/kayquer/race-track-street-props-low-poly-3d
- Additional city buildings, street props and Brazilian vegetation: Kayque Rotondo, Kit Cidade Low Poly — https://github.com/kayquer/kit-cidade-lowpoly (CC0 1.0; downloaded during deployment by `scripts/download-city-kit-assets.mjs`).
- Animated pedestrians and crowd characters: Kayque Rotondo, Low Poly Characters: Rigged & Animated 3D People — https://github.com/kayquer/low-poly-characters-rigged-animated (CC0 1.0; six crowd variants and five named story characters downloaded during deployment).

## Art-direction status

These CC0 packs are a legal starter library for the existing browser build and graybox/world-prototype work. Their low-poly visual style is not approved as the final high-fidelity Unity vehicle or environment art direction. Before a pack is promoted into the final Unity build, record its exact source, license file/commit and any required attribution here. Do not imply that these packs contain licensed real-world automotive brands.

- License reference: CC0 1.0 Universal — https://creativecommons.org/publicdomain/zero/1.0/
- All vehicle brands and models in the referenced pack are fictional.


## Racing-engine and code research

These projects were reviewed as possible technical references. Their code has **not** been copied into the Unity project:

- OpenNFS — https://github.com/OpenNFS/OpenNFS — MIT. C++ reimplementation/research for classic Need for Speed formats and engine systems; requires original game data for those assets. Not a Unity package.
- TLabVehiclePhysics — https://github.com/TLabAltoh/TLabVehiclePhysics — MIT. Candidate Unity physics implementation; integration is pending source/dependency/submodule review.
- VDrift — https://github.com/VDrift/vdrift — GPL-3.0. Vehicle simulation reference; no source copied.
- Speed Dreams — https://github.com/Sparky-OS/speed-dreams-code — GPL-2.0-or-later. Racing simulation/AI reference; no source copied.

The first Unity circuit implementation is project-authored, not copied from those repositories:

- `UnityProject/Assets/Scripts/Vehicle/VehicleInputRouter.cs`
- `UnityProject/Assets/Scripts/Vehicle/VehicleTouchButton.cs`
- `UnityProject/Assets/Scripts/World/ProceduralCircuit.cs`
- `UnityProject/Assets/Editor/UndergroundCircuitBuilder.cs`

Before distributing builds, retain license notices for every incorporated dependency and review GPL compatibility/source obligations before integrating GPL code. Public visibility on GitHub does not mean public domain.
