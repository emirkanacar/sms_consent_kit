# Changelog

## 1.0.0

First release.

- `SmsConsent`: `checkSupport`, `start`, `requestCode`, `cancel`. One active session at a time (`ConflictPolicy`), timeout up to 5 minutes, a Dart watchdog so every session ends.
- `SmsConsentSession`: state, events and a `result` that never throws.
- Sealed `SmsConsentResult`: `Received` (with the extracted `code`), `Denied`, `TimedOut`, `Cancelled`, `Unsupported`, `Failed`.
- `SmsConsentOptions` with `BackgroundPolicy` (default: show the consent sheet when the app returns within 30 s).
- `OtpExtractor`: `auto`, `digits`, `regex`, `keyword` and custom subclasses; ignores amounts, dates and phone numbers; handles non-ASCII digits.
- `SmsConsentScope`: listens only while its route is visible; `restart()`, `enabled`, `of` / `maybeOf`.
- Android: `RECEIVER_EXPORTED` receiver guarded by the Play services `SEND_PERMISSION`, consent intent validated before launch (Unsafe Intent safe), per-engine state, no orphan listeners after hot restart. minSdk 24; builds with AGP 8 and 9 and Kotlin 1.x and 2.x consumers. No R8 rules needed.
- Devices without Play services report `Unsupported(playServicesUnavailable)`; other platforms report `Unsupported(platform)`.
- Example app with a sign-in flow against a fake backend; `tool/e2e.sh` device checks.
