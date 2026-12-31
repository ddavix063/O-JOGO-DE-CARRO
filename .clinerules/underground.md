# UNDERGROUND — project rules for Cline

You are working on the Unity implementation in `UnityProject/`. The browser game at the repository root is a separate, live project: never replace it, delete it, or change its deployment unless explicitly asked.

## Before editing
- Inspect the full project structure, package manifest, scripts and Unity Console.
- Report compile errors before making broad changes.
- Preserve Unity 2022.3 LTS and URP 14 package versions unless a compatibility issue is demonstrated.
- First create a URP Asset with Universal Renderer under `Assets/Settings`, assign it in Project Settings → Graphics and the active Quality level, and verify the active render pipeline is URP.
- Make small, reviewable changes and explain which files changed.
- Do not claim a scene was tested or a build succeeded unless Unity actually ran it.

## Art direction
UNDERGROUND is an open-world street-driving game with a believable, detailed city and strong vehicle presentation. Do not deliver a final car made from cubes, primitive-only buildings, or generic low-poly assets. Graybox geometry is allowed only in clearly named development/test scenes. Prefer quality licensed PBR assets, realistic road surfaces, decals, lighting, vegetation, props, reflections and convincing vehicle materials.

## Engineering
- Keep systems modular: vehicle physics, camera, input, drivetrain, damage, customization, economy, traffic, pedestrians, police, races, world streaming and save data should not become one giant script.
- Use WheelCollider physics as a first playable baseline; validate suspension, friction, braking, steering and stability in Play Mode before calling it realistic.
- Keep physics in FixedUpdate, visual interpolation in LateUpdate, and avoid per-frame allocations.
- Pool traffic, VFX and repeated props. Use LODs and conservative URP settings.
- Expose tuning values in the Inspector; avoid magic constants where practical.
- Keep keyboard/controller input separable from vehicle physics so mobile or remappable input can be added later.
- Use async/Addressables or controlled streaming for large world chunks; do not load a whole open world at once.
- Add tests for pure logic and run Unity EditMode/PlayMode tests when possible.

## Assets and licenses
- Every imported third-party asset must have its source and exact license recorded in the root `ASSET_CREDITS.md` or a Unity-specific credits file.
- Never assume an asset is free because a README says "free"; inspect its license.
- Do not copy proprietary assets, maps, sounds, vehicles or code from commercial games.
- Do not import existing low-poly game assets into the realism target without explicit approval.

## Performance
- Target scalable quality tiers. Optimize CPU, GPU, memory, draw calls, physics and streaming with profiling evidence.
- The developer machine may be memory-constrained; avoid unnecessary editor extensions and huge texture imports.
- Never commit Unity Library, Temp, Obj, Logs, UserSettings, generated IDE files or local secrets.

## MCP
- Use the Unity MCP bridge only after it reports connected.
- Treat editor actions as changes to the user's local project. Inspect before destructive edits and never delete scenes/assets without approval.
