# =============================================================================
# MoonLinux extra packages (added on top of the official archiso "releng" list)
# One package (or package group) per line. Comments start with #.
# make-moon-iso.sh checks every name exists before building and lists any typos.
# =============================================================================

# --- KDE Plasma 6 desktop ----------------------------------------------------
plasma-desktop
plasma-pa
plasma-nm
plasma-systemmonitor
powerdevil
bluedevil
kscreen
kinfocenter
kde-gtk-config
breeze-gtk
xdg-desktop-portal-kde
xdg-desktop-portal-gtk
sddm
sddm-kcm
kdeplasma-addons

# --- Apps (defaults from config/settings/application-settings.conf) ----------
konsole
dolphin
kate
ark
gwenview
okular
spectacle
firefox
mpv
imv
zathura
zathura-pdf-mupdf
micro

# --- Audio / network / bluetooth --------------------------------------------
pipewire
pipewire-alsa
pipewire-pulse
wireplumber
networkmanager
bluez
bluez-utils

# --- Shell -------------------------------------------------------------------
zsh
zsh-completions
starship
sudo
git

# --- Fonts (user-settings.conf: Inter + JetBrainsMono Nerd) ------------------
inter-font
ttf-jetbrains-mono-nerd
noto-fonts
noto-fonts-emoji

# --- Graphics / VM friendliness ----------------------------------------------
mesa
vulkan-radeon
vulkan-intel
qemu-guest-agent
spice-vdagent

# --- Extras ------------------------------------------------------------------
flatpak
