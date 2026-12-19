#!/usr/bin/env python3
"""Deprecated: the public OTKAT website is an informational catalog.

Browser-playable game pages and HTML prototype ZIP downloads are no longer
published by the website. Native game installers must be produced by each
game's own build pipeline and uploaded only after verification.
"""

raise SystemExit(
    "Browser prototype packaging is disabled. "
    "The OTKAT website publishes game information only; "
    "build native game releases with the project-specific workflow."
)
