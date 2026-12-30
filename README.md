# WILD WORLD — Open Island

WILD WORLD now has two separate prototypes in this repository:

- **Browser prototype:** `index.html` — a lightweight 3D island game designed to open in Chrome. It includes mobile joystick/look controls, keyboard movement, jump, town/village/forest, river, airport, harbor, day/night, rain toggle and a basic guide interaction.
- **Roblox source prototype:** `src/` — Luau scripts for a Roblox Studio project.

## Open the browser game
1. In GitHub, open **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Select branch **main** and folder **/(root)**, then Save.
4. After GitHub Pages finishes publishing, open the Pages URL shown on that same screen in Chrome.

The expected URL is `https://mahmud5678.github.io/-wild-world-roblox/`, once Pages is enabled and deployment succeeds.

## Browser controls
- Phone: left joystick to move, drag the right side to look, JUMP button to jump.
- Computer: WASD / arrow keys to move, Shift to move faster, drag mouse to look.
- Use the bottom buttons for day/night, weather and the Town Guide interaction.

The browser version is a separate web prototype, not a Roblox experience. It loads Three.js from a public CDN, so an internet connection is required.

## Roblox Studio setup
1. Create a Baseplate experience.
2. Put `src/WorldBootstrap.server.lua` and `src/WorldGameplay.server.lua` as separate Scripts in `ServerScriptService`.
3. Put `src/WildWorldMobileControls.client.lua` as a LocalScript in `StarterPlayer > StarterPlayerScripts`.
4. Press Play and test the map, NPC prompt, garage prompt and sprint button.

## Important limitations
Roblox Studio is not available as a native Android app. The Roblox scripts have not yet been run or playtested in Studio. The browser prototype is an early blockout: buildings, terrain, NPC and gameplay are simple starter assets and need further testing and improvement before it can be called a finished game.
