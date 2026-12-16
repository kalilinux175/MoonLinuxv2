#!/usr/bin/env bash
# =============================================================================
# make-moon-iso.sh - generate the MoonLinux live ISO (archiso based)
#
# Runs on Arch Linux (or inside an Arch container - see build.sh) as root.
#
# What it does:
#   1. copies the official archiso "releng" profile as a base
#   2. appends MoonLinux packages        (iso/packages.moon)
#   3. overlays MoonLinux files          (iso/overlay/)
#   4. adds MoonLinux branding + config  (MoonLinux_karnel/images, config/)
#   5. brands the boot menus, sets the ISO name, enables services
#   6. runs mkarchiso and writes out/moonlinux-<version>-x86_64.iso + .sha256
#
# Usage:
#   sudo ./make-moon-iso.sh                 build the ISO
#   ./make-moon-iso.sh --prepare-only       only generate build/profile (no root)
#   sudo ./make-moon-iso.sh --skip-pkg-check
# =============================================================================
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELENG_DIR="${RELENG_DIR:-/usr/share/archiso/configs/releng}"
PROFILE_DIR="${PROFILE_DIR:-$REPO/build/profile}"
WORK_DIR="${WORK_DIR:-/var/tmp/moonlinux-work}"
OUT_DIR="${OUT_DIR:-$REPO/out}"

ISO_NAME="moonlinux"
ISO_VERSION="${ISO_VERSION:-$(date +%Y.%m.%d)}"
ISO_LABEL="MOONLINUX_$(date +%Y%m)"
HOME_URL="https://github.com/kalilinux175/MoonLinux.v1"

PREPARE_ONLY=0
SKIP_PKG_CHECK="${SKIP_PKG_CHECK:-0}"

log() { printf '\033[1;34m[moon]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[moon] WARNING:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m[moon] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --prepare-only) PREPARE_ONLY=1 ;;
    --skip-pkg-check) SKIP_PKG_CHECK=1 ;;
    -h | --help) usage; exit 0 ;;
    *) die "unknown option: $arg (try --help)" ;;
  esac
done

# ---------------------------------------------------------------------------
# 1. Base profile
# ---------------------------------------------------------------------------
[[ -d "$RELENG_DIR" ]] || die "archiso 'releng' profile not found at $RELENG_DIR.
This script must run on Arch Linux with the 'archiso' package installed.
On any other system use ./build.sh (it builds inside an Arch container)."

log "Preparing profile in $PROFILE_DIR"
rm -rf "$PROFILE_DIR"
mkdir -p "$(dirname "$PROFILE_DIR")"
cp -a "$RELENG_DIR" "$PROFILE_DIR"
AR="$PROFILE_DIR/airootfs"
[[ -f "$PROFILE_DIR/profiledef.sh" && -f "$PROFILE_DIR/packages.x86_64" && -d "$AR" ]] \
  || die "releng profile at $RELENG_DIR looks incomplete"

# ---------------------------------------------------------------------------
# 2. Packages
# ---------------------------------------------------------------------------
log "Adding MoonLinux packages"
PKGFILE="$PROFILE_DIR/packages.x86_64"
{
  echo
  cat "$REPO/iso/packages.moon"
} >>"$PKGFILE"
# strip comments/blank lines, drop duplicates but keep order
sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$PKGFILE" | awk '!seen[$0]++' >"$PKGFILE.tmp"
mv "$PKGFILE.tmp" "$PKGFILE"
log "Package list: $(wc -l <"$PKGFILE") entries"

