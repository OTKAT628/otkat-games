# OTKAT shared 3D asset library

Updated: 2026-12-19

This is the approved source shortlist for real prototype assets. Do not copy a model into the product until its individual source page, license, download, file size, texture budget and attribution requirements have been recorded.

## Preferred sources

| Source | Best use | License policy | Formats / integration |
|---|---|---|---|
| [Poly Haven](https://polyhaven.com/) | Realistic props, architecture, nature, PBR materials and HDRIs | CC0; verify on official license page | Blender, glTF and texture formats; ideal for Godot and Blender |
| [Kenney](https://kenney.nl/assets) | Modular prototype environments, UI and low-poly props | Many packs CC0; confirm each pack | Game-ready packs; excellent for mobile-optimized prototypes |
| [Quaternius](https://quaternius.com/) | Characters, creatures, environment and modular packs | Pack-specific; many CC0 | FBX/OBJ/glTF depending on pack |
| [ambientCG](https://ambientcg.com/) | PBR surfaces and environment materials | CC0 | PBR texture sets |
| [Mint free CC0 catalog](https://mint.gg/free-3d-models) | Broad GLB props and quick placeholder-to-final asset discovery | Catalog states CC0 1.0; verify the exact asset page and file | GLB for Blender, Godot and web |
| [Sketchfab](https://sketchfab.com/) | Specific hero assets and uncommon subjects | Per-model license; only download models with compatible license | glTF/GLB, FBX and others depending on model |

## Visual quality and performance rules

- The OTKAT style is dark/cinematic with yellow as primary accent, purple as secondary and restrained cyan/blue/green highlights. Each game keeps its own art direction.
- Use high-quality hero assets for close-up focal points; use LODs, atlases, instancing and simplified collision meshes for background content.
- Mobile targets: prefer GLB/glTF, compressed textures, limited material slots, baked lighting where practical and explicit polygon/texture budgets.
- Never assume “free download” means commercial-use permission. Record license and author per asset.
- Keep source archives and license files alongside imported assets where redistribution permits it. Do not re-upload restricted source files.
- Avoid AI-generated or scraped assets with unclear provenance in production releases.

## Asset intake record

For each imported model record:
- asset name and original URL;
- creator and license (include license URL);
- download date and original filename;
- file format, size, triangle count, texture dimensions and material count;
- modifications, conversion tools and attribution text;
- projects using the asset.

## Initial asset assignments

- OTKAT Survival / Roblox: use optimized modular terrain, trees, rocks, village props and resource nodes; Roblox Creator Store permissions must be checked independently for every asset.
- Neon Rift: use Poly Haven/ambientCG for realistic materials and HDRI studies; hero architecture and characters require a consistent art direction and retopology/LOD.
- Hide & Seek: modular interiors, readable prop silhouettes and distinct map themes; ensure props are recognizable from gameplay camera distance.
- OTKAT Engine: create an asset import test set (GLB, textures, animation, collision) with license metadata.
- Browser prototypes: use lightweight GLB only when a real 3D view materially improves gameplay; do not turn every 2D app into a 3D app.

## Current status

Sources identified and policy established. No third-party model files have yet been downloaded or committed by this change. Asset import and visual QA remain separate tasks.
