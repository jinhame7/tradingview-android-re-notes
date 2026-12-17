# TradingView APK — Triage Report

Date: 2026-12-16. Analyst: Muse (EPHS rules, 2026 toolchain skill).
Verification level: static only. Not installed, not run on device, no
runtime claims. Decompilation (jadx) not yet done — VM has no JDK/jadx;
Androguard 4.1.4 used for manifest/DEX/certificate analysis.

## Source and preservation

- Source: APKMirror, latest stable at download time.
  https://www.apkmirror.com/apk/tradingview-inc/tradingview-track-all-markets/tradingview-track-all-markets-1-20-87-2-1002610-release/tradingview-track-all-markets-1-20-87-2-1002610-android-apk-download/
- Release date shown: 2026-11-20.
- Downloaded file: APK bundle (.apkm), base APK + 4 arch splits. No single
  universal APK offered for this version.
- Original preserved read-only:
  `~/workspace/tradingview-re/original/tradingview-1.20.87.2.1002610.apkm`
  54,747,288 bytes, SHA-256
  `f146b6d990cb93cf20be08deedf1064a3c38871a8b1511263cc49cd9ce451ce9`
- base.apk SHA-256
  `efe883a251ce9ef7d19fbe9838b176e43fe2ce35eba4ac8d6f8554fa216f1118`
- split_config.arm64_v8a.apk SHA-256
  `8a0c2996f541142fec50933684956fd2f79845ba2bf64cac1163e2a4b2f3a489`

## Fingerprint (MEASURED)

- Package: `com.tradingview.tradingviewapp`, app name TradingView.
- Version: 1.20.87.2.1002610, versionCode 1002610.
- minSdk 26 (Android 8.0), targetSdk 36, no maxSdk.
- Main activity: `com.tradingview.tradingviewapp.root.view.RootActivity`.
- ABIs in bundle: arm64-v8a, armeabi-v7a, x86, x86_64 (nodpi). Native code
  is negligible: arm64 split contains only
  `libandroidx.graphics.path.so` (10,096 B) and
  `libdatastore_shared_counter.so` (7,112 B). No app native logic.
- DEX: 8 files, 81,541,460 bytes total. 75,013 classes, 410,301 methods.
  Largest package `com.tradingview.tradingviewapp` (36,765 classes), then
  Google/AndroidX/Kotlin/Firebase/Compose. Class names are NOT obfuscated:
  real package and class names throughout (e.g. feature modules, widget
  modules). No packer stub, no encrypted payload assets observed.
- Framework: native Kotlin + Jetpack Compose (compose ui/foundation/
  material3/runtime), Room, WorkManager, Glance app widgets, Media3
  ExoPlayer, Glide/Picasso, gRPC, RxJava, coroutines. Charts run partly in
  WebView: `assets/feature_chart_kotlin_js_client.js` (370,974 B, Kotlin/JS),
  `assets/pushstream_js_client.js` (46,455 B), `assets/dark/index.html`,
  `assets/light/index.html`, empty `assets/chart.js`.
- Signing: v2 + v3, no v1. Certificate SHA-256
  `44f047fc6b34b0ba0c491f825bb4e43770d2bc941220d290a70f3a8467aed601`,
  subject/issuer CN=Android, O=Google Inc. (Play app-signing style cert as
  extracted from the bundle). Re-signing a modified build will break update
  installs and Play billing/integrity paths; any mod installs as a separate
  signed build, not an update.
- allowBackup=false, debuggable not set (false), cleartext not enabled,
  networkSecurityConfig present (resource @7F170009, contents not yet
  decoded — UNKNOWN whether certificate pinning is configured).

## Manifest surface (MEASURED)

- Permissions (21): INTERNET, ACCESS_NETWORK_STATE, POST_NOTIFICATIONS,
  FOREGROUND_SERVICE(+DATA_SYNC), WAKE_LOCK, VIBRATE, RECEIVE_BOOT_COMPLETED,
  READ/WRITE_CALENDAR, READ/WRITE_EXTERNAL_STORAGE (legacy), DETECT_SCREEN_CAPTURE,
  AdServices (AD_ID/ATTRIBUTION/TOPICS), BILLING, FCM RECEIVE,
  install-referrer, AD_ID. No location, contacts, SMS, microphone, camera,
  accessibility, overlay, or install-packages permission.
- Components: 17 activities, 21 services, 19 receivers, 5 providers.
  Most are Google/AndroidX/Firebase. TradingView's own: RootActivity,
  MessagingService, widget configuration activities and providers
  (watchlist, symbol, news), NotificationSettingsReceiver,
  ExportedFileProvider.
- Exported: RootActivity, Compose PreviewActivity (tooling, worth noting),
  3 services (Google sign-in revocation, Glance, WorkManager SystemJob),
  4 receivers (notification settings, FCM instance id, WorkManager
  diagnostics, profile installer), 1 provider (ExportedFileProvider —
  permission/grant behavior not yet audited).
- Deep links: schemes https/http/tradingview/content; hosts
  `*.tradingview.com`, `tradingview.com`, `broker-oauth`. Broker OAuth
  redirect surface exists and deserves a focused audit before any mod.

## Network indicators (MEASURED, strings only)

TradingView hosts found in DEX strings: data, mobile-data, mobile-sp,
quotes, scanner, symbol-search, pricealerts, pushstream, notifications,
telemetry, economic-calendar, info, static, s3, s3-symbol-logo,
recaptcha (all .tradingview.com). Full endpoint/auth/protocol mapping needs
jadx decompilation plus traffic capture; not claimed here.

## Assessment

This is a clean, unobfuscated, native Kotlin/Compose app with almost no
native code — one of the easiest possible RE targets. jadx will produce
readable code with real names; smali patching and Frida hooking are both
viable. The hard parts are server-side: account, subscription, quotes, and
alerts are enforced by TradingView's backend, so client patches change local
behavior and UI, not server entitlements.

## Not done / UNKNOWN

- Not installed or run; no device verification, no logcat, no traffic capture.
- No jadx decompilation yet (no JDK in VM; installable).
- Network security config contents and pinning: unknown.
- ExportedFileProvider grant behavior: not audited.
- API/auth protocol: only host-level indicators so far.

## Shortest next steps

1. Install JDK + jadx in the VM, decompile all 8 DEX, map feature modules.
2. Decode networkSecurityConfig; audit ExportedFileProvider and broker-oauth
   deep link.
3. Pick the outcome: API/protocol map, debloat/tracker removal mod,
   theme/name/icon mod, or Frida instrumentation plan for Hame's own account
   session — then patch/rebuild/sign/verify per pipeline.
