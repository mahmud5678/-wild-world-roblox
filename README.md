# WILD WORLD — Roblox Open-World Project

WILD WORLD is being developed as a Roblox experience. The repository contains Roblox Luau source scripts for the world, gameplay, mobile controls and owner-only admin commands.

## Roblox Studio setup

1. Create a new Baseplate experience in Roblox Studio.
2. Put these files as separate **Scripts** inside `ServerScriptService`:
   - `src/WorldBootstrap.server.lua`
   - `src/WorldGameplay.server.lua`
   - `src/WildWorldAdmin.server.lua`
3. Put `src/WildWorldMobileControls.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
4. Press **Play** in Roblox Studio and test each system.

## Owner admin

The owner username configured in `src/WildWorldAdmin.server.lua` is `nadim19686`. Admin commands are checked on the server against the Roblox UserId resolved from that username.

In the in-game chat, the owner can use:
- `/ww help` — show command list
- `/ww day` — set daytime
- `/ww night` — set nighttime
- `/ww rain` — set weather attribute to Rain
- `/ww clear` — set weather attribute to Clear
- `/ww announce message` — send an owner announcement
- `/ww gift username amount` — gift Credits to a player currently in the server
- `/ww credits username amount` — same as gift
- `/ww tournament start 500 Race Cup` — start a tournament with a 500-Credit prize
- `/ww tournament winner username` — award the active tournament prize to the named online player
- `/ww tournament cancel` — cancel the active tournament

## Current prototype systems

- Procedural island terrain, roads, town, village, forest, airport, beach and harbor
- Basic day/night cycle
- Town Guide mission interaction and Credits
- Prototype garage vehicle
- Mobile sprint button and default Roblox mobile movement

## Important limitations

Roblox Studio is officially available for Windows and macOS, not as a native Android app. These scripts have not yet been assembled and playtested in Roblox Studio. NPC, vehicle, weather and admin systems are prototypes; test them in Studio before publishing. The admin weather commands currently set a Workspace attribute; a weather visual system still needs to consume that attribute.
