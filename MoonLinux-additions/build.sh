#!/usr/bin/env bash
# =============================================================================
# build.sh - main MoonLinux build entry point
#
# Works on ANY Linux that has Docker (Kali, Ubuntu, Debian, Fedora...) or on
# Arch Linux directly. The ISO itself is always built with Arch's archiso, so on
# non-Arch systems this script runs the build inside an Arch Linux container.
#
# Usage:
#   ./build.sh               auto: native on Arch, Docker everywhere else
#   ./build.sh --docker      force the Docker build
#   ./build.sh --native      force native build (Arch Linux only, needs sudo)
#   ./build.sh --prepare-only  only generate build/profile, do not build the ISO
#
# Output: out/moonlinux-<date>-x86_64.iso  (+ .sha256)
# =============================================================================
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE=auto
PASS=()

die() { printf '\033[1;31m[build] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
log() { printf '\033[1;34m[build]\033[0m %s\n' "$*"; }

for arg in "$@"; do
  case "$arg" in
    --docker) MODE=docker ;;
    --native) MODE=native ;;
    -h | --help) sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) PASS+=("$arg") ;;
  esac
done

if [[ $MODE == auto ]]; then
  if [[ -f /etc/arch-release ]]; then MODE=native; else MODE=docker; fi
fi

# disk space: a KDE ISO build needs roughly 15 GB free
free_gb=$(df -P --output=avail -BG "$REPO" | tail -n1 | tr -dc '0-9')
if [[ -n "$free_gb" && "$free_gb" -lt 15 ]]; then
  log "WARNING: only ${free_gb} GB free here; the build needs about 15 GB"
fi

case "$MODE" in
  native)
    [[ -f /etc/arch-release ]] || die "--native only works on Arch Linux. Use ./build.sh --docker"
    if ! command -v mkarchiso >/dev/null; then
      log "Installing archiso"
      sudo pacman -S --needed --noconfirm archiso
    fi
    log "Native build"
    if [[ $EUID -eq 0 ]]; then
      bash "$REPO/make-moon-iso.sh" ${PASS[@]+"${PASS[@]}"}
    else
      sudo HOST_UID="$(id -u)" HOST_GID="$(id -g)" bash "$REPO/make-moon-iso.sh" ${PASS[@]+"${PASS[@]}"}
    fi
    ;;
  docker)
    command -v docker >/dev/null || die "Docker not found.
Install it (Kali/Debian/Ubuntu: sudo apt install docker.io && sudo usermod -aG docker \$USER, then log out/in),
or build on Arch Linux with ./build.sh --native"
    log "Docker build (archlinux:latest, privileged)"
    docker run --rm --privileged \
      -v "$REPO":/moonlinux \
      -w /moonlinux \
      -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
      -e WORK_DIR=/var/tmp/moonlinux-work -e OUT_DIR=/moonlinux/out \
      archlinux:latest \
      bash -c 'set -euo pipefail
               pacman -Syu --noconfirm --needed archiso
               bash ./make-moon-iso.sh "$@"' _ ${PASS[@]+"${PASS[@]}"}
    ;;
esac

log "Finished. Look in $REPO/out/"
