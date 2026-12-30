# WILD WORLD — Roblox Starter

A procedural starter prototype for a 3D open-world Roblox experience.

## Included systems
- Island blockout with hills, ocean, town, village, forest, airport, beach and harbor
- Simple road markings, windows, street lamps and day/night lighting cycle
- Town Guide NPC with a basic delivery-mission interaction and Credits reward
- Town garage that spawns a simple prototype car
- Touch-friendly sprint button; Roblox's standard mobile movement controls remain enabled

## Install in Roblox Studio
1. Create a Baseplate experience.
2. Put `src/WorldBootstrap.server.lua` and `src/WorldGameplay.server.lua` as separate Scripts in `ServerScriptService`.
3. Put `src/WildWorldMobileControls.client.lua` as a LocalScript in `StarterPlayer > StarterPlayerScripts`.
4. Press Play and test the map, NPC prompt, garage prompt and sprint button.

## Important limitations
Roblox Studio is not available as a native Android app. These scripts are source files and have not yet been run or playtested in Studio. The car and mission are simple prototypes, not finished production systems. The current NPC is a static placeholder; replace it with a rigged character and proper animation before release.

## Planned improvements
Detailed terrain and buildings, polished vehicles, NPC pathfinding and mission dialogue, weather, multiplayer balancing and performance optimization.
