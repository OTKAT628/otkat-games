# OTKAT Creative Studio — product plan

Updated: 2026-12-19
Branch: feature/otkat-creative-studio
Status: ACCEPTED REQUIREMENT / planning and implementation not yet verified.

## Product vision
A standalone, substantial creative application combining raster editing, vector design, layout design, and interactive prototyping in one workspace. Comparable in breadth to Photoshop and Figma, but with original implementation, visual identity, and additional practical workflows.

## Required capabilities
- Layers, groups, masks, blend modes, selections, transforms, crop, brush, eraser, shapes, text, gradients, color tools, undo/redo.
- Raster image editing, vector paths/shapes, reusable components, frames, constraints, grids, guides, alignment and layout tools.
- Multi-page documents, artboards, reusable styles, component variants, design systems.
- Interactive prototype links, transitions, preview mode, presentation/export.
- Import/export common image and vector formats where technically feasible; project file format with autosave and recovery.
- Russian and English interface.
- Desktop-first full editor with responsive companion workflows on Android; do not promise full parity until tested.
- Free-first operation; no paid API dependency required for core editing.

## Milestones
1. Define architecture and document model; inspect existing prototype before replacing anything.
2. Build canvas, layers, selection, transform, history, file/project persistence.
3. Add raster tools and robust import/export.
4. Add vector tools, typography, frames, components, layout systems.
5. Add prototyping and preview.
6. Add performance, accessibility, localization, and automated tests.
7. Test on Windows and Android; create installers only after successful builds.

## Quality gates
Do not call this Photoshop/Figma-equivalent until the required toolset is implemented and usability/performance tests pass. No merge/deploy/release without explicit permission.
