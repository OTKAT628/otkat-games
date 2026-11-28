# OTKAT Hide & Seek — implementation status

## Native project
- Engine target: Godot 4.7.2.
- Project: `games/hide-and-seek-3d/`.
- Main scene: `scenes/main.tscn`.
- Renderer: Compatibility, intended for Android and desktop.

## Implemented in the current source branch
- Procedural abandoned shopping mall with atrium, closed shop fronts, columns, debris, damaged fixtures, mold, hanging vines, broken glass and fog.
- Three selectable playable atmosphere variants on the first mall layout: base abandoned mall, blackout/emergency-light variant and neon-night variant; selected variant is saved locally.
- First-person survivor movement with keyboard/mouse and two-zone touchscreen look/move.
- Walk, sprint, crouch and stamina; sprinting creates noise events that the hunter investigates.
- First- and third-person camera switching with camera collision handling.
- Start menu, controls, settings, profile, armory, exit, preparation phase, timed hunt, 45-second escape phase, pause/resume, result screen and replay.
- North wall opening, closed collision-backed gate, exit walkway and extraction Area3D; the gate opens after the hunt or when the hunter is defeated; after the hunt timer expires, the survivor must reach the zone within 45 seconds. The hunter remains active during escape, and timeout is distinguished from capture.
- Thirty disguise props across five forms with placement rejection around pillars, kiosk, escalator, shop partitions and other props. Collision and first-person weapon view are disabled while hidden and restored when leaving disguise.
- Three collectible supply caches award 20 local credits each, respawn on every new round, and the first cache unlocks a persistent achievement.
- Original modular low-poly survivor and masked hunter visuals.
- Hunter patrol, line-of-sight chase, noise investigation, timed obstacle avoidance, decoy lure, freeze, temporary slow, health and defeat.
- Usable Apocalypse starter sidearm with firing, ammo, reserve, reload, mobile controls, raycast hits and hunter damage.
- Three active survivor abilities: decoy, freeze and bag/slow, with cooldown handling.
- Easy/normal/hard difficulty presets saved locally; hunter speed, patrol speed, detection range and round duration change with difficulty.
- Local profile save for wins, losses, selected weapon and five starter achievements: first cache, first hide, first ability, first win and hunter slayer. Win/loss credit rewards.
- Credit-only Apocalypse armory with weapon unlocks and cosmetic weapon skins; 12 additional skin IDs resolve to distinct material palettes. No real-money store.
- Six survivor outfits in a functional wardrobe: field, urban, neon, ember, void and gold; each changes the body/outfit palette and adds its own visible accessory. Ownership and equipped outfit are saved locally.
- Dark-and-gold styling for the HUD and menu controls.
- Headless gameplay smoke assertions for menu startup, distinct weapon finishes, survivor wardrobe palette/accessory application, local skin ownership/equip, three map atmosphere variants, prop placement, cache rewards/respawn, disguise, controls, combat, abilities, difficulty, achievements, hunter defeat, extraction victory, gate reset and win/loss progression in `tests/smoke_test.gd`.
- Godot workflow is pull-request-only with concurrency cancellation to avoid duplicate push/PR runs.
- GitHub Actions workflow imports the project, runs gameplay smoke tests and launches the main scene headlessly.

## Not yet verified
The assistant environment does not have Godot installed, so no local Godot parser or runtime test has been performed. GitHub Actions runs have been created but remain queued; no completed pass is confirmed for the current source revision. The project still needs an actual Android device test. No APK/EXE is being presented as ready.

## Still not complete
- Online multiplayer, room codes, Quick Join, reconnect and authoritative server validation.
- Six finished worlds and the 72-map target. Current three selectable mall entries are atmosphere variants of one layout, not three separate authored maps.
- Final authored survivor/hunter models, animation sets, optimized production props and final materials.
- Full roster of weapons across all worlds, weapon animations, hit effects and finished combat balancing.
- Expanded character cosmetic categories (separate headwear/masks/weapon charms/emotes), expanded achievement set, cloud progression, persistent online inventory and OTKAT ID integration. The current six outfits are a local prototype wardrobe.

## Next gates
1. Get the Godot 4.7.2 import and gameplay smoke tests passing; fix every parser/runtime error.
2. Test mobile controls, camera, collisions, hunter navigation, weapon combat and round completion on Android.
3. Replace blockout character/prop art with original production-quality assets.
4. Complete and balance the single-player mode before online multiplayer or packaging.
