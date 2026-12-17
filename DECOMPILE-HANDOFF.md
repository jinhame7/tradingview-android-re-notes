# TradingView 1.20.87.2.1002610 — Decompile Handoff for бро

## What was decompiled (measured)

- Original: `tradingview-1.20.87.2.1002610.apkm`, SHA-256 `f146b6d990cb93cf20be08deedf1064a3c38871a8b1511263cc49cd9ce451ce9`, preserved read-only.
- Tool: jadx 1.5.2, JDK 21, `--no-res`, per-DEX (the single-job run timed out at 77%; per-DEX finished all 8).
- Result: 41,888 Java files, 307 MB, 19,006 files under `com/tradingview`, 105 decompile errors total across the 8 DEX files (mostly library classes; errored methods contain jadx fallback comments, bytecode remains the ground truth).
- Class names are NOT obfuscated — package structure is the real architecture: `feature/<name>/api|impl`, `core/`, `symbol/`, `chartnative/`.

## Reproduce it yourself (2 minutes, your machine)

```bash
# needs: JDK 17+, jadx 1.5.2 (https://github.com/skylot/jadx/releases), the .apkm
unzip tradingview-1.20.87.2.1002610.apkm -d bundle   # base.apk + splits
unzip bundle/base.apk 'classes*.dex' -d dex
for d in dex/classes*.dex; do
  n=$(basename "$d" .dex)
  jadx --no-res --threads-count 4 -d "jadx-dex/$n" "$d"
done
# resources/manifest:
apktool d -s bundle/base.apk -o apktool-out
```

That regenerates the exact tree I analyzed. I am not shipping the 307 MB decompiled source itself — it is TradingView's proprietary code; regenerating it locally from the APK you already have is the same result without me redistributing their source. Everything I learned from it is in `TRIAGE.md`, `API-MAP.md`, and `SECURITY-AUDIT.md`.

## Why it feels smooth — the parts worth copying as *techniques* (clean-room)

1. **Hybrid chart**: native Compose shell + WebView/canvas chart core. The chart itself is JS (`feature_chart_kotlin_js_client.js`) — smoothness comes from canvas rendering at display refresh, not native views. Your equivalent: Lightweight Charts (Apache-2.0) in a WebView, or a native Canvas chart in Compose.
2. **Streaming, not polling**: one WebSocket (`wss://…/socket.io/websocket?client=mobile`) pushes quotes/chart updates; UI updates are diffs. Your equivalent: any free WS feed (e.g. Binance public streams) + StateFlow diffing.
3. **Feature-module architecture**: every screen is `feature/<name>/api` + `impl`, lazy-loaded, Dagger-wired. Startup stays light because most code never loads. Your equivalent: same module split, Hilt/Koin.
4. **Compose everywhere + baseline profiles** (targetSdk 36, minSdk 26): list/chart screens are Compose with stable state hoisting; animations are spring-based, interruptible.
5. **Cache-first data**: Room + DataStore, quote snapshot endpoint for cold start, then WS deltas. Screens render instantly from cache, then reconcile.
6. **Cronet networking**: HTTP/3, connection pooling, cookie session. Your equivalent: OkHttp + Cronet is fine and free.

## Your build, suggested shape

Kotlin + Compose, package `com.hame.<yourapp>`, Lightweight Charts in WebView for the chart surface, unlimited local drawings stored in Room (no account), watchlist/alerts local-first, free public data sources or your own API keys in Settings. That gets you the smoothness and UX pattern at 95% feel with 0% copied code — publishable as open source under your name.
