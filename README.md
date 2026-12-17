# TradingView Android — Reverse Engineering Notes

Static reverse-engineering notes for TradingView Android **1.20.87.2.1002610** (`com.tradingview.tradingviewapp`), produced with jadx 1.5.2, Apktool, and Androguard.

**This repo contains no TradingView code, assets, or decompiled source.** It contains only original analysis notes, a class-name inventory, and instructions to reproduce the decompilation locally from an APK you obtained yourself. TradingView is a trademark of TradingView, Inc.; this project is not affiliated with or endorsed by them.

## Contents

- `TRIAGE.md` — fingerprint: package, SDK levels, DEX/class counts, signing, permissions, components, framework signals.
- `API-MAP.md` — hosts, transport stack (OkHttp/Cronet, cookie session, socket.io WebSocket), feature-module map.
- `SECURITY-AUDIT.md` — static audit: pinning, exported components, deep links, storage, WebView bridges, trackers, unknowns.
- `DECOMPILE-HANDOFF.md` — how the decompile was done, exact reproduce commands, and the clean-room techniques behind the app's smoothness.
- `MOD-REPORT.md` — debloated parallel-install mod build report (manifest-level tracker removal).
- `CLASS-INVENTORY.txt` — 19,006 class file paths under `com/tradingview` from the decompile, for navigation.
- `reproduce-decompile.sh` — regenerates the decompiled tree locally.

## License

MIT for the notes and scripts in this repository. The analyzed application remains the property of its owner.
