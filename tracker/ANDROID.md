# Android build path

The web client is structured to be wrapped with Capacitor. After installing Node.js LTS and Android Studio:

1. From `tracker/frontend`, install packages: `npm install`.
2. Install Capacitor packages: `npm install @capacitor/core @capacitor/android` and `npm install -D @capacitor/cli`.
3. Build the client: `npm run build`.
4. Initialize/sync the Android project: `npx cap add android` (first time), then `npx cap sync android`.
5. Open Android Studio: `npx cap open android`.
6. Configure the production API URL before building a release APK. The API must be hosted over HTTPS; localhost on the developer PC is not a production server.

No APK has been generated or tested yet. A release build requires Android SDK/Studio, a reachable hosted backend, and device testing.
