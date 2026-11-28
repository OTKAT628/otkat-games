# OTKAT Hide & Seek — native 3D single-player slice

Engine target: Godot 4.7.2 (GDScript), Compatibility renderer for desktop and mobile.

Open `project.godot` in Godot 4.7.2 and run the main scene.

## Current gameplay implemented in source
- Main menu, help, settings, profile, armory and exit.
- First-person and collision-aware third-person camera modes.
- Keyboard/mouse and Android touch controls.
- Walk, sprint, crouch, stamina and noise-based hunter investigation.
- Easy/normal/hard difficulty presets with saved hunter speed, patrol speed, detection range and round duration.
- Twelve-second preparation, then a 120/150/180-second hunt depending on difficulty, followed by a 45-second escape phase through the opened north gate.
- Thirty procedurally placed disguise props across five forms: shopping cart, barrel, shop display, planter and suitcase. Placement avoids the atrium kiosk, escalator, pillars and other disguise props. Player collision and weapon view are hidden while disguised and restored when leaving.
- A real north exit gate with a collision-backed closed state, an extraction walkway and an Area3D escape zone; the gate opens after the hunt and the player must reach it within 45 seconds.
- Three collectible supply caches award 20 in-game credits each and respawn for every new round.
- Hunter patrol, line-of-sight chase, hearing, investigation, timed obstacle avoidance, close-range capture, health and defeat. Hunter remains active during the escape phase; being caught and running out of escape time produce different result screens.
- Original modular low-poly survivor and masked hunter models.
- A usable Apocalypse starter sidearm with ammo, reserve, reload, desktop firing, mobile fire/reload buttons, raycast hits and hunter damage.
- Three survivor abilities: decoy clone/lure, temporary freeze and temporary hunter slow.
- Local profile persistence for wins, losses, selected weapon and five starter achievements. Wins award 100 credits; losses award 25.
- Credit-only Apocalypse armory for weapon unlocks and cosmetic weapon skins with distinct material finishes. No real-money purchases.
- OTKAT dark-and-gold styling for the HUD and menu buttons.
- Headless gameplay assertions in `tests/smoke_test.gd`, invoked by the Godot 4.7.2 GitHub Actions workflow.

## Current scope and limitations
This is one local single-player map using procedural geometry and character art, not the complete commercial game. Online multiplayer, room codes/Quick Join, the other five worlds and 72 finished maps, authored production art/animations, full survivor/hunter roster, full character cosmetics, expanded achievements, cloud progression and OTKAT ID sync are not complete.

## Validation
The GitHub Actions workflow imports the project, runs gameplay assertions for menu initialization, weapon-skin finishes, scene startup, prop placement, round start, supply cache rewards and respawn, disguise/collision restoration, crouch, camera switching, weapon reload/damage, abilities, difficulty, hunter defeat, extraction win, gate reset and loss rewards, then launches the main scene headlessly. Do not treat the project as verified until the workflow completes successfully and the game is also checked on an actual Android device.
