# TradingView Debloated Mod — Build Report

Date: 2026-12-16. Base: TradingView 1.20.87.2.1002610 (versionCode 1002610)
from APKMirror .apkm bundle, original SHA-256
`f146b6d990cb93cf20be08deedf1064a3c38871a8b1511263cc49cd9ce451ce9`,
preserved read-only in `original/`.

## Deliverable

`tradingview-1.20.87.2-debloated-arm64.apk`, 110 MB, SHA-256
`6911ca5fda6c5a3449d9b12aff4ed88c8bbaf29c7493a2b50a587cc5361531cb`.
Single APK (arm64-v8a native libs merged from the split), same package
`com.tradingview.tradingviewapp`, same version, minSdk 26, targetSdk 36.

## Toolchain (installed in VM for this build)

Temurin JDK 21.0.13.1, Apktool 2.11.1, Android build-tools r35
(aapt2, zipalign, apksigner 0.9). Decode: `apktool d -s` (resources +
manifest, DEX kept raw). Rebuild: `apktool b` exit 0. Align:
`zipalign -f -p 4`, check passed. Sign: apksigner v2+v3, new keystore
`work/hame-mod.keystore` (alias hame-mod, kept for future updates of this
mod), certificate SHA-256
`a0e5621cc82e2d3e591ad81e11a4e54aa0f40e94d84fdf4b4d83e031cace2eb9`.
`apksigner verify --verbose`: Verifies, v2 true, v3 true.

## Changes (41 manifest changes, DEX untouched)

Removed permissions (4): AD_ID, ACCESS_ADSERVICES_AD_ID,
ACCESS_ADSERVICES_ATTRIBUTION, ACCESS_ADSERVICES_TOPICS.
Permissions 21 → 17.

Removed components (15): all `com.google.android.gms.ads.*` (AdActivity,
OutOfContextTestingActivity, NotificationHandlerActivity, AdService,
MobileAdsInitProvider), `analytics.*` (receiver + 2 services),
`measurement.*` (receiver + 2 services), Firebase
SessionLifecycleService, all datatransport services/receiver.
Activities 17 → 14, services 21 → 13, receivers 19 → 16, providers 5 → 4.

Removed meta-data/registrars: ads APPLICATION_ID and ads flags,
AD_SERVICES_CONFIG property, adservices uses-library, and Firebase
component registrars for analytics, perf, in-app-messaging, A/B testing,
crashlytics, sessions, datatransport.

Forced collection off: firebase_analytics_collection_enabled=false,
google_analytics_adid_collection_enabled=false,
google_analytics_ssaid_collection_enabled=false,
firebase_crashlytics_collection_enabled=false (was true),
firebase_performance_collection_enabled=false.

Kept deliberately: Firebase Messaging (price-alert push), Remote Config
(feature flags), Installations, billing, calendar, widgets, all
TradingView code and DEX byte-identical to original.

## Verification (static, MEASURED)

- aapt2 dump badging: package/version/min/target correct.
- Androguard re-parse of signed mod: 17 permissions, zero ad permissions,
  zero ads/analytics/measurement/datatransport/sessions components,
  FCM service present, v2+v3 signed.
- zipalign check passed; apksigner verify passed.
- NOT installed or run on a device. Runtime behavior is ASSUMED, not
  verified. First launch on Hame's phone is the real test; if anything
  crashes, logcat will name the missing component and it can be restored
  selectively.

## Install notes

Signature differs from Play's, so Android will refuse to install over the
Play version: uninstall TradingView first (this clears its local data;
account data is server-side), then install this APK. Play billing and
Play integrity checks may not work in a re-signed build. Updates must be
built with the same hame-mod keystore to install over this mod.
