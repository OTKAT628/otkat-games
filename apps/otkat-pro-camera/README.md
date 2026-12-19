# OTKAT Pro Camera

Status: **IN DEVELOPMENT — engineering foundation**, not a release.

OTKAT Pro Camera is a standalone camera product for Android first, Windows through a browser/PWA companion, and additional platforms later. The product combines real device camera controls with selectable modern and retro looks.

## Confirmed product direction
- Android, Windows, with other platforms considered in the architecture.
- Modern and retro camera profiles.
- First-release priority: professional controls, lens selection, filters, and image quality together.
- Manual ISO, shutter time, focus, white balance, exposure compensation, zoom, and flash where hardware supports them.
- Multiple physical/logical rear and front cameras, with honest capability reporting.
- Live filter preview and non-destructive editing of saved photos.
- JPEG/HEIF and RAW/DNG only where the platform and device expose support.

## Platform strategy
- **Android native app:** Kotlin + Android Camera2 as the control layer. CameraX may be used for compatible supporting workflows, but Camera2 is required for manual sensor controls and per-camera capability discovery.
- **Windows first companion:** installable PWA/browser camera experience. Browser camera APIs do not expose the same manual sensor controls consistently, so the Windows UI must label unavailable controls and must not pretend ISO/shutter changes are applied.
- **Future platforms:** platform adapters behind a shared capability model; no promise of identical hardware features across devices.

## Important limits
- A third-party app cannot embed Google's proprietary Google Camera/GCam processing pipeline or reproduce Pixel HDR/Night Sight merely by calling an API. Optional hand-off to an installed camera app can be explored later.
- ISO, shutter, RAW, lens inventory, and manual focus depend on device hardware, camera HAL, Android version, and permissions.
- Lens labels such as 0.5x/1x/3x must be derived from camera metadata; never assume every phone has those lenses.
- Filter preview and filter-baked export are distinct. Original capture should be preserved when possible.
- No APK, signed release, Windows installer, device QA, or public download is available yet.

## Project layout
- `docs/PRODUCT_SPEC.md` — product requirements and user flows.
- `docs/TECHNICAL_ARCHITECTURE.md` — platform architecture and camera capability strategy.
- `docs/ROADMAP.md` — staged implementation and acceptance gates.
- `docs/DEVICE_TEST_MATRIX.md` — physical-device verification plan.
- `android/` — native Android application.
- `web/` — Windows/browser companion prototype.

## Current development stage
The initial product specification and Android camera foundation are being established. Treat the app as experimental until it is built, installed, and tested on real devices.
