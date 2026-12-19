# Roadmap

## Stage 0 — Product and architecture
- [x] Confirm Android + Windows + future platforms.
- [x] Confirm modern + retro camera profiles.
- [x] Set all major camera features as product priorities.
- [x] Document hardware-dependent behavior and Google Camera boundary.
- [ ] Review UX wireframe and platform-specific acceptance criteria.

## Stage 1 — Android camera foundation
- [ ] Buildable Android project and permission flow.
- [ ] Live camera preview and lifecycle-safe session.
- [ ] Enumerate front/rear/ultra-wide/telephoto/macro camera IDs from device metadata.
- [ ] Capture JPEG and save to gallery.
- [ ] Capability panel for ISO, exposure time, focus, white balance, flash and RAW.
- [ ] Manual ISO and shutter only on devices supporting manual sensor control.
- [ ] Fallback automatic mode and clear unsupported-state messaging.

## Stage 2 — Full camera controls
- [ ] Focus tap and manual focus.
- [ ] White balance and exposure compensation.
- [ ] Zoom with physical lens switch indicators.
- [ ] Timer, burst, grid, level and histogram.
- [ ] RAW/DNG capture and metadata validation.
- [ ] Flicker-aware shutter guidance.

## Stage 3 — Looks and editing
- [ ] Live filter preview.
- [ ] Initial modern/film/retro preset collection.
- [ ] Adjustable filter intensity.
- [ ] Preserve original plus processed export.
- [ ] Crop, rotate and basic tonal controls.

## Stage 4 — Windows companion
- [ ] PWA installability and responsive camera UI.
- [ ] Camera capability detection via browser APIs.
- [ ] Browser-supported capture and filter export.
- [ ] Explicit unsupported manual-control states.
- [ ] Evaluate native Windows camera adapter if needed.

## Stage 5 — Quality and release
- [ ] Physical-device test matrix completed.
- [ ] Permission denial, rotation, backgrounding, low storage and camera contention tested.
- [ ] Image quality and thermal/battery checks.
- [ ] Accessibility and localization.
- [ ] Signed Android release and Windows distribution package.
- [ ] Verify artifacts and install links before listing on OTKAT Games website.

A stage is not complete because code exists. It requires successful builds and relevant functional/device tests.
