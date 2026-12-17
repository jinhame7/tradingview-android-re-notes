# TradingView Android 1.20.87.2.1002610 — Security Audit (static)

Scope: static only — manifest, resources, full jadx decompile of all 8 DEX files. Not installed, not run, no traffic capture, no dynamic testing. Severity is static-evidence based; anything runtime-dependent is marked unknown.

## Findings

1. **No certificate pinning (measured).** Network security config contains only `debug-overrides` trusting user CAs in debug builds. `CertificatePinner` exists only inside the OkHttp library itself; zero references in TradingView code across the full decompile. Cleartext traffic is not enabled. Impact: standard TLS trust only; a user-installed CA (or MDM profile) can intercept in release builds only if the device trusts it system-wide — normal Android behavior, not a vulnerability by itself.
2. **ExportedFileProvider is exported in manifest but forced non-exported at runtime (measured).** Manifest: `exported=true`, `grantUriPermissions=true`, paths limited to cache `log/` and `crashes/`. Decompiled `attachInfo` catches an exception, sets `info.exported=false`, and re-calls super — so other apps cannot reach it at runtime. Residual risk: log/crash files in cache may contain sensitive data if shared by the app itself; contents unknown without running it.
3. **Broker OAuth deep link validates strictly (measured).** `tradingview://broker-oauth/callback` handler requires host exactly `broker-oauth` (case-insensitive) and path exactly `/callback` or `/callback/` (`BrokerOAuthCallbackAddressEntity`). Whether state/nonce/PKCE are verified in the full flow was not traced end-to-end — unknown, not claimed vulnerable.
4. **Exported surface (measured).** RootActivity (deep links `*.tradingview.com`, `tradingview.com`, `tradingview://broker-oauth`), Compose PreviewActivity (tooling activity shipped exported — low risk, information disclosure of UI previews at most), NotificationSettingsReceiver, plus Google/AndroidX components. 21 permissions; no location/contacts/SMS/camera/mic/accessibility/overlay/install-packages. `allowBackup=false`, not debuggable.
5. **Session storage is encrypted (measured).** Cookies via `CookiesPreferenceManager` with Android Keystore-backed keys (`KeystoreDataKeyProvider`). Good practice; exact cipher parameters not audited.
6. **WebView JS bridges (measured presence, behavior partially unknown).** `addJavascriptInterface` bridges in chart and symbol-info WebViews (`WebSession`, `FeatureSetJsInterface`, `ClipboardJsInterface`). Risk depends on which URLs can load into those WebViews; URL allowlisting was not fully traced — unknown.
7. **No root/Frida/Xposed detection found in app code (measured grep).** Play Integrity is used at sign-up instead. Tamper resistance relies on server-side account checks.
8. **Tracker load (measured).** Snowplow (1,055 files), Firebase Analytics/Crashlytics/Perf, ads SDKs with AD_ID + AdServices permissions in the original. The debloated mod removes the manifest-level ads/analytics components and permissions; Snowplow code remains in DEX.
9. **Signing (measured).** v2+v3, no v1; original cert SHA-256 `44f047fc…aed601` (CN=Android, O=Google Inc — Play app signing). Class names are not obfuscated; no packer. Reverse-engineering resistance is low by design choice, which is also why this audit was possible.

## Unknowns (not tested)

Runtime deep-link handling beyond the broker callback, WebView URL allowlist, log/crash file contents, token refresh/expiry behavior, server-side rate limiting, and anything requiring an account or device.
