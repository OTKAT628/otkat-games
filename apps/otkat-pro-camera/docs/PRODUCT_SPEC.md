# OTKAT Pro Camera — Product Specification

## Product goal
A camera app that gives casual users one-tap creative camera looks and gives advanced users transparent manual control over the physical camera. The app must be honest about hardware limitations.

## Main navigation
1. **Photo** — live viewfinder, shutter, lens switcher, flash, timer, zoom, recent photo.
2. **Pro** — ISO, shutter time, focus, white balance, exposure compensation, histogram/level (later).
3. **Looks** — modern, film, disposable-camera, instant-photo, cinematic, monochrome and custom presets.
4. **Gallery** — local captures, favorites, metadata, original/processed versions.
5. **Edit** — crop, rotate, exposure, contrast, highlights/shadows, saturation, temperature/tint, grain, vignette and preset intensity.
6. **Settings** — output format/quality, storage, grid, haptics, save-original policy, permissions.

## Capture controls
- ISO: show actual sensor sensitivity range from camera characteristics. Never display an unsupported value as if applied.
- Shutter: show supported exposure-time range and step/precision; respect frame-duration limits and flicker where possible.
- Focus: continuous autofocus, single autofocus, and manual lens distance only if supported.
- White balance: auto plus supported presets; manual color temperature/tint only when supported by the active camera.
- Exposure: compensation range from camera characteristics; manual exposure mode must not silently combine incompatible controls.
- Zoom: derive minimum/maximum zoom and available physical camera IDs; explain whether a zoom step switches lens or crops digitally.
- Flash: off/auto/on/torch according to flash availability.
- RAW: enable DNG only when RAW_SENSOR and suitable output capability are present.

## Camera profiles
Profiles are processing/control presets, not claims that the phone contains a different physical camera. Examples:
- Natural / neutral
- Portrait warm
- Film warm / faded / cool
- Disposable flash
- Instant photo
- Cinematic contrast
- Night mood
- Monochrome classic / high contrast

Each profile has adjustable intensity. Profiles may set image-processing parameters but must not overwrite manual exposure settings without showing the user.

## User flows
### First launch
Explain camera and media permissions, request only when needed, enumerate cameras, read capabilities, and show a short device compatibility summary.

### Pro capture
Choose a lens → inspect available ISO/shutter range → adjust controls → focus/tap-to-meter → capture → save original and optional rendered look.

### Creative capture
Choose a profile → adjust intensity → preview → capture → keep original plus processed copy when storage settings allow.

### Unsupported control
Disable the control or show "Not supported by this camera". Never fake a value.

## Privacy
- Camera and photo processing should be on-device by default.
- No photo upload or cloud account is required for core capture.
- EXIF/location metadata should follow explicit user settings.
- No analytics containing image content or precise location.

## Non-goals for first release
- Copying proprietary Google Camera algorithms or UI.
- Guaranteeing RAW/manual controls on every phone.
- Full desktop RAW development suite.
- Cloud photo backup or social network.
