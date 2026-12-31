# UNDERGROUND — Unity development track

This is a separate Unity implementation track. The existing browser game at the repository root remains intact.

## Editor target
- Unity 2022.3.62f1 LTS
- Universal Render Pipeline (URP) 14.0.11
- glTFast 6.11.0 for importing GLB/GLTF models
- MCP for Unity 10.4.1 for local Cline ↔ Unity Editor automation

The URP package is included, but the actual URP pipeline asset still needs to be created and assigned in the Editor. Unity Editor compilation, scene generation and device profiling have not yet been verified.

## Current gameplay foundation
- A procedural closed stadium circuit generator with a MeshCollider, kerbs, barriers, floodlights, grandstand, pit complex and a start gantry.
- An Editor command that creates `Assets/Scenes/UNDERGROUND_Circuit.unity`, a four-wheel coupe prototype, WheelCollider suspension, chase camera, mobile controls, ordered checkpoint gates, a 3-lap timer HUD and procedural motorsport dressing.
- A single input router with an explicit sign contract: positive steering = right; negative steering = left. Keyboard input can be disabled independently, avoiding competing input writers.
- Mobile hold controls for left/right, throttle, reverse, brake and handbrake (Unity UI / EventSystem).

## Build the first circuit
1. Open this folder in Unity Hub and wait for Package Manager to resolve.
2. Use **UNDERGROUND → Build Playable Circuit Prototype**.
3. Open `Assets/Scenes/UNDERGROUND_Circuit.unity` if it is not already open.
4. Press Play. On desktop, use WASD/arrow keys, Space for brake and Shift for handbrake. On touch screens, use the on-screen controls.
5. The builder automatically applies the art pass, checkpoint gates and HUD. Run **UNDERGROUND → Validate Current Circuit Scene** and resolve every error.
6. Validate the steering sign before tuning. If right turns left on the target build, stop and fix it rather than adding a compensating inversion.

The generated circuit now includes a full procedural motorsport dressing pass and race timing. The player car is still a procedural placeholder rather than a final licensed high-detail vehicle model. The validator is a static scene check only; it does not prove that Unity compiles, that handling is correct, or that a mobile build runs.
- WheelCollider vehicle controller with configurable drive/steering axles, handbrake, anti-roll and visual wheel synchronization.
- Direction-change braking: pressing the opposite direction slows the car before engaging reverse/forward drive, avoiding simultaneous brake and reverse torque.
- Speed-sensitive steering, configurable reverse torque, rolling resistance and a speed limiter.
- Collision-aware chase camera with sphere-cast obstruction avoidance and speed-based field of view.
- Day/night cycle controller and Editor command for a physics-only graybox sandbox.
- glTFast configured for licensed GLB/GLTF imports.

## Open the project
Open this `UnityProject` folder from Unity Hub. Let Package Manager resolve dependencies. First import may take a while.

## Connect Cline to Unity
1. Open the project in Unity and wait for packages to resolve.
2. Open **Window → MCP for Unity** and complete Auto-Setup.
3. Start Bridge if stopped.
4. Configure Cline as a detected MCP client.
5. Confirm the bridge reports connected before issuing Editor actions.

The MCP server is local to the computer running Unity. ChatGPT on a separate mobile session does not automatically control that computer.

## First Editor validation
1. Inspect Console and Package Manager errors after the automatic scene build.
2. Create and assign a URP Asset with Universal Renderer under `Assets/Settings` if the project has no active render pipeline asset.
3. Run **UNDERGROUND → Validate Current Circuit Scene** and resolve all errors.
4. Enter Play Mode and cross the start line, then checkpoints 1, 2 and 3 in order. Confirm the lap timer advances only after a valid lap.
5. Validate acceleration, reverse, steering direction, braking, handbrake, suspension, camera obstruction and FOV.
6. Test mobile hold controls on a touch device and profile CPU/GPU before making a release build.
7. Record actual Editor and device results; do not infer success from a Git commit.

## Art and asset policy
The game target is a detailed, believable single-circuit racing experience. The existing CC0 low-poly asset packs are starter content only, not final high-fidelity art. Final cars, roads, buildings, vegetation, decals, audio and animations need appropriate licensed assets and documented sources in `ASSET_CREDITS.md`. Never copy proprietary content from Gran Turismo, Forza or Need for Speed.

## Performance policy
Use scalable URP quality tiers, LODs, texture compression, baked lighting for static environments, occlusion culling where useful, pooled traffic and world-chunk streaming. Profile CPU, GPU, memory and draw calls on actual target hardware before setting final budgets.

## Important
This repository now contains an improved code foundation, not a verified playable Unity build. The Editor, input mapping, scene and vehicle prefab still require local Unity validation.


## Visual foundation and starter model intake

After the project opens and URP is assigned:
- Run **UNDERGROUND → Build Visual Foundation** to create linear-color, HDR camera, soft-shadow, global ACES grading/bloom/vignette defaults and automotive/road material presets.
- Run **UNDERGROUND → Import Repository Starter Models** to copy the repository's existing GLB car and town models into `Assets/Art`. Use glTFast's importer to turn them into Unity assets and prefabs.
- These are only stylized starter assets from the browser prototype. They are not represented as Gran Turismo-level models. The final visual target requires original/licensed high-detail cars, interiors, scanned environment materials, LODs and a curated city scene.
- Optional high-quality surface libraries: [Poly Haven](https://polyhaven.com/) and [ambientCG](https://ambientcg.com/) publish CC0 assets; retain the exact asset names and source links in `ASSET_CREDITS.md`.
