# Device Test Matrix

No physical-device tests have been performed yet.

For every test device record manufacturer/model, Android version, camera IDs, camera hardware level, supported capabilities, ISO range, exposure-time range, focal lengths, RAW support, and test date.

## Required test groups
1. Entry-level Android device with limited Camera2 support.
2. Mid-range phone with multiple rear cameras.
3. Flagship phone with manual sensor and RAW support.
4. Front camera.
5. Device with no manual sensor support (fallback behavior).
6. Windows laptop with built-in webcam in supported browsers.

## Scenarios
- First-run permission grant/deny/revoke.
- Open/close camera repeatedly and switch apps during preview.
- Switch every discovered camera ID.
- Verify ISO and shutter changes in captured EXIF and exposure result, not only UI labels.
- Verify unsupported values are disabled and never silently accepted.
- Test flash, autofocus, manual focus, zoom, rotation and low-light capture.
- Capture JPEG and RAW/DNG where supported; validate files open.
- Apply each filter and compare preview with exported image.
- Low storage, interrupted capture, app backgrounding, thermal throttling and camera-in-use errors.
- Windows browser constraints: confirm applied settings through track settings where available and mark unsupported controls.

## Release gate
No "ready to install" claim until a signed build is produced, installed, and the critical scenarios pass on physical hardware.
