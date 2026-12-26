# Confirmed Project Decisions

This document records the confirmed technical and design decisions for the Debian XFCE project.

These decisions should not be changed without explicit approval.

## 1. Project Foundation

| Decision | Selection |
|---|---|
| Distribution | Debian Stable |
| Desktop environment | XFCE |
| Automation language | Bash |
| Interactive shell | Fish |
| Terminal emulator | Alacritty |
| Shell prompt | Starship |
| Repository | Public GitHub |
| License | MIT |
| Configuration deployment | File copying |
| Installation architecture | Modular scripts |

## 2. Installation Design

- One main installer coordinates independent modules.
- The installer supports one-line installation.
- System and user configurations are separated.
- Sudo is requested only when required.
- Installation is strict: any enabled operation failure stops execution.
- Modules should be idempotent.
- Existing configuration files are backed up before overwriting.
- No automatic reboot.
- Final verification is comprehensive.

### Confirmation behavior

Initial development setting:

`AUTO_CONFIRM=false`

Future unattended setting:

`AUTO_CONFIRM=true`

All safety checks remain active in both modes.

## 3. Desktop Appearance

| Component | Selection |
|---|---|
| GTK theme | Adwaita Dark |
| Icon theme | Papirus Dark |
| Wallpaper | Manually selected |
| Wallpaper management | XFCE native |
| Color system | Fixed colors |
| Dynamic wallpaper colors | Not used |
| Pywal | Prohibited |

### Fonts

| Purpose | Selection |
|---|---|
| Alacritty | Iosevka Nerd Font |
| Alacritty fallback | JetBrains Mono Nerd Font |
| Zed | JetBrains Mono |
| XFCE interface | Iosevka |
| GTK and Qt | Inter |
| General fallback | Noto Sans |
| Arabic | Noto Sans Arabic |

## 4. Desktop Layout

- Ultra-minimal desktop.
- No desktop icons.
- No desktop widgets.
- One slim bottom panel.
- One workspace.
- Compact window decorations.
- Thin borders.
- Subtle shadows.
- No automatic tiling.
- Custom keyboard shortcuts.
- Flexible monitor configuration.
- Comfortable mouse and touchpad defaults.

### Initial keyboard shortcuts

| Shortcut | Action |
|---|---|
| Super | Rofi |
| Super + E | Thunar |
| Super + Enter | Alacritty |
| Super + B | Firefox |
| Super + L | Screen lock |
| Super + Q | Close window |
| Super + F | Fullscreen |

## 5. Applications

| Category | Application |
|---|---|
| Browser | Firefox |
| File manager | Thunar |
| Application launcher | Rofi |
| Code editor | Zed |
| Terminal | Alacritty |
| Shell | Fish |
| Prompt | Starship |
| System monitor | btop |
| System information | Fastfetch |
| Media backend | mpv |
| Media GUI | Celluloid |
| Archive manager | Xarchiver |
| PDF viewer | Atril |
| Office | LibreOffice Writer and Calc |
| Screenshot | XFCE Screenshooter if present, otherwise Flameshot |
| Notifications | XFCE Notifications |
| Clipboard | XFCE Clipman |
| Screen locker | i3lock-color |
| Communication | Official Discord |

## 6. Audio, Networking and Bluetooth

### Audio

- PipeWire.
- WirePlumber.
- pipewire-pulse.
- Bluetooth audio integration.
- XFCE volume control.

### Networking

- NetworkManager.
- XFCE network applet.
- Wi-Fi, Ethernet and VPN support.

### Bluetooth

- BlueZ.
- Blueman.
- Bluetooth service.
- Blueman applet.
- PipeWire Bluetooth audio integration.

## 7. Development Tools

Install:

- Git.
- Node.js.
- npm.
- pnpm.
- Python 3.
- pip.
- Python virtual environments.
- build-essential.
- curl.
- wget.
- OpenSSH client.

Do not install:

- Flutter.
- Android Studio.
- Android SDK.
- Additional IDEs.
- Unrequested utilities.

## 8. Additional Utilities

Only:

- Fastfetch.
- btop.

Do not install unnecessary utilities such as ncdu, ripgrep, fd, fzf, bat, eza, zoxide or tldr.

## 9. Office Applications

Install only:

- LibreOffice Writer.
- LibreOffice Calc.

Avoid installing the LibreOffice metapackage if it introduces unwanted components.

## 10. System Configuration

- XFCE Power Manager.
- Clean GRUB boot.
- UFW firewall.
- Automatic security updates only.
- No automatic regular package updates.
- No automatic reboot.
- Aggressive but controlled system cleanup.
- Minimal logging.

## 11. Package Sources

Priority:

1. Debian APT repositories.
2. Official application repositories.
3. Official `.deb` releases.

Flatpak must be installed and configured with Flathub, but no applications may be installed through Flatpak by the project scripts.

## 12. Configuration Management

- Repository is the source of truth.
- Copy files instead of using symlinks.
- Back up existing files before overwriting.
- No Timeshift requirement.
- No automatic backup synchronization.
- Support GitHub web editing and local Git development.

## 13. Testing

- Test on fresh Debian Stable.
- Test each module independently.
- Test complete installation.
- Test repeated execution.
- Test strict failure handling.
- Test both confirmation modes.
- Perform comprehensive final verification.

### Hardware-aware verification

Use:

- PASS.
- FAIL.
- SKIPPED.

Unavailable hardware must not create false installation failures.

## 14. Documentation

Keep documentation concise.

Required files:

- `AGENTS.md`
- `README.md`
- `TASKS.md`
- `docs/ARCHITECTURE.md`
- `docs/DECISIONS.md`
- `docs/TESTING.md`

## 15. Change Policy

These decisions are authoritative.

The AI agent may recommend improvements, but must explain the reason and obtain approval before changing confirmed decisions.

If a selection is technically unavailable or incompatible with Debian Stable, report the issue rather than silently substituting another application.
