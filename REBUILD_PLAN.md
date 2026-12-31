# UNDERGROUND — Rebuild track (Unity)

## Product decision
The previous browser prototype is not the release candidate. Keep it available only as a reference; do not describe it as the finished game.

The next playable target is a single-track 3D driving vertical slice in Unity 2022.3.62f1 LTS + URP 14.0.11. It must be tested on the actual target device before release. No native/mobile build or Unity Editor validation is claimed until it has been produced and run.

## First milestone: vehicle feel before scenery

### Implemented in the rebuild branch (not yet Unity-validated)
- Added a procedural stadium circuit mesh with two long straights, two semicircular ends, a MeshCollider and painted edge-line renderers.
- Added an Editor builder that creates a graybox circuit scene, a four-WheelCollider prototype coupe, chase camera and mobile touch controls.
- Added a single input router with positive steering = right / negative = left, plus hold controls for throttle, reverse, brake and handbrake.
- Added a static Editor validator for required scene components and wheel assignments.
- Added Unity UI package dependency for touch controls.
- These files are project-authored. OpenNFS, VDrift and Speed Dreams have been researched but their code has not been copied into the Unity project; OpenNFS is a C++ engine, not a drop-in Unity module.

### Current implementation status
The first scene can be generated from the Unity menu **UNDERGROUND → Build Playable Circuit Prototype**. Then run **UNDERGROUND → Validate Current Circuit Scene**. The Unity Editor has not been run from this remote workspace, so compilation, scene import, Play Mode handling and mobile input remain unverified.
1. Create a minimal Unity test scene with a properly dimensioned four-wheel vehicle, rigidbody, four wheel colliders, colliders and a flat test pad.
2. Add a deterministic input adapter with an explicit contract: positive steer = vehicle turns right; negative steer = vehicle turns left. The on-screen left/right buttons must map to those exact signs. Add a visible steering debug value.
3. Validate forward, reverse, braking, handbrake, steering at low/high speed, suspension travel, rollover recovery and camera behavior.
4. Tune tires and suspension with repeatable tests. Do not hide control defects behind steering assists.
5. Only after the vehicle passes, build the circuit and visual presentation.

## Physics research / candidate
- TLabVehiclePhysics: https://github.com/TLabAltoh/TLabVehiclePhysics
- License: MIT (retain its copyright and license text if any code is copied).
- It implements a Pacejka/LUT tire model and has Unity 2022.3 + URP listed as prerequisites.
- It is a candidate for evaluation, not yet integrated. Its repository uses submodules and project-level assets, so do not add it as a blind UPM dependency or copy it without resolving those dependencies and reviewing the code.
- Existing Underground VehicleController remains a separate baseline until a controlled comparison proves which implementation is better.

## Art / assets
- Existing bundled GLBs are stylized CC0 starter models only. They are not final high-detail art.
- Prefer CC0 assets from Poly Haven / ambientCG for track surfaces and environment materials. Record each exact asset URL, source commit/version and license in ASSET_CREDITS.md.
- Never use ripped Forza, Gran Turismo or Need for Speed assets.
- A visual quality claim requires an in-editor screenshot of the actual Unity scene, not a generated mood image.

## Required release gates
- Unity Editor imports packages without errors.
- C# compilation succeeds.
- A real Unity scene and vehicle prefab exist and load.
- Automated EditMode/PlayMode tests cover steering sign, throttle, braking and reset.
- Manual device test confirms left/right controls are not inverted and driving is enjoyable.
- Capture actual gameplay screenshots/video on the target device.
- Record measured frame rate and input latency on the target device.
- Do not merge a release or call the game complete if any gate is unverified.

## Current limitations
The remote GitHub workspace cannot run the Unity Editor on the user's computer. MCP for Unity also requires a local Unity Editor and local bridge. Until that editor is connected and a real build is run, this branch is engineering work in progress, not a finished playable game.
