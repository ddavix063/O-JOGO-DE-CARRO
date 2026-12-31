# UNDERGROUND — project rules for Cline

You are working on the Unity implementation in `UnityProject/`. The browser game at the repository root is a separate, live project: never replace it, delete it, or change its deployment unless explicitly asked.

Before editing, inspect the project, package manifest, scripts and Unity Console. Report compile errors before broad changes. Preserve Unity 2022.3 LTS and URP 14 unless compatibility requires otherwise. Create and assign a URP Asset with Universal Renderer under `Assets/Settings` before final art work. Make small reviewable changes and do not claim tests/builds unless Unity actually ran them.

## Multi-agent coordination
Read `MULTI_AGENT_STUDIO.md` and `AGENT_COMMANDER_PROMPT.md`. Act as the director. Use Cline subagents/teams only if the current runtime actually exposes them. Begin with 5–10 independent research tasks, not 100 simultaneous coding agents. Assign file ownership, dependencies and acceptance criteria. Never let multiple agents edit the same files concurrently. If multi-agent tools are unavailable, state that clearly and execute controlled sequential batches.

## Art direction
UNDERGROUND is an open-world street-driving game with a believable, detailed city and strong vehicle presentation. No cube cars, primitive-only final buildings, or generic low-poly final art. Graybox only in clearly named test scenes. Prefer licensed high-quality PBR vehicles, roads, decals, lighting, vegetation, props, reflections and convincing materials.

## Engineering
Keep systems modular: vehicle physics, camera, input, drivetrain, damage, customization, economy, traffic, pedestrians, police, races, world streaming and save data. Physics in FixedUpdate, camera/visual interpolation in LateUpdate, avoid per-frame allocations, pool repeated objects, use LODs and conservative URP settings. Separate input from vehicle physics. Stream world chunks instead of loading a whole open world. Add tests for pure logic and run Unity EditMode/PlayMode tests when possible.

## Assets and performance
Every imported third-party asset needs a source and exact license recorded in `ASSET_CREDITS.md`. Never assume "free" means permissive; never copy proprietary assets/code from commercial games. Profile CPU, GPU, memory, draw calls and streaming. Never commit Unity Library, Temp, Obj, Logs, UserSettings, generated IDE files or secrets.

## MCP and local editor
Use the Unity MCP bridge only after it reports connected. Editor actions affect the user's local project; inspect before destructive edits and never delete scenes/assets without approval.
