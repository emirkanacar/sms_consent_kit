# Changelog

## 0.1.0-dev.1

- `tool/e2e.sh`: `m08_sender_in_contacts` records whether a sheet appears instead of failing; on a Samsung SM-S931B (Android 17) it does, unlike Google's documentation (EC-20).
- `tool/e2e.sh`: new `m07_no_play_services` scenario for devices without Play services (verified on an AOSP emulator).
- Phase 4 hardening: 1000-session leak checks in Kotlin (real receiver registry) and Dart, LeakCanary in the example debug build, `tool/e2e.sh` (adb-driven checks on the release build). Verified that R8 needs no consumer rules.
- Phase 3 ergonomics: `OtpExtractor` (`auto`, `digits`, `regex`, `keyword`, custom subclasses; amount/date/phone filtering, non-ASCII digits), `SmsConsentReceived.code`, `SmsConsentScope` (route awareness, `restart()`, `enabled`, `of` / `maybeOf`). `start` / `requestCode` take an `extractor`.
- Phase 2 Dart core: `SmsConsent` (`checkSupport`, `start`, `requestCode`, `cancel`), `SmsConsentSession` (state, events, a `result` that never throws), sealed `SmsConsentResult`, `SmsConsentOptions` (`ConflictPolicy`, `BackgroundPolicy`), Dart watchdog, `PigeonTransport` and `UnsupportedTransport`. The native engine now ignores a `cancel` that overtakes its `start`.
- Phase 1 Kotlin core: `SmsConsentEngine` session state machine (single active session, timeout clamped to 5 minutes, background policies, orphan timeout), `ConsentReceiver` (`RECEIVER_EXPORTED` + `SEND_PERMISSION`, stale-broadcast guard), `ConsentIntentGuard`, Pigeon host API wiring. New error code `launchFailed`.
- Plugin manifest declares a `<queries>` entry for Play Services (Android 11+ package visibility).
- Build: applies the Kotlin Gradle plugin only on AGP < 9, so consumer apps on AGP 8 compile.
- Build: on Kotlin Gradle plugin < 2.2, skips the metadata version check for this module (current Play Services jars carry Kotlin 2.3 metadata).
- Phase 0 skeleton: Pigeon schema (`pigeon/messages.dart`) and the generated Dart/Kotlin bridge.
- Android plugin skeleton (`SmsConsentPlugin`), minSdk 24.
- CI: format, analyze, tests, Pigeon freshness check, release APK, Kotlin tests, compatibility with older Flutter versions.
- Design documents: architecture, API, edge-case catalog, integration, security, test plan.
