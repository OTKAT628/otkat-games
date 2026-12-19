# OTKAT Ecosystem — Implementation Backlog

This is the working backlog for the 18 accepted ecosystem directions. Items are not considered complete until evidence is linked.

## P0 — Store, Updates, API, Wiki

- [ ] Audit existing app/game/download pages and navigation.
- [ ] Create product registry schema.
- [ ] Create release registry schema.
- [ ] Generate a product detail page for each listed product.
- [ ] Generate a dedicated download page for each product.
- [ ] Add platform/version/requirements/changelog/limitations sections.
- [ ] Separate stable, beta, alpha, experimental, and unavailable builds.
- [ ] Add JSON validation to CI.
- [ ] Publish a read-only static catalogue API.
- [ ] Establish Wiki navigation and contribution guide.

## P1 — Bot, Mobile Hub, Launcher

- [ ] Define bot commands and conversation flows.
- [ ] Build local bot mock without credentials.
- [ ] Add catalogue search and product detail lookup.
- [ ] Add release lookup and stable download links.
- [ ] Add news and release notification subscription design.
- [ ] Add Telegram webhook security and secret handling.
- [ ] Build responsive Mobile Hub view from the same product registry.
- [ ] Write Launcher threat model and update safety requirements.
- [ ] Prototype Windows launcher only after signed/checksummed release metadata exists.

## P2 — Community, News, Rewards

- [ ] Create public community rules and moderation policy.
- [ ] Add official news feed schema.
- [ ] Display news on site and in bot.
- [ ] Add feedback and bug-report templates.
- [ ] Define non-monetary rewards and anti-abuse rules.
- [ ] Add moderation tools before public reward campaigns.

## P3 — Build, QA, Control Center

- [ ] Standardize CI workflows and artifact naming.
- [ ] Add automated link and manifest checks.
- [ ] Add platform-specific build matrix where practical.
- [ ] Add QA report template and device test matrix.
- [ ] Build project status dashboard from repository data.
- [ ] Show last successful CI run and its exact commit.
- [ ] Distinguish automated tests from manual/device testing.

## P4 — AI Team, Asset Library, Creator Program

- [ ] Define AI provider adapter interface.
- [ ] Keep local/open-source provider option.
- [ ] Add explicit user approval for code changes and releases.
- [ ] Build asset metadata schema (source, creator, license, attribution).
- [ ] Add asset review and provenance workflow.
- [ ] Write Creator Program submission, ownership, licensing, and review terms.

## P5 — Labs and Cloud

- [ ] Define experimental project page and warning labels.
- [ ] Create Labs catalogue.
- [ ] Design Cloud data classification and retention.
- [ ] Add export and deletion requirements.
- [ ] Design backups and recovery drills.
- [ ] Keep offline-first functionality when cloud is unavailable.

## Definition of done for any public feature

- [ ] Source code is committed on a feature branch.
- [ ] Automated checks pass and are linked.
- [ ] Known limitations are documented.
- [ ] Security and privacy implications are reviewed.
- [ ] Public release is approved by the owner.
- [ ] Stable URL and recovery/rollback path are documented.
