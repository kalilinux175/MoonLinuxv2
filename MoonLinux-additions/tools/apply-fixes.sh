#!/usr/bin/env bash
# One-time cleanup after you unzip the MoonLinux additions over your repo clone.
# It removes the OLD copies of files that were renamed/moved/fixed, and makes the
# scripts executable. Safe to run more than once.
#
#   cd MoonLinux.v1 && bash tools/apply-fixes.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

remove() {
  [[ -e "$1" ]] || return 0
  git rm -f -q -- "$1" 2>/dev/null || rm -f -- "$1"
  echo "removed old file: $1"
}

remove "MoonLinux_karnel/images/splash/ boot-splash.png"
remove "MoonLinux_karnel/images/splash/startup-bsckground.png"
remove "config/settings/boot-setting.conf"
remove "config/desktop/widgets/widgets"
for f in config/desktop/panels/*.jpg; do
  [[ -e "$f" ]] && remove "$f"
done

chmod +x build.sh make-moon-iso.sh run-in-window.sh tools/*.sh \
  iso/overlay/airootfs/usr/local/bin/*
echo "scripts marked executable"
echo
echo "Next:  git add -A && git commit -m 'Add ISO build system' && git push"
