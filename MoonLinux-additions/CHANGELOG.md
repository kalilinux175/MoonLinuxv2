# Changelog

All notable changes to MoonLinux are recorded here.
Format based on [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

### Added
- ISO build system based on Arch's `archiso`: `build.sh`, `make-moon-iso.sh`, `run-in-window.sh`.
- `iso/` profile overlay: KDE Plasma 6 + SDDM autologin live session, NetworkManager, Bluetooth, PipeWire, zsh + starship.
- MoonLinux branding in the ISO: os-release, hostname, login/boot menus, wallpapers, logo, first-login theming.
- GitHub Actions workflow `build-iso.yml` that builds the ISO and publishes a Release when a `v*` tag is pushed.
- `docs/BUILD-GUIDE.md`.

### Changed
- `.gitignore` now ignores build output (was a Google App Engine template).
- Config files in `config/` have valid `#` comments; fixed an unterminated quote in `panel-layout.conf`.
- Image files that were JPEG/WebP with a `.png` name are now real PNGs.
- Renamed `splash/ boot-splash.png` (leading space), `startup-bsckground.png`, and `boot-setting.conf` to match the README.
- Panel mockup screenshots moved from `config/desktop/panels/` to `docs/design-reference/`.

## [0.1.0] - 2026-12
- Initial repository: branding assets, desktop/boot/display/user configuration drafts.
