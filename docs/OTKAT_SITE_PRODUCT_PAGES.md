# OTKAT product pages

This branch adds separate application and game catalog routes, data-backed product detail pages, and install placeholder pages.

- Applications: 24 entries.
- Games: 25 entries.
- Each detail page links to a dedicated install route.
- Install routes intentionally contain no binaries or download links until a build has passed verification.
- Project status text distinguishes plans, prototypes, CI builds, and unverified releases.

Routes:
- /applications/index.html
- /applications/project.html?id=<slug>
- /games/catalog.html
- /games/project.html?id=<slug>
- /downloads/apps/index.html?id=<slug>
- /downloads/games/index.html?id=<slug>

The existing main site and existing /games/index.html are left intact in this branch. The root navigation update is a separate file change in this PR.
