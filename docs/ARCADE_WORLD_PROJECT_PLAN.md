# OTKAT Arcade World — project plan

Updated: 2026-12-19
Former working title: Majestic World
New working title: OTKAT Arcade World
Branch: feature/otkat-arcade-world
Source branch: feature/otkat-majestic-world

## Rename decision
- Status: ACCEPTED — user requested the rename; selected working title OTKAT Arcade World.
- Reason: user says the name Majestic World is already used by another game and requests a different name.
- Current preferred working title: OTKAT Arcade World.
- This is a working title pending the user's confirmation; do not rename the published product, package identifiers, or external listings without explicit confirmation.

## Current verified baseline from the previous project report
- Godot blockout city.
- Basic player movement and third-person camera.
- Godot CI run 50498638108 previously passed import and headless scene launch.
- No verified complete open world, vehicle system, NPC system, mission system, story campaign, or release build.

## Product direction
- Standalone open-world / city sandbox game, not a mini-game or website.
- Preserve existing work from the former Majestic World branch; continue incrementally.
- Build toward a visually rich city with exploration and meaningful activities, while keeping performance targets for Windows and Android in view.
- Do not claim features are implemented until code and checks confirm them.

## Next implementation stages
1. Inspect and preserve the source branch contents; compare the new branch against it.
2. Update project metadata, title screens, docs, and visible naming to OTKAT Arcade World only after the user confirms the working title.
3. Stabilize the city blockout and player controller.
4. Add modular city districts, roads, interiors, traffic and pedestrian systems in separate milestones.
5. Add vehicles, missions, progression, save/load, accessibility and mobile controls.
6. Add optimized assets only after license and technical suitability checks.
7. Run automated import/build checks, then Windows/Android device QA.
8. Prepare release artifacts only after explicit release approval.

## Guardrails
- No merge to main, deployment, publishing, or release without explicit permission.
- Keep this game independent from other OTKAT projects.
- Free-first; document asset licenses and attribution.
