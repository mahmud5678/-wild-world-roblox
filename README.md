# WILD WORLD — Roblox Open-World Project

WILD WORLD is being developed as a Roblox experience. This repository contains Roblox Luau source scripts.

## Roblox Studio setup

1. Create a Baseplate experience in Roblox Studio.
2. Put these files as separate **Scripts** in `ServerScriptService`:
   - `src/WorldBootstrap.server.lua`
   - `src/WorldExpansion.server.lua`
   - `src/WorldRegionalTowns.server.lua`
   - `src/WildWorldTownDetails.server.lua`
   - `src/WorldGameplay.server.lua`
   - `src/WildWorldJobs.server.lua`
   - `src/WildWorldCareerNPCs.server.lua`
   - `src/WildWorldHomes.server.lua`
   - `src/WildWorldVehicleSystem.server.lua`
   - `src/WildWorldAvatarCompatibility.server.lua`
   - `src/WildWorldAdmin.server.lua`
3. Put these as **LocalScripts** in `StarterPlayer > StarterPlayerScripts`:
   - `src/WildWorldMobileControls.client.lua`
   - `src/WildWorldAdminPanel.client.lua`
   - `src/WildWorldNotifications.client.lua`
   - `src/WildWorldWeather.client.lua`
   - `src/WildWorldPhone.client.lua`
   - `src/WildWorldHomesPhone.client.lua`
   - `src/WildWorldVehicleGarage.client.lua`
4. In **Game Settings → Security**, enable **Enable Studio Access to API Services** for Studio data-save testing (use a separate test experience where possible).
5. Test in Roblox Studio before publishing.

## In-game owner admin panel

Owner username: `nadim19686`. In the game, the owner sees an **OWNER** button. Tap it, type a command and press **RUN COMMAND**. The server independently verifies the owner's Roblox UserId before executing any command. The same commands can also be used in chat with `/ww ` before the command.

- `help` — command list
- `day`, `night`, `noon`, `sunset` — change time
- `rain`, `clear` — set the weather attribute consumed by the local rain-and-fog renderer
- `announce message` — announce to the server
- `gift username amount` — add Credits to an online player
- `setcredits username amount` — set online player's Credits
- `giftbank username amount` — add fictional Bank Credits and save the balance
- `setbank username amount` — set an online player's fictional Bank balance and save it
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

- Expanded 20,000 x 20,000-stud world footprint, regional highways, town, village, forest, airport, beach, harbor and district gateways
- Basic day/night cycle
- Prototype garage vehicle
- Mobile sprint control
- Owner-only in-game admin command panel

## Important limitations

Roblox Studio is officially available for Windows and macOS, not as a native Android app. These scripts have not yet been assembled or playtested in Roblox Studio. NPC, vehicle, weather and admin systems are prototypes; test them in Studio before publishing. Weather visuals are rendered locally on each player's client; mobile performance still needs Studio testing.


## Native Roblox player avatars

- Add `src/WildWorldAvatarCompatibility.server.lua` as a **Script** in `ServerScriptService`.
- In **Game Settings → Avatar**, choose **Player Choice** for Avatar Type (and Player Choice for animation type if that option is available). This lets Roblox players join with their supported account avatar style.
- Do not add a custom model named `StarterCharacter` under `StarterPlayer`, and do not replace the character's `HumanoidDescription`. Either can override a player's own avatar.
- Roblox's native character loader supplies each player's current avatar, including supported bundles, layered clothing and accessories. The compatibility script marks the character ready after Roblox reports the appearance loaded; it does not clone, save or edit avatar items.


## Free career system, rank gates and starter car

