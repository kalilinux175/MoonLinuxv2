#!/usr/bin/env bash
# =============================================================================
# run-in-window.sh - boot a MoonLinux ISO in a QEMU window (safe testing)
#
# Usage:
#   ./run-in-window.sh                 boots the newest ISO in out/
#   ./run-in-window.sh path/to/x.iso   boots a specific ISO
#   ./run-in-window.sh --uefi          boot in UEFI mode (needs OVMF firmware)
#
# Environment: RAM_MB=4096  CPUS=2
# Install QEMU: Debian/Ubuntu/Kali: sudo apt install qemu-system-x86 ovmf
#               Arch: sudo pacman -S qemu-desktop edk2-ovmf
# =============================================================================
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAM_MB="${RAM_MB:-4096}"
CPUS="${CPUS:-2}"
UEFI=0
ISO=""

die() { printf '\033[1;31m[run] ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
log() { printf '\033[1;34m[run]\033[0m %s\n' "$*"; }

for arg in "$@"; do
  case "$arg" in
    --uefi) UEFI=1 ;;
    -h | --help) sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) ISO="$arg" ;;
  esac
done

if [[ -z "$ISO" ]]; then
  ISO="$(ls -t "$REPO"/out/moonlinux-*.iso 2>/dev/null | head -n1 || true)"
fi
[[ -n "$ISO" && -f "$ISO" ]] || die "no ISO found. Build one first with ./build.sh, or pass the path."
command -v qemu-system-x86_64 >/dev/null || die "qemu-system-x86_64 not found (see install hints: ./run-in-window.sh --help)"

ARGS=(-name MoonLinux -m "$RAM_MB" -smp "$CPUS"
  -cdrom "$ISO" -boot d
  -device virtio-vga
  -device qemu-xhci -device usb-tablet
  -nic "user,model=virtio-net-pci")

if [[ -r /dev/kvm && -w /dev/kvm ]]; then
  ARGS+=(-enable-kvm -cpu host)
else
  log "No KVM access - it will work but be slow (is virtualization enabled? are you in the 'kvm' group?)"
  ARGS+=(-cpu max)
fi

TMPVARS=""
if ((UEFI)); then
  code=""; vars=""
  for c in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd \
    /usr/share/edk2/x64/OVMF_CODE.4m.fd /usr/share/edk2/x64/OVMF_CODE.fd \
    /usr/share/edk2/ovmf/OVMF_CODE.fd; do
    [[ -f "$c" ]] && { code="$c"; break; }
  done
  for v in /usr/share/OVMF/OVMF_VARS_4M.fd /usr/share/OVMF/OVMF_VARS.fd \
    /usr/share/edk2/x64/OVMF_VARS.4m.fd /usr/share/edk2/x64/OVMF_VARS.fd \
    /usr/share/edk2/ovmf/OVMF_VARS.fd; do
    [[ -f "$v" ]] && { vars="$v"; break; }
  done
  [[ -n "$code" && -n "$vars" ]] || die "OVMF firmware not found (install 'ovmf' / 'edk2-ovmf')"
  TMPVARS="$(mktemp --suffix=.fd)"
  trap '[[ -n "$TMPVARS" ]] && rm -f "$TMPVARS"' EXIT
  cp "$vars" "$TMPVARS"
  ARGS+=(-drive "if=pflash,format=raw,readonly=on,file=$code" -drive "if=pflash,format=raw,file=$TMPVARS")
  log "UEFI mode"
else
  log "BIOS mode (use --uefi to test UEFI)"
fi

log "Booting $ISO with ${RAM_MB} MB RAM, ${CPUS} CPUs"
qemu-system-x86_64 "${ARGS[@]}" -display gtk 2>/dev/null || qemu-system-x86_64 "${ARGS[@]}" -display sdl
