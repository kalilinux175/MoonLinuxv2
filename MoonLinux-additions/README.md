# 🌙 MoonLinux

### A Custom Linux Operating System

\<p align="center">
&#x20; \*\*A new Linux experience. Built from the ground up.\*\*
\</p>

MoonLinux is an experimental custom Linux operating system project focused on desktop customization, graphical interface development, system configuration, Linux integration, and custom operating system development.

The project aims to create a personalized Linux environment with its own identity, desktop appearance, system tools, visual assets, and ISO build process.

---

## 🌌 About MoonLinux

MoonLinux is designed to provide a customized desktop experience built around Linux technologies.

The project includes custom graphical assets, desktop configuration, KDE Plasma integration, build automation, and an experimental ISO generation workflow.

The long-term goal is to develop MoonLinux into a complete, installable Linux distribution with a recognizable interface and independent project identity.

### Project Information

| Information         | Details                     |
| ------------------- | --------------------------- |
| Project Name        | MoonLinux                   |
| Project Type        | Custom Linux OS             |
| Desktop Environment | KDE Plasma                  |
| Kernel              | Linux (planned integration) |
| Main Language       | Bash / Shell                |
| Build System        | Custom Bash scripts         |
| Development Status  | Experimental                |
| Version             | 0.1.0                       |
| Developer           | Elijah Atienza              |
| Company             | TokemekiAi                  |
| Position            | CEO                         |
| Organization        | The Shadow Group            |
| License             | See LICENSE                 |

---

## ✨ Main Features

### 1. Custom Desktop Environment

- Customized KDE Plasma desktop.
- Personalized desktop layouts.
- Custom taskbar and panel configuration.
- Custom application launcher appearance.
- Desktop icons and widgets.
- Personalized system menus.
- Custom wallpaper and branding.

### 2. MoonLinux Visual Identity

- Original MoonLinux logo.
- Custom boot splash screen.
- Personalized login screen.
- Custom icons and graphical resources.
- Desktop wallpapers.
- MoonLinux color schemes.
- Consistent system-wide visual design.

### 3. System Configuration

- Custom desktop settings.
- Linux system configuration.
- Environment customization.
- Startup configuration.
- User interface configuration.
- Custom system scripts.

### 4. ISO Build System

MoonLinux includes an experimental ISO generation workflow.

Planned capabilities:

- Automated build preparation.
- System configuration integration.
- Custom graphical asset integration.
- ISO filesystem preparation.
- Bootable ISO generation.
- Testing through virtual machines.

### 5. Window Testing

The project includes a window-based launch script intended to help test the MoonLinux environment without immediately installing it on physical hardware.

---

## 📁 Repository Structure

```text
MoonLinux/
│
├── MoonLinux_karnel/
│   │
│   ├── images/
│   │   ├── logo/
│   │   ├── wallpaper/
│   │   ├── splash/
│   │   └── icons/
│   │
│   ├── GUI/
│   │   ├── desktop/
│   │   ├── taskbar/
│   │   ├── launcher/
│   │   └── themes/
│   │
│   └── README.md
│
├── config/
│   ├── desktop/
│   ├── themes/
│   ├── system/
│   └── settings/
│
├── iso/                  (archiso overlay + package list)
├── docs/
├── tools/
├── .github/workflows/build-iso.yml
├── build.sh
├── run-in-window.sh
├── make-moon-iso.sh
│
├── README.md
├── LICENSE
├── CHANGELOG.md
└── .gitignore
```

**Folder descriptions:**

| Directory / File    | Purpose                                               |
| ------------------- | ----------------------------------------------------- |
| `MoonLinux_karnel/` | Main MoonLinux project assets and interface resources |
| `images/`           | Logos, wallpapers, splash screens and icons           |
| `GUI/`              | Graphical interface and desktop customization         |
| `config/`           | System and desktop configuration files                |
| `build.sh`          | Main build automation script                          |
| `run-in-window.sh`  | Window-based testing and launch script                |
| `make-moon-iso.sh`  | Experimental ISO generation script                    |
| `CHANGELOG.md`      | Project update history                                |
| `LICENSE`           | Project licensing information                         |

*Note: These directories describe the intended organization. Create them as needed.*

---

## 🖥️ System Requirements

Suggested development environment:

| Component        | Requirement                    |
| ---------------- | ------------------------------ |
| Operating System | Linux                          |
| Architecture     | x86_64                         |
| RAM              | 4 GB minimum, 8 GB recommended |
| Storage          | 30 GB recommended              |
| Desktop          | KDE Plasma                     |
| Shell            | Bash                           |
| Git              | Required                       |
| Virtualization   | QEMU/KVM recommended           |
| Build privileges | Depends on the build method    |

Actual requirements will depend on the selected Linux base, kernel, desktop packages, and ISO build process.

---

## 🚀 Quick Start - Build the ISO

```bash
git clone https://github.com/kalilinux175/MoonLinux.v1.git
cd MoonLinux.v1
./build.sh              # builds inside an Arch Linux container (needs Docker)
./run-in-window.sh      # boots the ISO in QEMU
```

Or let GitHub build it for you: **Actions -> Build MoonLinux ISO -> Run workflow**,
or push a tag such as `v0.1.0` to publish a Release. Full details, current limits and
roadmap: [docs/BUILD-GUIDE.md](docs/BUILD-GUIDE.md).

---

