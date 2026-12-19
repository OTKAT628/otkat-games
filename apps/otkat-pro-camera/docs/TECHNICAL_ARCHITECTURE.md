# Technical Architecture

## Shared principles
A shared product design and capability vocabulary, with platform-specific capture adapters. The UI must render from reported capabilities rather than assumed hardware.

## Android
- Kotlin application.
- Android Camera2 API is the authoritative low-level capture interface.
- Enumerate camera IDs and inspect CameraCharacteristics for facing, focal lengths, sensor size, flash, zoom, hardware level, capabilities, ISO range, exposure-time range, exposure compensation, focus-distance range, and available output formats.
- Preview through a camera output Surface.
- Capture through ImageReader; persist using MediaStore.
- For manual sensor mode, set CONTROL_MODE_OFF / appropriate AE/AWB/focus controls only when supported. Automatic mode remains available as a safe fallback.
- DNG output through DngCreator only when RAW_SENSOR is advertised.
- Keep capture session and camera lifecycle tied to Activity lifecycle; close camera/session/readers on pause/destroy.
- Use bounded background executor for camera and image processing.

## Windows / browser
- Installable PWA using getUserMedia for camera preview and Canvas/WebCodecs or supported browser APIs for image processing/export.
- Inspect MediaTrackCapabilities / MediaTrackSettings where available.
- Browser support for manual exposure, ISO and focus is inconsistent and browser/driver dependent. UI must disclose unavailable controls and only apply constraints actually supported.
- A future Windows native adapter may use Media Foundation or Windows Camera APIs if a browser companion proves insufficient.

## Filters
- Non-destructive profile parameters represented as data.
- Preview and export share the same transform definition where possible.
- Preserve the original image by default; store edited output separately.
- Start with CPU Canvas/Bitmap transforms; optimize to GPU shaders only after profiling.

## Future platform adapters
Define a capability interface for camera inventory, preview, focus, exposure, white balance, flash, zoom, formats, and capture. Implement each platform independently. A control is visible/enabled only when the adapter reports support.

## Security and reliability
- Runtime permission checks.
- No network permission in the initial camera-only Android MVP unless a later feature needs it.
- Validate file destinations and use MediaStore/scoped storage.
- Never store credentials or upload user photos by default.
