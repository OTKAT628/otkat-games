# OTKAT Idea & Decision Archive

Updated: 2026-12-19

## Mandatory recording policy

Record **every** product, game, app, feature, workflow, design, technical approach, and improvement discussed with the user. Nothing is silently discarded.

Each proposal must be archived even when it is:
- accepted / approved;
- rejected / declined;
- pending user decision;
- superseded by a newer proposal;
- partially accepted or accepted with changes;
- blocked, infeasible, or deferred.

For every item, preserve:
1. Stable proposal ID and date.
2. Product/project name and its dedicated project branch.
3. The proposal in enough detail to understand what was suggested.
4. Status: `PROPOSED`, `ACCEPTED`, `REJECTED`, `PARTIALLY_ACCEPTED`, `DEFERRED`, `BLOCKED`, or `SUPERSEDED`.
5. User's response verbatim or faithfully summarized, including conditions.
6. Rationale / constraints / alternatives, when known.
7. Implementation decision and links to commits, PRs, tests, or artifacts.
8. Follow-up proposal(s), if any.

Never erase rejected ideas. If the user changes their mind later, append a new decision event and update the current status while preserving the previous history. Do not silently reinterpret silence as approval.

## Workflow

1. Before asking the user to decide, add the proposal to this archive and the relevant project's plan file on its dedicated branch.
2. After the user's response, append the decision to the archive and project plan: accepted, rejected, partially accepted, deferred, or revised.
3. Only implement accepted items. If rejected, retain the record and offer a different proposal where useful.
4. Keep each product/app/game's implementation plan in its own branch. The archive branch is the cross-project index and decision history.
5. Update project status with evidence. Distinguish idea/specification, prototype, implementation, automated checks, device QA, and release.
6. Do not merge to `main`, change production deployment, or publish releases without explicit permission.
7. For multi-project discussions, create separate proposal records and link each to its project branch.
8. Record technical constraints, costs, licensing, dependencies, and known limitations; do not claim a capability is complete without verification.

## Initial process decision

### OTKAT-PROC-001 — Archive every proposal and every decision
- Date: 2026-12-19
- Project: OTKAT cross-project process
- Status: ACCEPTED
- User instruction: Record all ideas and proposals, including both accepted and rejected items, and everything that may be applied. Preserve the full history in GitHub.
- Implementation: This policy document and dedicated archive branch.
- Branch: `docs/otkat-idea-decision-log`

## Current project branches

- Minecraft Skin Studio: `feature/otkat-minecraft-skin-studio`
- Roblox Creator Studio: `feature/otkat-roblox-creator-studio`
- Majestic World: `feature/otkat-majestic-world`
- Skin Studios shared foundation: `feature/otkat-skin-studios-mvp`
- Cross-project decision archive: `docs/otkat-idea-decision-log`

These branches are a starting index, not a claim that every historic project already has a fully reconstructed plan. Add or correct project branches and plans as each project's source and current state are verified.
