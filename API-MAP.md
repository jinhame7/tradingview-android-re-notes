# TradingView Android 1.20.87.2.1002610 — API / Protocol Map

Static analysis only (jadx 1.5.2, all 8 DEX files, 41,888 Java files, 105 decompile errors in library/obfuscated classes). No traffic was captured and the app was not run; endpoint purposes marked "inferred" are from host/feature naming, not observed requests.

## Transport stack (measured)

- HTTP: OkHttp + Cronet (`core/base/network/CronetInterceptor.java`), cookie-based session.
- Auth: `sessionid` cookie, `X-CSRFToken` and `X-Session-Nonce` headers, `X-Language`, custom `User-Agent`. No bearer-token Authorization header found in app code.
- Cookies stored via `feature/profile/impl/store/jar/CookiesPreferenceManager.java` with keystore-backed encryption (`keyvaluestorage/impl/encrypted/KeystoreDataKeyProvider.java`).
- Realtime: WebSocket, socket.io style — `wss://<host>/socket.io/websocket?client=mobile` (`core/base/model/Urls.java`, `SOCKET_PATH_TEMPLATE`); chart socket in `feature/webchart/implementation/network/socket/WebChartSocket.java`.
- API version prefix constant: `/api/v1/` (`Urls.API_VERSION`); quote snapshot path `/quote_cache_http/snapshot`.
- gRPC/protobuf libraries are bundled but no `ManagedChannel` usage was found in TradingView code (grep, full decompile); Retrofit also not found — networking is hand-rolled over OkHttp/Cronet.
- Play Integrity is integrated into sign-up (`feature/playintegrity/`, `feature/auth/impl/nativeauth/signup/`).

## Hosts (measured literals in code/BuildConfig)

| Host | Purpose (inferred from feature modules) |
|---|---|
| www.tradingview.com | Main site/API, pricing, account pages |
| data.tradingview.com | Chart/market data |
| mobile-data.tradingview.com | Mobile data API |
| mobile-sp.tradingview.com | Mobile service provider endpoints |
| quotes.tradingview.com | Quote streaming/snapshot |
| scanner.tradingview.com | Screener/scanner |
| symbol-search.tradingview.com | Symbol search |
| pricealerts.tradingview.com | Price alerts |
| pushstream.tradingview.com | Push/realtime stream |
| notifications.tradingview.com | Notifications |
| economic-calendar.tradingview.com | Economic calendar |
| info.tradingview.com | Symbol/company info |
| telemetry.tradingview.com | Telemetry |
| static.tradingview.com | Static assets |
| s3.tradingview.com / s3-symbol-logo.tradingview.com | Uploads, symbol logos |

## Feature modules (measured, `feature/` package)

aboutnews, ads, ageverification, alerts, alertslight, analytics, auth, banner, broker, brokers, chart, chartnativemenu, chips, community, country, deleteaccount, drawings, economic, following, gopro, ideas, image, indicators, js, languages, market, minds, nativechartfacade, news, notes, notification, onboarding, orderticket, playintegrity, pricescale, profile, pushstream, screener, settings, subscriptions, symbol, symbolscreen, tabs, theme, trading, twofactor, usersearch, watchlist, watchlistalerts, web, webchart, widgets.

Chart rendering is hybrid: native Compose UI + WebView chart (`assets/feature_chart_kotlin_js_client.js`, 370,974 bytes; `assets/pushstream_js_client.js`) with JS bridges (`core/js/standartwebview/WebSession.java`, `FeatureSetJsInterface`, `ClipboardJsInterface`, chart `ChartServiceImpl`).

## Analytics (measured)

Snowplow analytics is deeply integrated: 1,055 files reference it (`feature/analytics/api/snowplow/`), plus Firebase Analytics/Crashlytics/Perf registrars in the manifest (removed in the debloated mod; Snowplow code remains in DEX and its endpoint is assembled at runtime — no literal collector URL found).

## Client vs server enforcement (measured boundary)

Drawings, alerts, watchlists, and subscription state are account features synced to the server (`feature/drawings`, `feature/alerts`, `feature/subscriptions`, `feature/gopro`); limits are enforced server-side against the `sessionid` account, which is why a client patch cannot legitimately grant them.
