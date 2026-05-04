# Togu — privacy-first VPN client

Cross-platform desktop VPN client written in Flutter, powered by
[`sing-box`](https://sing-box.sagernet.org/) under the hood. The MVP targets
Windows first; the same Dart code base ships to macOS and Linux without
changes, and mobile platforms can be added later.

> Status: **MVP — full UI + base sing-box integration.**

## Features

- Customisable home dashboard (drag/drop widgets, ping orb, live speed graph,
  recent servers, IP panel, traffic summary)
- Full server list with country flags, search, region filters, auto-pick by
  ping, batch ping check
- Subscription manager — paste a URL or key, name auto-extracts from the
  panel headers (`profile-title`), traffic/expiry/usage parsed from
  `subscription-userinfo`. Auto-refresh interval per subscription.
- Real-time logs with level, source and period filters, copy & clear
- Settings: 16 accent swatches with live theme switching, dark/light/auto,
  density, language, kill-switch, DNS-leak protection, IPv6 block, TUN mode,
  bypass for local/RU/CN traffic, MTU, auto-start, tray, telemetry opt-out
- All settings are persisted to `SharedPreferences` and survive restarts
- Supports VLESS, VMess, Trojan, Shadowsocks, Hysteria, Hysteria2, TUIC,
  Reality and WireGuard via the bundled sing-box binary
- TUN mode without admin elevation (Wintun on Windows after one-time driver
  install)

## Tech stack

- Flutter 3.24.5+, Dart 3.5+
- `flutter_riverpod` for state management
- `fl_chart` for the speed graph
- `country_flags` for flag rendering
- `shared_preferences` for persistence
- `sing-box` (external binary) for the VPN data plane

## Getting started

```bash
flutter pub get
flutter run -d windows         # or -d linux / -d macos
```

For protocol support drop a `sing-box(.exe)` binary next to the app
executable, or have it on `PATH` for development. Without it the UI runs in
demo mode (the connect button still toggles state and the speed graph still
animates so the design can be reviewed).

## Project layout

```
lib/
├─ app/theme/        — colors, design tokens, ThemeData builders
├─ models/           — Server, Subscription, Settings, LogEntry, …
├─ services/         — sing-box runner, parser, ping, IP info, storage
├─ state/providers.dart  — Riverpod providers
├─ widgets/          — shared widgets (PingOrb, SpeedChart, FlagChip, …)
├─ screens/          — Home, Servers, Subscriptions, Logs, Settings
└─ main.dart
```

## License

To be determined.