## ⚙️ Installation & Setup

### Step 1 — Install Git

For Debian / Ubuntu / Kali Linux:

```bash
sudo apt update
sudo apt install git
```

### Step 2 — Clone MoonLinux

```bash
git clone https://github.com/kalilinux175/MoonLinux.v1.git
```

### Step 3 — Enter the Project

```bash
cd MoonLinux.v1
```

### Step 4 — Give Scripts Permission

```bash
chmod +x build.sh
chmod +x run-in-window.sh
chmod +x make-moon-iso.sh
```

### Step 5 — Review Project Files

```bash
ls -la
```

---

## 🔨 Building MoonLinux

The project contains three main scripts.

### Build Script

```bash
./build.sh
```

Purpose:

- Prepare the development environment.
- Execute the configured build process.
- Integrate project configuration.
- Prepare the MoonLinux environment.

### Window Testing

```bash
./run-in-window.sh
```

Purpose:

- Launch the testing environment.
- Test graphical interface components.
- Check desktop appearance.
- Assist with development and debugging.

### ISO Generation

```bash
./make-moon-iso.sh
```

Purpose:

- Prepare the ISO build environment.
- Integrate the required system files.
- Generate the MoonLinux installation image.

**Important:** These are the intended script roles. Their actual capabilities depend on their implementation. A bootable ISO requires a Linux root filesystem, kernel, initramfs, bootloader, and correctly configured ISO filesystem.

---

## 🖥️ Desktop Environment

MoonLinux is planned around KDE Plasma.

### Desktop Customization Goals

- Custom MoonLinux taskbar.
- Personalized application launcher.
- Custom system tray.
- Custom window decorations.
- MoonLinux icon theme.
- Custom cursor theme.
- Custom color scheme.
- Personalized desktop widgets.
- Custom splash and login experience.

### Visual Identity

The MoonLinux interface is intended to use a consistent visual identity across the desktop, boot screen, login screen, and system tools.

---

## 🔐 Security & Privacy

MoonLinux development follows these principles:

- Respect user privacy.
- Do not collect personal information without consent.
- Avoid hidden background data collection.
- Do not include unauthorized remote access.
- Keep installation and system modification scripts transparent.
- Provide clear warnings before destructive operations.
- Encourage users to review scripts before execution.
- Use trusted software repositories.

MoonLinux is an experimental project and should be tested in a virtual machine before being installed on a primary computer.

---

## 🧪 Testing

Recommended testing environments:

- QEMU/KVM
- VirtualBox
- VMware

Testing checklist:

- [ ] System boots successfully.
- [ ] Kernel loads correctly.
- [ ] Desktop environment starts.
- [ ] KDE Plasma works correctly.
- [ ] Taskbar displays correctly.
- [ ] Application launcher works.
- [ ] System configuration loads.
- [ ] Network connectivity works.
- [ ] ISO boots in a virtual machine.
- [ ] Installation process works.

---

## 🛠️ Development Roadmap

### Phase 1 — Foundation

- [ ] Create MoonLinux project structure.
- [ ] Establish project identity.
- [ ] Select Linux base distribution.
- [ ] Configure kernel and boot process.
- [ ] Establish root filesystem.

### Phase 2 — Desktop Development

- [ ] Select KDE Plasma.
- [ ] Create custom MoonLinux taskbar.
- [ ] Customize application launcher.
- [ ] Create system-wide themes.
- [ ] Integrate custom icons and wallpapers.
- [ ] Configure login screen.

### Phase 3 — System Integration

- [ ] Integrate system configuration.
- [ ] Configure system services.
- [ ] Add essential applications.
- [ ] Configure networking.
- [ ] Configure user management.

### Phase 4 — ISO Development

- [ ] Implement build automation.
- [ ] Implement ISO generation.
- [ ] Configure bootloader.
- [ ] Configure live boot.
- [ ] Test virtual machine boot.
- [ ] Test installation.

### Phase 5 — Release

- [ ] Finalize desktop experience.
- [ ] Complete system testing.
- [ ] Prepare documentation.
- [ ] Publish first ISO release.
- [ ] Publish installation instructions.

---

## 🤝 Contributing

Contributions are welcome.

You can help improve MoonLinux through:

- Bug reports.
- Feature suggestions.
- Desktop customization.
- Shell script improvements.
- Documentation.
- Testing and debugging.

When contributing, please:

1. Keep code readable.
2. Test changes before submitting.
3. Document new features.
4. Avoid unauthorized system modifications.
5. Explain changes clearly in pull requests.

---

## 📜 License

MoonLinux is distributed under the license specified in the repository's LICENSE file.

Third-party software, themes, icons, and other resources remain subject to their respective licenses.

---

## 📢 Disclaimer

MoonLinux is an independent experimental Linux operating system project.

It is not an official distribution of Kali Linux, Debian, Arch Linux, or KDE.

All third-party trademarks and software remain the property of their respective owners.

Use development and installation scripts responsibly. Always back up important files before performing system-level operations.

---

## 🌙 About the Developer

**Elijah Atienza**

Founder / CEO of TokemekiAi

Organization: The Shadow Group

Developer of MoonLinux.

---

\<p align="center">

**MOONLINUX**

*A different Linux experience.*

Developed by **Elijah Atienza**

**TokemekiAi | The Shadow Group**

© 2026 MoonLinux Project. All rights reserved.

\</p>