- Add `src/WildWorldJobs.server.lua` as a **Script** in `ServerScriptService`. This replaces the previous prompt-and-destination delivery mission flow with optional timed career shifts.
- Add `src/WildWorldPhone.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
- Players choose a career in their phone, travel to that career's workplace marker, then choose a 5, 10 or 20 minute shift and press Start. The server checks that the player is within 45 studs of the selected workplace before allowing the shift. During the matching shift, use the workplace marker's **Complete Work Task** prompt to earn a task bonus (one bonus per 15 seconds); the server checks the active job and proximity. Timed shift pay is also credited once per completed minute. These are basic repeatable workplace interactions, not yet full delivery/cleaning story missions.
- New players can choose Bike Delivery Rider, Uber Ride Driver or Farm Worker (Beginner rank). Each new player receives a personal prototype starter car that can be used for the Uber role.
- Rank progression is based on lifetime career earnings and saved with the career profile:
  - Beginner: 0 Credits
  - Worker: 500 Credits
  - Skilled: 2,500 Credits
  - Professional: 8,000 Credits
  - Expert: 20,000 Credits
  - Elite: 50,000 Credits
- Higher-ranked roles are locked until the required rank. Beginner roles include bike delivery, Uber driving, farming, house cleaning, restaurant and hotel work. Worker roles add office, mall, hospital cleaning, school support and bus driving. Skilled and higher ranks unlock nursing, mechanics, security, airport, doctor, fire service, construction and pilot careers.
- Current career pay is per minute and varies by rank and role; the phone displays each role rate. The phone shows each role's rate.
- Bank balance, career lifetime earnings, rank source data and home ownership are stored together in the `WildWorldCareer_V2` DataStore. The script attempts to migrate previous saved balances from `WildWorldBank_V1`.
- Home purchases use one atomic `UpdateAsync` operation to deduct the Bank balance and record the new home tier together. If the transaction cannot be saved, the purchase is cancelled and no Credits are charged. Career autosaves preserve the saved home tier.
- All Credits and bank accounts are fictional game data. This is not a real bank, bKash, Uber service or real-money payment system.

## Expanded world and jobs\n\n- The current world footprint is 20,000 x 20,000 Roblox studs with regional highway axes and district gateways. Roblox studs are not a literal kilometre unit; this is a large game-scale footprint, not a surveyed 20 km real-world map.\n- Enable Workspace.StreamingEnabled in Studio before testing the expanded map. Distant regions should stream in as players travel. The current build is still a procedural blockout, not a finished detailed 3D city.\n- Added careers include house cleaning, restaurant crew, hotel housekeeping, hospital cleaner, nurse, doctor, school assistant, bus driver, mechanic, mall security, van delivery, firefighter, construction supervisor, hospital manager and airline pilot. These are voluntary timed shifts with fictional Credits, not real jobs or payments.\n\n## Smartphone map

- The phone shows Bank balance, career rank, career earnings, available/locked jobs, shift duration controls and a map with a workplace waypoint.
- GPS highlights the selected workplace on the map. The map route is a simplified guidance line and not full turn-by-turn street navigation.
- The old Town Guide delivery mission NPC has been removed so the career system is not based on missions.

## Persistent player homes

- Add `src/WildWorldHomes.server.lua` as a **Script** in `ServerScriptService`.
- Add `src/WildWorldHomesPhone.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
- Players can open the **HOMES** phone button to buy a Starter Home (5,000 Credits), upgrade to a Family House (15,000 total), then a Luxury Villa (50,000 total).
- Home ownership is stored as `homeTier` in the same `WildWorldCareer_V2` DataStore record as the Bank balance. The home purchase transaction deducts Credits and records ownership atomically. Players can use **GO TO MY HOME** to teleport to their current home while it is loaded in the server.
- Each server allocates up to 24 temporary home plots to online owners. The home is recreated from the saved ownership data when its owner joins another server. Homes have a floor, separate walls, roof, owner-controlled front door, basic living-room furniture, kitchen counter/cabinet, bedside table and a warm ceiling light. The closed door blocks entry; opening it temporarily disables collision. Interior layout and collision behaviour still need Studio testing.
- All home prices use fictional in-game Credits only. DataStore access must be enabled for Studio testing.


## Rain weather visuals

- Add `src/WildWorldWeather.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
- The owner `rain` command now displays lightweight local rain streaks and atmospheric fog for each player. The `clear` command removes the rain and restores the local lighting values.
- Rain is rendered locally with 48 lightweight parts per player; visual density and performance need mobile Studio testing.

## Career advisor NPCs

- Add `src/WildWorldCareerNPCs.server.lua` as a **Script** in `ServerScriptService`.
- Ten advisor NPCs appear at the bank, delivery hub, farm, hospital, mall, hotel, airport, workshop, construction office and fire station. Use the nearby **Talk** prompt to open the smartphone career list.
- NPCs are stationary visual prototypes. Career eligibility, shift start and pay remain controlled by the career server script.

## Touch vehicle garage prototype

- Add `src/WildWorldVehicleSystem.server.lua` as a **Script** in `ServerScriptService`.
- Add `src/WildWorldVehicleGarage.client.lua` as a **LocalScript** in `StarterPlayer > StarterPlayerScripts`.
- The in-game GARAGE menu offers a City Bike, Street Car, City Bus and Delivery Van. After spawning, use the on-screen forward/reverse/left/right controls; the player can remove the current vehicle from the garage panel.
- This is an arcade-style anchored movement prototype using server-validated input. The server accepts steering/throttle only from the player occupying that vehicle's driver seat, rejects unknown vehicle types, applies a short spawn cooldown, requires a living character to spawn, and removes the vehicle when its driver character is removed or leaves. It is not a finished physics vehicle and has not been tested in Roblox Studio; seating, collision, slopes and multiplayer replication need Studio playtesting and tuning.


## Regional towns expansion

- Add `src/WorldRegionalTowns.server.lua` as a **Script** in `ServerScriptService`, after the two world-generation scripts.
- The expanded map now includes four regional town layouts: Northgate City, Eastshore Town, Southfield City and Westhaven Town. Each has a street grid, housing/apartment/storefront lots, hospital, police station, school, shopping centre, bus terminal, fire station, fuel station, park, street lighting and a connector road toward the central city.
- This is a much more complete **greybox/blockout layout**, not a finished 100%-polished city. Buildings are procedural parts; interiors, detailed terrain, traffic, signs/props, NPC crowds, and actual travel/playtesting still need development in Roblox Studio. The 20,000 x 20,000-stud map is still a game-scale world and requires StreamingEnabled for practical testing.


## Town street-life detail layer

- Add `src/WildWorldTownDetails.server.lua` as a **Script** in `ServerScriptService`, after `src/WorldRegionalTowns.server.lua`.
- Adds marked pedestrian crossings and traffic signal props at the main intersections of all four regional towns.
- Adds street trees, public benches, litter bins, bus shelters, parking bays and a central plaza fountain to each town.
- Traffic lights and street furniture are visual environment props at this stage; there is no live traffic AI, signal timing, pedestrian NPC simulation or vehicle pathfinding yet.
