# OTKAT project restart and QA register

Updated: 2026-12-19

This register separates design readiness, source availability, automated checks, playable verification and public release. A catalogue card or a successful web build is not proof that a game is complete.

## Release gates

1. **Inventory** — source location, owner project, platform and current branch identified.
2. **Build/check** — automated syntax, asset, packaging and build checks pass.
3. **Playable QA** — launch and core gameplay manually or through a reliable automated test; record device/platform.
4. **Release candidate** — version, changelog, screenshots, package and install/launch checks.
5. **Publish** — only then add a public download to the production website.

A failure or missing test keeps the project in development. Never label an untested build as ready.

## Active work register

| Project | Source/evidence found | Current assessment | Next verification |
|---|---|---|---|
| OTKAT Games website | `web/` | Existing published site; static checks passed on the unified branch | Preserve existing routes; test all links and mobile layouts before any site update |
| Browser mini-games collection | `web/apps/individual-games/`, `web/apps/mobile-100*/` | Many playable-page candidates exist; not all have been individually play-tested | Run collection validator and browser smoke suite; then review failed/incomplete entries |
| 15 named app-games | `web/apps/{clockwork-courier,lumen-garden,cargo-zero,mine-signal,signal-siege,pulse-runner,inkbound,deep-current,rift-cartographer,marble-foundry,kitchen-sprint,orbit-weaver,skyhook,frostline,hex-frontier}/` | Dedicated pages exist; presence is not a release claim | Verify interactions, persistence, mobile behavior and download/package actions |
| OTKAT Games Tracker | `tracker/` on unified branch | Web production build and Android debug APK build passed in GitHub Actions run 50495538327 | Connect a deployable HTTPS backend, test API/data flows and install/run APK on real Android hardware |
| Hide & Seek (Godot) | `games/hide-and-seek/` | Godot project and script exist in unified branch; no verified export or multiplayer release | Godot headless import/parse, gameplay test, then Android/desktop export |
| OTKAT Survival | Roblox Studio project/history; older web/catalog references | Current Roblox Studio work is not represented as a verified production build in this repository | Resume from Roblox Studio project; test terrain, resource loop, save/load, multiplayer and mobile controls |
| Roblox horror / anime RPG / simulator / racing experiences | Project brief and archive | Design-stage until source projects and playable tests are linked | Create separate experience repos/places and independent test plans |
| Neon Rift | Archive/specification | Large 3D concept; no verified playable build in current branch | Keep design archived; do not imply production readiness |
| World Detective | Archive/specification | Earlier implementation direction recorded; current runnable build not verified | Locate source/build and establish a reproducible build |
| OTKAT Stream / OTKAT Library | `web/apps/otkat-stream/`, `web/apps/otkat-library/` | Web app pages exist; not verified as complete native apps | Functional QA, data/storage behavior, offline and packaging checks |
| OTKAT VPN | External source repository `OTKAT628/OTKAT-games-VPN`; web references in `web/apps/` | Keep original repository untouched; reviewed source previously showed UI but no confirmed VPN tunnel/server implementation | Separate VPN-engine and server integration work; do not publish as working VPN before tunnel and leak/connectivity tests |
| OTKAT ID | Supabase project and prior schema/auth work | Authentication integration needs end-to-end verification | Test registration, sign-in, session persistence, profile and RLS policies |
| OTKAT Engine | Separate branch `feature/otkat-engine-foundation` | C#/.NET foundation prototype exists on that branch, not yet integrated into this QA branch or production | Build solution, run starter sample and editor validation workflow; add language runtime only after spec |
| OTKAT Skin Studio | Product brief/archive | Design-stage; no verified runnable product | Start with browser editor MVP, then validate upload, clothing templates and Roblox export |

## Existing automated evidence

- Unified branch workflow: [run 50495538327](https://github.com/OTKAT628/otkat-games/actions/runs/50495538327) — Website validation, Tracker web build and Tracker Android debug APK build all succeeded.
- This run does **not** certify real-device installation, online backend availability, gameplay quality, multiplayer, VPN connectivity or public release readiness.
- Separate project workflows exist on their source branches. Their branch-specific triggers must not be mistaken for tests of this branch.

## Parallel work rules

- Keep each project build/test in its own job and concurrency group.
- Keep Roblox, Godot, browser apps, Tracker, VPN and Engine test results separate.
- Do not overwrite `web/`, change the Pages deployment workflow, or merge to `main` as part of routine QA.
- Publish only a verified release artifact, with a matching version and download entry. A debug APK is a test artifact, not automatically a public release.
- Keep `OTKAT AI Team` and the original `OTKAT Games VPN` repositories unchanged.
