# OTKAT Pro Camera — product plan

Updated: 2026-12-19
Branch: feature/otkat-pro-camera
Status: ACCEPTED REQUIREMENT / planning and implementation not yet verified.

## Product vision
A substantial professional camera application for supported Android devices, with selectable camera character profiles (retro film cameras and modern digital cameras), manual controls, ready-made looks, and a user-created filter studio.

## Required camera controls
- Manual ISO, shutter speed, exposure compensation, focus (manual/auto), white balance, metering and exposure lock where device Camera2/CameraX capabilities permit.
- Select rear/front lenses and available ultra-wide, wide, telephoto or macro modules only when the device exposes them.
- Live preview with exposure/focus feedback; flash, timer, grid, aspect ratio, burst and stabilization options when supported.
- RAW/DNG capture only on devices and camera pipelines that support it; otherwise high-quality JPEG/HEIF options where available.
- Clear display of unsupported hardware controls; never simulate hardware features while claiming true manual control.

## Camera profiles and filters
- Retro profiles inspired by broad photographic eras/film characteristics, without copying protected brand marks or proprietary camera UI.
- Modern neutral, portrait, landscape, night, cinematic and studio presets.
- Editable filter graph: tone curve, exposure, contrast, highlights, shadows, white balance, HSL, grain, vignette, bloom, sharpen, split toning and LUT import where supported.
- Save, rename, duplicate, export and share custom presets; apply presets to live preview and captured photos.
- Before/after comparison, non-destructive edits, batch processing and metadata view.

## Milestones
1. Device capability discovery and camera preview.
2. Camera switching and reliable capture pipeline.
3. Manual ISO/shutter/focus/white balance based on actual device support.
4. Preset engine and custom filter editor.
5. RAW workflow, gallery, non-destructive editing and export where supported.
6. Device QA across supported hardware and performance/battery checks.

## Quality gates
Camera API capabilities vary by device. Do not promise manual ISO, shutter, lens switching or RAW on a device until queried and tested. Free-first; no paid cloud dependency for core camera and filters. No merge/deploy/release without explicit permission.
