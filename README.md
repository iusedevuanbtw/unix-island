# IslandPet

UNIX-themed Live Activity (`Dynamic Island`) widget for iOS. Shows your chosen distro/BSD mascot, terminal-style `neofetch` / `fastfetch` / `uname` output, and live on-device iPhone telemetry.

## Features
- **Live iPhone stats** via native Darwin APIs (no external server):
  - RAM usage (`host_statistics64`)
  - Local IP address (`en0` / `pdp_ip0`)
  - Battery level & system uptime
  - Device model, CPU/GPU specs, storage usage (expandable section via `⌄`)
- **Mascots & themes**: Linux distros, BSDs, Plan 9, macOS, plus custom image support (`PhotosPicker`).
- **Display modes**: `neofetch`, `fastfetch`, `uname`.
- **Interactive controls** right on the Dynamic Island: cycle mascots (`<` / `>`), expand hardware specs (`⌄` / `^`), refresh stats (`↻`).
- **Custom status line** (`$ ...`) and `user@host`.

## Requirements
- iPhone 14 Pro or newer (Dynamic Island)
- iOS 17+
- Sideloading tool: [SideStore](https://sidestore.io/) or [AltStore](https://altstore.io/)

## Installation
1. Download `IslandPet.ipa` from [Releases](../../releases/latest).
2. Install it via **SideStore** or **AltStore**.
3. Open **Settings → IslandPet** and make sure **Live Activities** are enabled.
4. Launch the app, pick a mascot, and swipe to the Home Screen.

## Building from source
The repo builds an unsigned `.ipa` automatically via GitHub Actions (`.github/workflows/` + XcodeGen). Push to `main` and grab the artifact from the Actions tab.

## Notes
- CPU/GPU names are mapped from `utsname` device identifiers (e.g. `iPhone15,2` → `A16 Bionic`).
- Background Live Activity updates are limited by iOS without paid APNs push tokens; tap `↻` on the island to refresh stats on demand.
