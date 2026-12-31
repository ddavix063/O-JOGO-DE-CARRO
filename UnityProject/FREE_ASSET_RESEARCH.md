# UNDERGROUND — Free asset and technology research

Research date: 2026-12-31
Target branch: `underground-unity-rebuild`
Project target: Unity 2022.3 LTS / URP; one polished circuit, one player car, stable desktop + touch controls.

This document records candidates, not claims that binary assets or third-party source code have already been imported. Every dependency must be reviewed and tested in the actual Unity project before shipping.

## Selected candidates

### Vehicle physics

1. **TLabVehiclePhysics** — MIT, Unity 2022.3.19f1 + URP; Pacejka tire model and lookup-table approach. Repository: https://github.com/TLabAltoh/TLabVehiclePhysics
   - Strongest simulation-oriented candidate for the current Unity 2022.3 target.
   - Upstream README requires cloning submodules; repository is large (GitHub reports ~427 MB). Do not blindly vendor the whole repository.
   - Next step: inspect submodule contents and isolate the minimum runtime scripts, then compare with the current WheelCollider controller in a dedicated test scene.
2. **ArcadeCarPhysics** — MIT, Unity vehicle simulation; Ackermann steering, suspension, anti-roll/stabilizer forces, downforce and handbrake. Repository: https://github.com/SergeyMakeev/ArcadeCarPhysics
   - Useful reference for stable, fun handling and anti-roll behavior.
   - Upstream author explicitly calls it an experimental attempt, not a final product. Treat as reference/test candidate, not production drop-in.

### Complete Unity racing-game references

1. **Street Racing - Unity Game** — MIT. https://github.com/lucscout/street-racing-unity
   - Complete time-trial learning project; upstream uses free Unity Asset Store Cartoon Car and Low Poly Road Pack assets.
   - Useful for scene/UI/lap-flow reference; its low-poly art direction does not meet the intended realism target.
2. **PolyRace** — MIT project, Unity 2020.3.25f1. https://github.com/vthem/PolyRace
   - Complete source and assets for a futuristic hovercraft racer with procedural terrain generation.
   - Useful for procedural generation and project-structure study; art/gameplay are not a direct fit for a grounded road-racing circuit.

### Free 3D assets

1. **Mint free CC0 race cars** — https://mint.gg/free-3d-models/collection/race-cars
   - Catalog lists 30 CC0 race-car models, typically GLB; selected original models may offer FBX/OBJ/STL/USDZ.
   - Promising for rapid prototype body meshes. Check model quality, pivots, wheel separation, topology, and export format before using.
2. **Mint free CC0 vehicle catalog** — https://mint.gg/free-3d-car-models
   - Catalog advertises 640+ CC0 vehicle models in textured PBR GLB.
   - Strong candidate for vehicle body placeholders/visual prototypes. Confirm exact model's license and source record before shipping.
3. **Kenney assets** — https://kenney.nl/assets
   - Known CC0 asset library; good for props and placeholder content. Prefer higher-detail sources for the hero car.
4. **Race Track & Street Props pack** — https://kkyqr.itch.io/race-track-street-props-low-poly-3d
   - CC0 pack with 166 GLB props, including barriers and track/street objects. Low-poly style; use selectively for distant/background props, not hero assets.

## Integration decisions

- Keep the authored circuit generator and mobile input router as the project's baseline.
- Do not replace the current controller with a third-party physics package until the candidate compiles and passes repeatable tests: straight-line stability, braking, steering response, cornering, handbrake, wheel contact, and touch input.
- TLabVehiclePhysics is the first physics candidate to prototype because its stated Unity/URP version matches the project's target more closely than Unity 6-only alternatives.
- Use CC0 models only after checking whether wheels are separate meshes, applying correct scale/orientation, creating colliders, and optimizing textures/meshes.
- No proprietary Need for Speed, Gran Turismo, Forza, or other commercial-game assets/code are included.
- The procedural art pass and lap/checkpoint HUD are authored project code. No third-party code or binary model from this research list has been copied into the project yet; the hero car remains a placeholder until an individual CC0 model is downloaded and imported.

## Validation gate

A GitHub commit is not proof that the game runs. The scene must be opened in the target Unity Editor, scripts compiled, the circuit generated, and the car driven in Play Mode on both keyboard and touch input. A standalone build must then be tested on the intended device before calling it playable.
