# OTKAT Hide & Seek — native 3D single-player slice

Engine target: Godot 4.7.2 (GDScript), Compatibility renderer for desktop and mobile.

Open `project.godot` in Godot 4.7.2 and run the main scene.

## Current gameplay implemented in source
- Main menu, help, settings, profile, armory and exit.
- First-person and collision-aware third-person camera modes.
- Keyboard/mouse and Android touch controls.
- Walk, sprint, crouch, stamina and noise-based hunter investigation.
- Easy/normal/hard difficulty presets with saved hunter speed, patrol speed, detection range and round duration.
- Twelve-second preparation followed by a 120/150/180-second hunt depending on difficulty.
- Five disguise prop forms: shopping cart, barrel, shop display, planter and suitcase. Player collision and weapon view are hidden while disguised and restored when leaving.
- Three collectible supply caches award 20 in-game credits each.
- Hunter patrol, line-of-sight chase, hearing, investigation, close-range capture, health and defeat.
- Original modular low-poly survivor and masked hunter models.
- A usable Apocalypse starter sidearm with ammo, reserve, reload, desktop firing, mobile fire/reload buttons, raycast hits and hunter damage.
- Three survivor abilities: decoy clone/lure, temporary freeze and temporary hunter slow.
- Local profile persistence for wins, losses, selected weapon and five starter achievements. Wins award 100 credits; losses award 25.
- Credit-only Apocalypse armory for weapon unlocks and cosmetic weapon skins. No real-money purchases.
- Headless gameplay assertions in `tests/smoke_test.gd`, invoked by the Godot 4.7.2 GitHub Actions workflow.

## Current scope and limitations
This is one local single-player map using procedural geometry and character art, not the complete commercial game. Online multiplayer, room codes/Quick Join, the other five worlds and 72 finished maps, authored production art/animations, full survivor/hunter roster, full character cosmetics, expanded achievements, cloud progression and OTKAT ID sync are not complete.

## Validation
The GitHub Actions workflow imports the project, runs gameplay assertions for scene startup, prop placement, round start, supply cache rewards, disguise/collision restoration, crouch, camera switching, weapon reload/damage, abilities, difficulty and victory rewards, then launches the main scene headlessly. Do not treat the project as verified until the workflow completes successfully and the game is also checked on an actual Android device.
