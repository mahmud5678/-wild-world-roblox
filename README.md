# WILD WORLD — Roblox Open-World Project

WILD WORLD is being developed as a Roblox experience. This repository contains Roblox Luau source scripts.

## Roblox Studio setup

1. Create a Baseplate experience in Roblox Studio.
2. Put these files as separate **Scripts** in `ServerScriptService`:
   - `src/WorldBootstrap.server.lua`
   - `src/WorldExpansion.server.lua`
   - `src/WorldGameplay.server.lua`
   - `src/WildWorldJobs.server.lua`
   - `src/WildWorldAdmin.server.lua`
3. Put these as **LocalScripts** in `StarterPlayer > StarterPlayerScripts`:
   - `src/WildWorldMobileControls.client.lua`
   - `src/WildWorldAdminPanel.client.lua`
   - `src/WildWorldNotifications.client.lua`
   - `src/WildWorldPhone.client.lua`
4. In **Game Settings → Security**, enable **Enable Studio Access to API Services** for Studio data-save testing (use a separate test experience where possible).
5. Test in Roblox Studio before publishing.

## In-game owner admin panel

Owner username: `nadim19686`. In the game, the owner sees an **OWNER** button. Tap it, type a command and press **RUN COMMAND**. The server independently verifies the owner's Roblox UserId before executing any command. The same commands can also be used in chat with `/ww ` before the command.

- `help` — command list
- `day`, `night`, `noon`, `sunset` — change time
- `rain`, `clear` — set weather attribute (visual rain still needs a renderer)
- `announce message` — announce to the server
- `gift username amount` — add Credits to an online player
- `setcredits username amount` — set online player's Credits
- `speed username 30` — set WalkSpeed (16–100)
- `jump username 80` — set JumpPower (25–150)
- `heal username`, `respawn username`
- `freeze username`, `unfreeze username`
- `bring username`, `goto username`
- `kick username reason`
- `tournament start 500 Race Cup`
- `tournament winner username`
- `tournament cancel`

Player Credits are stored with DataStoreService and autosaved every 60 seconds, on leave, and during server shutdown. DataStore access must be enabled for Studio testing; failed data loads stop the player from joining rather than overwrite their saved balance. Tournament winner selection is manual. Admin commands and announcements affect the current server only.

## Prototype systems

- Procedural island terrain, roads, town, village, forest, airport, beach and harbor
- Basic day/night cycle
- Town Guide mission interaction and Credits with DataStore persistence
- Prototype garage vehicle
- Mobile sprint control
- Owner-only in-game admin command panel

## Important limitations

Roblox Studio is officially available for Windows and macOS, not as a native Android app. These scripts have not yet been assembled or playtested in Roblox Studio. NPC, vehicle, weather and admin systems are prototypes; test them in Studio before publishing. The admin weather commands currently set a Workspace attribute; a weather visual system still needs to consume that attribute.


## Native Roblox player avatars

- Add `src/WildWorldAvatarCompatibility.server.lua` as a **Script** in `ServerScriptService`.
- In **Game Settings → Avatar**, choose **Player Choice** for Avatar Type (and Player Choice for animation type if that option is available). This lets Roblox players join with their supported account avatar style.
- Do not add a custom model named `StarterCharacter` under `StarterPlayer`, and do not replace the character's `HumanoidDescription`. Either can override a player's own avatar.
- Roblox's native character loader supplies each player's current avatar, including supported bundles, layered clothing and accessories. The compatibility script marks the character ready after Roblox reports the appearance loaded; it does not clone, save or edit avatar items.


## Jobs, bike delivery and virtual bank

- Add `src/WildWorldJobs.server.lua` as a **Script** in `ServerScriptService`.
- Job boards are placed around the town for Ride Driver (Uber-style in-game ride task), Bike Delivery, Office Assistant, Office Receptionist, Office Accountant, Mall Staff, Mall Cashier, Mall Stock Manager, Food Court Staff, Airport Crew, Airport Ticket Agent, Baggage Handler, Airport Ground Staff and Farm Worker. Start a job at its blue desk and finish it at the green destination marker.
- Bike Delivery spawns a prototype bike at the courier desk. The VehicleSeat input is intended to use Roblox's built-in touch/keyboard vehicle controls; this prototype must be tested and improved in Studio.
- Job rewards are fictional **WILD WORLD Credits**, deposited into the player's in-game Bank balance. Each player receives an in-game account label and persistent bank balance.
- This is not a real bank account, bKash account, Uber service, or real-money payment system. No real payment or financial information is collected.
- Enable Studio API Services for DataStore testing. Bank data uses its own DataStore name, separate from the Credits balance.


## Mobile smartphone, GPS map, job list and ranks

- Add `src/WildWorldPhone.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
- Players can tap the PHONE button to open an in-game smartphone showing their virtual bank balance, job rank, available jobs and a map.
- Selecting any of the 14 listed jobs sets a GPS waypoint to that job desk. After accepting the job at its desk, GPS switches to the destination.
- The phone map shows the island's main road grid and a highlighted route. The route is a simple map-guidance line, not turn-by-turn navigation on every small road.
- Job earnings accumulate in the `JobEarnings` leaderboard stat and determine rank: Newcomer, Worker, Skilled, Professional, Executive, Legend. Each completed job deposits its listed fictional Credits into the player's virtual Bank.
- Ranks and job-earnings totals are currently session stats; bank balance is the persistent saved value. A persistent career profile and richer map rendering are future improvements.
- This is all fictional game currency, not real money, bKash or a real bank.
