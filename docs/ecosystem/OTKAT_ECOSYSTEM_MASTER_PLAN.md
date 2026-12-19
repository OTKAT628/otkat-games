# OTKAT Ecosystem — Master Plan

**Status:** PROPOSED / ACCEPTED DIRECTION  
**Date:** 2026-12-19  
**Policy:** free-first; no paid services or subscriptions without explicit approval.

## Vision

OTKAT is a connected ecosystem of independent apps and games supported by shared discovery, distribution, identity, community, development, quality, and cloud services. Each app/game remains its own product with its own purpose, interface, release notes, requirements, and downloads.

The ecosystem must not pretend that planned systems are already operational. Every component has an explicit maturity state:
- `IDEA` — captured, not designed.
- `PLANNED` — scope and acceptance criteria documented.
- `IN_PROGRESS` — implementation has started.
- `PROTOTYPE` — runnable or viewable early implementation.
- `BUILT` — a build/artifact exists.
- `TESTED` — automated checks passed; specify which checks.
- `DEVICE_TESTED` — tested on named real devices/platforms.
- `RELEASED` — approved public release with stable download.
- `BLOCKED` — blocked by a named dependency.
- `DEFERRED` — intentionally postponed.
A successful CI run is not proof of device QA or release readiness.

## Product principles

1. **Free-first:** use free/open-source tiers and self-hostable tools first. Never create paid subscriptions, buy domains, rent servers, or enable paid APIs without the owner's explicit approval.
2. **No silent costs:** document free-tier limits, inactivity pauses, quotas, storage limits, and possible future costs.
3. **One product, one purpose:** do not merge unrelated creative tools into a single app.
4. **Shared foundations:** reuse release metadata, download manifests, API contracts, identity, design tokens, and QA conventions.
5. **Security:** never commit bot tokens, API keys, signing keys, passwords, private user data, or service-role credentials. Use repository secrets only when explicitly configured by the owner.
6. **Honest releases:** distinguish source code, web preview, CI artifact, tested build, and public stable release.
7. **User control:** no production deployment, merge to `main`, public announcement, or paid activation without explicit approval for that action.
8. **Accessibility and localization:** design mobile-first, support Russian first and English as the next language where practical.
9. **Licensing:** record provenance and license for every external asset, font, model, sound, and code dependency.
10. **Data minimization:** collect only data required for a feature; explain retention and deletion.

## The 18 directions

| System | Responsibility | Initial delivery |
|---|---|---|
| OTKAT Store | Public product catalogue and product pages | Product pages with separate per-product download pages |
| OTKAT Bot | Telegram discovery, downloads, notices, support | Read-only catalogue/search/download bot |
| OTKAT Launcher | Windows installation and updates | Safe updater for signed/verified OTKAT releases |
| OTKAT Mobile Hub | Mobile-friendly app discovery | Responsive web/PWA catalogue before native shell |
| OTKAT Updates | Release metadata and update feed | Version manifest, changelog, platform links |
| OTKAT Community | User discussion and feedback | Telegram community + website guidelines |
| OTKAT News | Official announcements | News feed reused by site and bot |
| OTKAT Rewards | Participation achievements | Non-monetary badges; anti-spam rules |
| OTKAT Creator Program | External contributors | Application process, contribution rules, license agreement |
| OTKAT Wiki | Guides and product documentation | Versioned Markdown documentation |
| OTKAT AI Team | Role-based AI development workspace | Provider-independent adapters; no paid model dependency |
| OTKAT Build System | Reproducible CI builds | GitHub Actions workflows and artifact retention policy |
| OTKAT QA Center | Test evidence and bug triage | Test matrix, bug template, QA status reports |
| OTKAT Control Center | Project portfolio dashboard | Read-only project/release status dashboard |
| OTKAT Asset Library | Shared approved assets | Metadata catalogue with source/license/attribution |
| OTKAT Labs | Experimental projects | Clearly labelled experiments and previews |
| OTKAT API | Shared machine-readable contracts | Public read-only catalogue/release API |
| OTKAT Cloud | User data sync/storage | Optional sync design; no dependency for offline core features |

## Priority and dependencies

### P0 — Foundation
- Store information architecture and individual product/download pages.
- Updates release manifest and changelog schema.
- Public read-only API contract.
- Wiki structure and contribution rules.
- Build/release status definitions.

### P1 — Distribution
- Telegram Bot MVP using the same catalogue/release data.
- Mobile Hub as responsive web/PWA view, not a second backend.
- Launcher design and threat model; implementation only after stable release manifests and checksum/signature policy.

### P2 — Audience
- News feed, Community guidelines, feedback intake.
- Rewards only after basic moderation and abuse controls exist.
- Creator Program only after contributor, ownership, licensing, and review rules are written.

### P3 — Engineering operations
- Build System, QA Center, Control Center.
- Build matrix and release evidence.
- Automated project status from repository metadata rather than manually invented status.

### P4 — Creation ecosystem
- AI Team provider adapters and role workflows.
- Asset Library with license/provenance checks.
- Labs for experiments.

### P5 — Cloud capabilities
- OTKAT Cloud only after privacy, backup, export, deletion, and cost controls are designed.
- Offline-first products must remain useful without cloud connectivity.

## Shared architecture

- **Source of truth:** version-controlled product and release manifests in this repository.
- **Website:** static front end on GitHub Pages; consumes generated JSON.
- **Bot:** Telegram Bot API; reads the same public manifest; no bot token in source.
- **API:** start with static JSON on the existing site; introduce a Worker only if needed.
- **Identity:** evaluate existing OTKAT ID/Supabase project; never duplicate accounts unnecessarily.
- **Builds:** GitHub Actions; release artifacts should use stable GitHub Releases when appropriate, not short-lived Actions artifacts for permanent downloads.
- **Storage:** repository for code/small text assets; Dropbox only for handoff documents within the existing quota; large binary distribution needs a reviewed free-tier strategy.
- **Community:** Telegram group/channel initially; moderation and privacy rules before collecting personal data.

## Initial success criteria

1. Every listed product has a clear status and owner-facing next step.
2. Store cards lead to individual product pages.
3. Each product page has a dedicated download page, not a generic downloads destination.
4. Download records show platform, version, release date, file type, checksum where possible, requirements, and known limitations.
5. Bot uses the same product/release source as the site.
6. No token or secret appears in Git history.
7. CI validates catalogue JSON, links, and site scripts.
8. A release is never called stable solely because CI succeeded.

## Explicit non-goals for the first iteration

- No paid hosting or paid APIs.
- No payment processing or app marketplace transactions.
- No user tracking/advertising.
- No public cloud file storage for arbitrary user uploads.
- No automatic app installation without clear user consent.
- No automatic merges or production deploys from an unreviewed branch.

## Immediate implementation sequence

1. Audit current website routes and product catalogue.
2. Define product and release JSON schemas.
3. Build product detail + product-specific download page template.
4. Validate and publish only after review/approval.
5. Implement Telegram bot against the same static manifest.
6. Add news feed and feedback intake.
7. Add build/QA status data and dashboard.
