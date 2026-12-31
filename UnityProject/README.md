# UNDERGROUND — Unity Prototype

This is a separate Unity implementation track. The existing browser game at the repository root remains intact.

## Editor target
- Unity 2022.3.62f1 LTS
- Universal Render Pipeline (URP) 14.0.11 package
- glTFast 6.11.0 for importing GLB/GLTF models in the Editor
- MCP for Unity 10.4.1 for local Cline ↔ Unity Editor automation

The URP package is included, but the actual URP pipeline asset still needs to be created and assigned in the Editor. The Cline setup instructions require doing that before building the final art scene.

## Open the project
Open this `UnityProject` folder from Unity Hub. Let Package Manager resolve the dependencies. The first import may take a while.

## Connect Cline to the Unity Editor
1. Open the project in Unity.
2. Wait for package resolution and the MCP for Unity setup wizard.
3. Open **Window → MCP for Unity**.
4. Complete **Auto-Setup**; install Python 3.10+ and `uv` if the wizard requests them.
5. Click **Start Bridge** if it is stopped.
6. Choose Cline in the detected MCP clients and click **Configure Selected** (or **Configure All Detected Clients**).
7. In Cline, verify that the Unity MCP server is enabled and connected.

The MCP server is local to the computer running Unity. ChatGPT in a separate mobile session does not automatically gain control of that computer; Cline is the local agent that will operate the Editor.

## First task for Cline
Use the instructions in `../.clinerules/underground.md`. Ask Cline to:
1. Inspect the project and report Unity Console/package errors.
2. Create a URP Asset with Universal Renderer, save it under `Assets/Settings`, and assign it in Project Settings → Graphics and the active Quality level.
3. Run **UNDERGROUND → Prepare Development Sandbox**.
4. Create a vehicle test prefab with four correctly configured WheelColliders and a temporary licensed vehicle mesh; do not use primitive cubes as final car art.
5. Enter Play Mode, validate steering/braking/suspension/camera, and report any issues with evidence.

Do not let Cline replace the browser game or commit generated Library/Temp files.

## Current foundation
- WheelCollider-based vehicle controller with configurable axles, steering, torque, braking, handbrake, anti-roll and wheel visual synchronization.
- Smooth chase camera.
- Day/night cycle controller.
- Editor setup command that creates the project folders and a clean development sandbox.
- glTFast configured so licensed GLB assets can be imported as native Unity assets.

## Quality and asset policy
The final target is a grounded, believable street-racing game, not a primitive-cube demo. Use licensed high-quality PBR vehicles, roads, buildings, vegetation, decals, audio and animations. Any asset added must have a recorded source and license in `ASSET_CREDITS.md`. Existing low-poly assets in the browser game are not automatically approved for the realistic Unity art direction.

## Performance policy
Build scalable URP quality tiers. Keep the default tier conservative, use LODs, texture streaming/compression, occlusion culling where it helps, baked lighting for static environments, and pooled traffic/props. Never optimize by simply removing all visual detail.

## Important
This is a prepared project foundation, not a tested playable build yet. Unity Editor compilation, URP activation, scene generation, MCP connection and target-device profiling still require the project to be opened on a computer with Unity installed.
