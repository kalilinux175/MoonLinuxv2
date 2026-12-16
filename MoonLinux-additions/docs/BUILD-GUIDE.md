# MoonLinux ISO Build Guide

MoonLinux is built on **Arch Linux** using Arch's official ISO tool, `archiso`
(your config files already use `pacman`, so this matches your design). The build
script takes the official `releng` profile, adds the packages in `iso/packages.moon`,
overlays the files in `iso/overlay/`, adds your branding from `MoonLinux_karnel/images/`
and your `config/`, and runs `mkarchiso`.

Result: a **live ISO** that boots straight into KDE Plasma as user `moon` (no password).

## Option A - build on GitHub (no powerful PC needed)

One-time setup:

1. Push this repo to GitHub (see "Push the files" below).
2. Repo -> **Settings -> Actions -> General**:
   - Actions permissions: **Allow all actions and reusable workflows**
   - Workflow permissions: **Read and write permissions** -> Save

Build an ISO to test (not a public release):

1. Repo -> **Actions** tab -> **Build MoonLinux ISO** -> **Run workflow**.
2. Wait ~30-60 minutes. When it turns green, open the run and download the
   **moonlinux-iso** artifact (kept 14 days).

Publish a release (public download page):

```bash
git tag v0.1.0
git push origin v0.1.0
```

The workflow builds the ISO and creates **Releases -> MoonLinux v0.1.0** with the ISO
attached. GitHub limits each release file to 2 GiB, so a large ISO is split into
`.part00`, `.part01`... Users join them with `cat moonlinux-*.iso.part* > moonlinux.iso`
and check it with `sha256sum -c`.

Never commit the `.iso` itself to the repo (GitHub rejects files over 100 MB); `.gitignore` already blocks it.

## Option B - build on your own computer

Needs ~15 GB free disk, 8 GB RAM recommended.

```bash
# Kali / Debian / Ubuntu: install Docker once
sudo apt install docker.io
sudo usermod -aG docker "$USER"      # then log out and back in

./build.sh                            # builds inside an Arch container
```

On Arch Linux itself: `./build.sh` runs natively (uses `sudo`).

Output: `out/moonlinux-<date>-x86_64.iso` and a `.sha256` file.

## Test it (always do this before real hardware)

```bash
sudo apt install qemu-system-x86 ovmf   # Kali/Debian/Ubuntu
./run-in-window.sh                      # BIOS mode
./run-in-window.sh --uefi               # UEFI mode
```

Checklist: boots to the desktop - network works - wallpaper changes to the MoonLinux one
within ~10 seconds of first login - `sudo archinstall` starts.

## Write it to a USB stick

Use [Ventoy](https://www.ventoy.net) or balenaEtcher, or on Linux:

```bash
lsblk                                   # find the stick, e.g. /dev/sdX  (CHECK TWICE)
sudo dd if=out/moonlinux-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

## Push the files to GitHub

```bash
git clone https://github.com/kalilinux175/MoonLinux.v1.git
cd MoonLinux.v1
# unzip MoonLinux-additions.zip INTO this folder (overwrite when asked), then:
bash tools/apply-fixes.sh
git add -A
git commit -m "Add ISO build system and GitHub Actions workflow"
git push
```

## What works now vs. what is still to do

Works in v0.1 (once the first build succeeds): live ISO, KDE Plasma 6 (Wayland), MoonLinux
name/branding in boot menu and `os-release`, MoonLinux wallpaper, NetworkManager, Bluetooth,
PipeWire audio, Firefox and basic apps, `archinstall` for installing from a terminal.

Not done yet (these appear in your config files but need real work):

| Item in your config | Status |
| --- | --- |
| Floating top bar + bottom dock (`panel-layout.conf`) | Stock Plasma panel is used. Needs a Plasma look-and-feel package with a layout script. |
| `moon-term`, `lunar-files`, `moon-pkg`, `moon-compositor` | These programs don't exist. ISO uses Konsole, Dolphin, pacman, KWin. |
| `linux-moon-zen` kernel | Not built. ISO uses Arch's stock `linux` kernel. |
| `moon-eclipse-plymouth` boot splash | Theme not created; Plymouth is not set up in the live ISO. |
| `Moon-Obsidian-Dark` GTK theme, `Lunar-Papirus-Dark` icons | Not created. Breeze Dark is used. |
| `Bibata-Modern-Ice` cursor | Not in the official repos (AUR only). Breeze cursor is used. |
| Graphical installer | Not included (Calamares is AUR-only). Use `sudo archinstall` for now. |
| Wallpapers are 640x360 | Too small for a 1080p screen; replace with 1920x1080 or 3840x2160 images. |

## Troubleshooting

- **"these packages were not found"**: a package name in `iso/packages.moon` is wrong/renamed. Fix the name listed.
- **Build fails with "no space left"**: free 15+ GB (locally) - on GitHub the workflow already frees space.
- **Black screen in QEMU**: try `./run-in-window.sh` without `--uefi`, or give it more RAM: `RAM_MB=6144 ./run-in-window.sh`.
- **Desktop doesn't start (Wayland)**: switch SDDM to X11 by editing `iso/overlay/airootfs/etc/sddm.conf.d/10-moonlinux.conf`
  (remove the `[Wayland]` block, set `DisplayServer=x11`, `Session=plasmax11`) and add `xorg-server` and `plasma-x11-session` to `iso/packages.moon`.
