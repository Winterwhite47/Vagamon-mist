# Vagamon-mist

A cinematic 2D/2.5D endless adventure featuring physics-based movement, procedural landscapes, dynamic weather, adaptive music, and peaceful exploration. Built for Android, iOS, and PC.

## Development (Cloud Agents / Linux)

Prerequisites are installed by the Cloud Agent environment (`bash .cursor/install-godot.sh`): Godot **4.7.2** editor and matching export templates.

| Task | Command |
| --- | --- |
| Open / run in editor | `godot --path .` |
| Headless smoke test | `godot --headless --path . --quit-after 2` |
| Export Linux (PC) build | `godot --headless --export-release "Linux" build/vagamon-mist.x86_64` |
| Run exported binary | `./build/vagamon-mist.x86_64` |

Android and iOS exports need platform SDKs (Android SDK, Xcode) in addition to Godot’s export templates; those are not part of the default Cloud Agent image yet.