if [[ "$SKIP_PKG_CHECK" != 1 ]] && command -v pacman >/dev/null 2>&1; then
  log "Checking every package exists in the Arch repositories"
  missing=()
  while read -r pkg; do
    pacman -Si "$pkg" >/dev/null 2>&1 || pacman -Sg "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done <"$PKGFILE"
  if ((${#missing[@]})); then
    die "these packages were not found in the sync databases: ${missing[*]}
Fix iso/packages.moon (or run 'pacman -Sy' first if the databases are empty)."
  fi
else
  warn "package check skipped"
fi

# ---------------------------------------------------------------------------
# 3. Overlay (airootfs/, syslinux/, ...)
# ---------------------------------------------------------------------------
log "Applying iso/overlay"
cp -a "$REPO/iso/overlay/." "$PROFILE_DIR/"
sed -i "s/@ISO_VERSION@/${ISO_VERSION}/g; s|@HOME_URL@|${HOME_URL}|g" \
  "$AR/etc/os-release" "$AR/etc/motd" "$AR/etc/issue"

# ---------------------------------------------------------------------------
# 4. Branding + MoonLinux config
# ---------------------------------------------------------------------------
log "Installing branding assets and /etc/moonlinux config"
IMG="$REPO/MoonLinux_karnel/images"
install -d "$AR/usr/share/moonlinux" "$AR/usr/share/backgrounds/moonlinux" \
  "$AR/usr/share/pixmaps" "$AR/etc/moonlinux"
cp -a "$IMG/logo" "$IMG/wallpaper" "$IMG/splash" "$IMG/icons" "$AR/usr/share/moonlinux/"
find "$AR/usr/share/moonlinux" -name '*.txt' -delete
cp "$IMG"/wallpaper/*.png "$AR/usr/share/backgrounds/moonlinux/"
cp "$IMG/logo/moonlinux-logo.png" "$AR/usr/share/pixmaps/moonlinux-logo.png"
cp "$IMG/logo/moonlinux-icon.png" "$AR/usr/share/pixmaps/moonlinux.png"
cp -a "$REPO/config/." "$AR/etc/moonlinux/"
find "$AR/etc/moonlinux" \( -name '*.txt' -o -name '*.jpg' \) -delete

# SDDM login screen background
install -d "$AR/usr/share/sddm/themes/breeze"
printf '[General]\nbackground=/usr/share/backgrounds/moonlinux/default-wallpaper.png\n' \
  >"$AR/usr/share/sddm/themes/breeze/theme.conf.user"

# ---------------------------------------------------------------------------
# 5. Services: KDE login + NetworkManager + Bluetooth + live-user setup
# ---------------------------------------------------------------------------
log "Enabling services"
SD="$AR/etc/systemd/system"
install -d "$SD/multi-user.target.wants" "$SD/bluetooth.target.wants"

# releng ships systemd-networkd/iwd; Plasma's network applet needs NetworkManager
rm -f "$SD/multi-user.target.wants/systemd-networkd.service" \
  "$SD/multi-user.target.wants/iwd.service" \
  "$SD/sockets.target.wants/systemd-networkd.socket" \
  "$SD/network-online.target.wants/systemd-networkd-wait-online.service"

ln -sf /usr/lib/systemd/system/sddm.service "$SD/display-manager.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$SD/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/NetworkManager-dispatcher.service "$SD/dbus-org.freedesktop.nm-dispatcher.service"
ln -sf /usr/lib/systemd/system/bluetooth.service "$SD/bluetooth.target.wants/bluetooth.service"
ln -sf /etc/systemd/system/moon-live-setup.service "$SD/multi-user.target.wants/moon-live-setup.service"

# ---------------------------------------------------------------------------
# 6. Boot menus + ISO identity + file permissions
# ---------------------------------------------------------------------------
log "Branding boot menus and setting ISO identity"
grep -rlE 'Arch Linux' "$PROFILE_DIR/syslinux" "$PROFILE_DIR/efiboot" "$PROFILE_DIR/grub" 2>/dev/null |
  xargs -r sed -i 's/Arch Linux/MoonLinux/g' || true

sed -i -E \
  -e "s|^iso_name=.*|iso_name=\"${ISO_NAME}\"|" \
  -e "s|^iso_label=.*|iso_label=\"${ISO_LABEL}\"|" \
  -e "s|^iso_publisher=.*|iso_publisher=\"MoonLinux <${HOME_URL}>\"|" \
  -e "s|^iso_application=.*|iso_application=\"MoonLinux Live Medium\"|" \
  -e "s|^iso_version=.*|iso_version=\"${ISO_VERSION}\"|" \
  "$PROFILE_DIR/profiledef.sh"
grep -q "^iso_name=\"${ISO_NAME}\"" "$PROFILE_DIR/profiledef.sh" \
  || die "could not set iso_name in profiledef.sh (archiso format changed?)"

# mkarchiso copies airootfs without file modes, so executables must be listed
{
  echo
  echo '# --- MoonLinux additions ---'
  echo 'file_permissions+=('
  for f in "$AR"/usr/local/bin/*; do
    [[ -f "$f" ]] && printf '  ["/usr/local/bin/%s"]="0:0:755"\n' "$(basename "$f")"
  done
  echo ')'
} >>"$PROFILE_DIR/profiledef.sh"
bash -n "$PROFILE_DIR/profiledef.sh" || die "generated profiledef.sh has a syntax error"

if ((PREPARE_ONLY)); then
  log "Profile ready: $PROFILE_DIR (prepare-only, no ISO built)"
  exit 0
fi

# ---------------------------------------------------------------------------
# 7. Build
# ---------------------------------------------------------------------------
[[ $EUID -eq 0 ]] || die "building needs root: sudo ./make-moon-iso.sh"
command -v mkarchiso >/dev/null || die "mkarchiso not found - install the 'archiso' package"

log "Building ISO (this takes a while)"
mkdir -p "$OUT_DIR"
rm -rf "$WORK_DIR"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

ISO="$(ls -t "$OUT_DIR/${ISO_NAME}"-*.iso 2>/dev/null | head -n1 || true)"
[[ -n "$ISO" && -f "$ISO" ]] || die "mkarchiso finished but no ISO was found in $OUT_DIR"
(cd "$OUT_DIR" && sha256sum "$(basename "$ISO")" >"$(basename "$ISO").sha256")

if [[ -n "${HOST_UID:-}" ]]; then
  chown -R "${HOST_UID}:${HOST_GID:-$HOST_UID}" "$OUT_DIR" "$REPO/build" 2>/dev/null || true
fi
rm -rf "$WORK_DIR"

log "Done: $ISO ($(du -h "$ISO" | cut -f1))"
log "Test it:  ./run-in-window.sh"
