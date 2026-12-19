# OTKAT prototype program

Updated: 2026-12-19

## Definition of a quality first prototype

A prototype is not a static mockup. Each project must have:
- a coherent visual identity and responsive layout;
- a working core user flow or playable loop;
- meaningful sample data and empty/loading/error states;
- settings and navigation that actually work;
- no dead primary buttons;
- keyboard, touch and accessibility basics;
- an automated smoke test and a manual test checklist;
- documented assets and licenses.

## Shared product foundation

Build one reusable OTKAT design system for web and app prototypes:
- dark neutral surfaces, yellow primary actions, purple secondary accents;
- consistent typography scale, spacing, cards, dialogs, navigation and status;
- responsive desktop/tablet/mobile layouts;
- reusable loading, error, empty and offline states;
- per-product theme tokens so games and utility apps retain their own identity.

## Prototype order and scope

### Platform and developer tools
1. OTKAT Games main shell — Games, Apps, Tracker, VPN, ID, support and settings.
2. OTKAT AI Team — provider selection, agent roles, task board, code review and approval queue.
3. OTKAT Engine — project browser, scene hierarchy, viewport shell, inspector, asset browser and script editor; first runnable sample.
4. OTKAT Skin Studio — avatar preview, clothing editor, asset layers, image import and export validation.

### Existing apps
5. Games Tracker — make current web build functional end-to-end against a deployable HTTPS backend.
6. OTKAT Stream — library/catalog, player state and source management; no copyrighted media hosting by default.
7. OTKAT Library — searchable library, metadata, reading/listening progress and local persistence.
8. OTKAT VPN — UI prototype only until a legitimate tunnel provider, server and security tests exist. Do not market it as a working VPN prematurely.

### Games
9. Hide & Seek — playable round loop, prop/hunter roles, map selection and local test mode before multiplayer.
10. Survival — exploration, resource gathering, crafting, building and save/load loop.
11. Neon Rift — vertical slice in one region before attempting the full multi-planet scope.
12. World Detective — one complete case with evidence board, clue links and conclusion.
13. Other named browser games — audit each existing entry; upgrade only projects with a defined core loop and distinct value.
14. Roblox experiences — separate Roblox places and test plans; do not count a browser page as a Roblox game.

## Verification and release

- Prototype branches are isolated from `main`; no automatic merge or production deployment.
- Web prototypes: lint, HTML validation, Playwright smoke tests and responsive viewport checks.
- Godot: headless import, script parse, scene launch and platform export.
- Android: reproducible debug build, install and launch on a real device, core-flow test.
- Roblox: Studio validation, mobile controls, server/client tests and published private test place.
- Engine: compile, unit tests, import tests, sample project launch and crash reporting.
- Release only after a versioned release candidate, asset/license audit and explicit user approval.

## Current implementation state

This file is the delivery plan. It does not claim that every product has already been redesigned or implemented. The first implementation batches should reuse existing code and preserve the current published website.
