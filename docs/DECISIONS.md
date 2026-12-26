# Confirmed Project Decisions

This document records the confirmed technical and design decisions for the Debian XFCE project.

These decisions should not be changed without explicit approval.

## 1. Project Foundation

| Decision | Selection |
|---|---|
| Distribution | Debian 13 (`trixie`), pinned |
| Desktop environment | XFCE |
| Automation language | Bash |
| Interactive shell | Fish |
| Terminal emulator | Alacritty |
| Shell prompt | Starship |
| Repository | Public GitHub |
| License | MIT |
| Configuration deployment | File copying |
| Installation architecture | Modular scripts |

The target release is pinned to Debian 13 (`trixie`); revisit at Trixie EOL (D1).

## 2. Installation Design

- One main installer coordinates independent modules.
- The installer supports one-line installation through `bootstrap.sh`; `install.sh` is never piped directly (D4).
- Modules are standalone subprocess scripts (D5).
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

Cleanup removal and UFW enable require explicit interactive confirmation in both modes, including `AUTO_CONFIRM=true` (D7, D9).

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

The installer leaves the wallpaper untouched and never writes XFCE wallpaper keys; the XFCE native picker remains user-controlled (D3).

Qt dark theme uses `qt5-gtk-platformtheme`. Verify whether any selected application is Qt; if none, mark this as a no-op.

### Fonts

| Purpose | Selection |
|---|---|
| Alacritty | Iosevka Nerd Font |
| Alacritty fallback | JetBrains Mono Nerd Font |
| Zed | JetBrains Mono |
| XFCE interface | Inter |
| GTK and Qt | Inter |
| General fallback | Noto Sans |
| Arabic | Noto Sans Arabic |

Iosevka Nerd Font is monospace and is used only by Alacritty. If a proportional Iosevka UI font is later requested, use Iosevka Aile, not the Nerd Font (D2).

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

Single-key `Super` for Rofi is tested in Phase 2; the fallback is `Super+Space`. Do not add `xcape` unless the fallback proves unacceptable (D17).

`Super+L` triggers `i3lock-color`; `light-locker` is disabled (D16).

Screenshot shortcuts: `Print` -> full screenshot; `Shift+Print` -> region; `Ctrl+Print` -> clipboard. Use XFCE defaults; no custom rebinding in Phase 8 (D11).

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
| Screenshot | `xfce4-screenshooter` only |
| Notifications | XFCE Notifications |
| Clipboard | XFCE Clipman |
| Screen locker | `i3lock-color` |
| Communication | Official Discord |

Firefox is installed from the approved Mozilla APT repository (D12). Zed is installed with the official installer script; the `zed` package in Trixie is the OCaml library, not the editor (D15). `i3lock-color` is built from source (D16). Discord is installed from the official `.deb`, whose postinst adds Discord's APT repository (D18).

Flameshot is not part of the selection.

## 6. Audio, Networking and Bluetooth

### Audio

- PipeWire.
- WirePlumber.
- pipewire-pulse.
- Bluetooth audio integration.
- XFCE volume control.

Trixie XFCE commonly ships PulseAudio. The PipeWire swap is required: remove `pulseaudio` and `pulseaudio-module-bluetooth`, install `pipewire-audio`, and enable user-session units as the user (D4).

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

Node.js and npm come from Debian Trixie (Node 20.19.2 / npm 9.2.0; verify in Phase 2). `pnpm` is installed via `corepack` (`node-corepack`), not `npm install -g pnpm`; document `corepack enable` and `corepack prepare pnpm@latest --activate`. No NodeSource repository is used in v1 (D13).

Python 3, `python3-pip`, and `python3-venv` come from Debian. PEP 668 applies on Trixie; do not bypass it. README documents the venv requirement (D14).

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
- Clean GRUB boot:
  - `GRUB_TIMEOUT=3` and `GRUB_TIMEOUT_STYLE=menu`.
  - No Plymouth.
  - Do not add `quiet` or `splash` if the Debian default omitted them.
  - Back up `/etc/default/grub`, apply, run `update-grub`, and verify `/boot/grub/grub.cfg` is non-empty and mentions Debian (D8).
- UFW firewall:
  - Default deny incoming / allow outgoing.
  - No SSH rule (SSH server is not installed).
  - Confirm before `ufw enable` in both modes.
  - Detect listening services via `ss -tln` and refuse to enable if any would be blocked without a rule (D9).
- Automatic security updates only:
  - Security origin only.
  - `Unattended-Upgrade::Automatic-Reboot "false"`.
  - No regular upgrades.
  - Verify via `unattended-upgrade --dry-run -v` (D10).
- No automatic regular package updates.
- No automatic reboot.
- Aggressive but controlled system cleanup:
  - Explicit `REMOVE_PACKAGES` and `PROTECTED_PACKAGES` in `config/packages.sh`.
  - `apt-get remove --simulate` preflight.
  - Interactive confirmation in both modes.
  - Abort on any protected package (D7).
- Minimal logging.

## 11. Package Sources

Priority:

1. Debian APT repositories.
2. Official application repositories.
3. Official `.deb` releases.

Flatpak must be installed and configured with Flathub, but no applications may be installed through Flatpak by the project scripts.

### Trixie package availability notes

- `fastfetch` and `starship` are native Debian packages on Trixie; install via APT, no external source.
- `fonts-inter`, `fonts-jetbrains-mono`, `light-locker`, `xss-lock`, and `qt5-gtk-platformtheme` are in Trixie repositories.
- Nerd Fonts (Iosevka Nerd Font, JetBrains Mono Nerd Font) are not officially packaged in Debian; manual download + checksum from the Nerd Fonts GitHub release (URL TBD-verify-in-phase-2).
- Discord is not in Debian (`purple-discord` is only a plugin); the official `.deb` is required; its postinst adds Discord's APT repository (URL TBD-verify-in-phase-2).
- Trixie XFCE commonly ships PulseAudio; the PipeWire swap is required: remove `pulseaudio` and `pulseaudio-module-bluetooth`, install `pipewire-audio`, and enable user-session units as the user.
- `xfce4-screenshooter` is in Trixie and is the sole screenshot tool.
- `zed` in Trixie is the OCaml library, not the editor; `i3lock-color` is not in Trixie.

### Approved external sources

- Firefox: Mozilla APT repository (`packages.mozilla.org/apt`), signed key, source file, and apt pin; URL TBD-verify-in-phase-2 (D12).
- Zed editor: official installer script (download → SHA256 verify → run); URL and checksum TBD-verify-in-phase-2 (D15).
- Discord: official `.deb`; URL TBD-verify-in-phase-2 (D18).
- `i3lock-color`: build from source; URL and checksum TBD-verify-in-phase-2 (D16).
- Nerd Fonts: manual download + checksum from the Nerd Fonts GitHub release; URL and checksum TBD-verify-in-phase-2.

External sources or builds required for: Firefox (Mozilla APT repo, D12), Zed editor (official installer script, D15), Discord (official `.deb` + its APT repo, D18), `i3lock-color` (build from source, D16), Nerd Fonts (GitHub release download + checksum). All other selected packages are available via Debian Trixie APT.

## 12. Configuration Management

- Repository is the source of truth.
- Copy files instead of using symlinks.
- Back up existing files before overwriting.
- No Timeshift requirement.
- No automatic backup synchronization.
- Support GitHub web editing and local Git development.
- User backups: `~/.local/state/debian-xfce/backups/<UTC-timestamp>/<orig-path>`.
- System backups: `/var/backups/debian-xfce/<UTC-timestamp>/<orig-path>` via sudo.
- Skip backup when `cmp -s src dst` succeeds.
- Logs: `~/.local/state/debian-xfce/logs/install-<UTC-timestamp>.log`.
- Sudo operations tee into the same user log via `sudo -u "$SUDO_USER" tee -a`; optional root mirror at `/var/log/debian-xfce/`.
- No automatic retention.
- Early codename-mismatch errors go to stderr and exit non-zero before logging is initialized (D6).

## 13. Testing

- Test on fresh Debian 13 (`trixie`).
- Test each module independently.
- Test complete installation.
- Test repeated execution.
- Test strict failure handling.
- Test both confirmation modes.
- Perform comprehensive final verification.
- Verification includes screen locker, screenshot utility, clipboard, notifications, power management, GRUB, cleanup, fonts/Arabic, wallpaper untouched, monitor/touchpad, Discord, Zed, and `unattended-upgrade --dry-run -v`.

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

## 16. Implementation Decisions (D1–D21)

| ID | Decision | Rationale |
|---|---|---|
| D1 | Pin Debian 13 (`trixie`); `config/settings.sh` defines `DEBIAN_CODENAME="trixie"`; `install.sh` refuses on mismatch; revisit at Trixie EOL. | Reproducible target and package availability. |
| D2 | XFCE interface uses Inter; Iosevka Nerd Font is Alacritty-only; use Iosevka Aile, not the Nerd Font, if a proportional Iosevka UI font is requested. | Iosevka Nerd Font is monospace, not a UI font. |
| D3 | Installer leaves wallpaper untouched and never writes XFCE wallpaper keys. | XFCE native picker remains user-controlled. |
| D4 | `bootstrap.sh` clones the repository, changes into it, and executes `install.sh`; never pipe `install.sh`; `git` is a documented prerequisite; usable as `curl -fsSL <raw bootstrap>` piped to `bash`. | One-line entry point with repository files available. |
| D5 | Modules are standalone subprocess scripts sourcing `scripts/core/*.sh` via `$REPO_ROOT`; `install.sh` runs `bash "$module"`, aborts on non-zero, and records module/command; modules are runnable standalone; `bootstrap.sh` verifies Trixie before cloning; `install.sh` checks codename before package operations. | Isolation, testability, and clear failure reporting. |
| D6 | User backups go to `~/.local/state/debian-xfce/backups/<UTC-timestamp>/<orig-path>`; system backups to `/var/backups/debian-xfce/<UTC-timestamp>/<orig-path>` via sudo; skip backup when `cmp -s src dst` succeeds; logs go to `~/.local/state/debian-xfce/logs/install-<UTC-timestamp>.log`; sudo operations tee via `sudo -u "$SUDO_USER" tee -a`; optional root mirror at `/var/log/debian-xfce/`; no automatic retention; early codename errors go to stderr before logging. | Safe idempotent backups and diagnostics without repository pollution. |
| D7 | Cleanup uses explicit `REMOVE_PACKAGES` and `PROTECTED_PACKAGES`; `apt-get remove --simulate` preflight; interactive confirmation always, even with `AUTO_CONFIRM=true`; abort on any protected package. | Prevent accidental removal. |
| D8 | GRUB uses `GRUB_TIMEOUT=3` and `GRUB_TIMEOUT_STYLE=menu`; no Plymouth; do not add `quiet` or `splash` if Debian default omitted them; back up `/etc/default/grub`, apply, run `update-grub`, verify `/boot/grub/grub.cfg` is non-empty and mentions Debian. | Predictable boot menu without unnecessary changes. |
| D9 | UFW defaults to deny incoming / allow outgoing; no SSH rule; confirm before `ufw enable` in both modes; detect listening services via `ss -tln` and refuse to enable if any would be blocked without a rule. | Avoid lockout. |
| D10 | `unattended-upgrades` is security-origin only; `Unattended-Upgrade::Automatic-Reboot "false"`; no regular upgrades; verify via `unattended-upgrade --dry-run -v`. | Security patches without surprise reboots or regular upgrades. |
| D11 | Screenshot tool is `xfce4-screenshooter` only; install it in the XFCE base package list; do not install Flameshot; use XFCE defaults: `Print` -> full screenshot, `Shift+Print` -> region, `Ctrl+Print` -> clipboard; no custom rebinding in Phase 8; verify with `dpkg -s xfce4-screenshooter`. | Single native tool. |
| D12 | Firefox comes from the Mozilla APT repository (`packages.mozilla.org/apt`), signed key, source file, and apt pin; URL TBD-verify-in-phase-2; uBlock Origin and dark theme via `/etc/firefox/policies/policies.json`; verify the policies file survives `apt upgrade`. | Approved official source and managed policy. |
| D13 | Node.js and npm come from Debian Trixie (Node 20.19.2 / npm 9.2.0); `pnpm` via `corepack` (`node-corepack`), not `npm install -g pnpm`; document `corepack enable` and `corepack prepare pnpm@latest --activate`; no NodeSource repository in v1. | Debian-native and reproducible. |
| D14 | Python uses `python3`, `python3-pip`, and `python3-venv` from Debian; PEP 668 applies; do not bypass it; README documents the venv requirement. | Respect Debian packaging rules. |
| D15 | Zed editor uses the official installer script (download → SHA256 verify → run); URL/checksum TBD-verify-in-phase-2; this is the single approved script exception; if checksum verification proves fragile in Phase 2, defer Zed to an optional module. | Trixie `zed` is the OCaml library, not the editor. |
| D16 | `i3lock-color` is built from source; URL/checksum TBD-verify-in-phase-2; disable `light-locker`; `Super+L` triggers `i3lock-color`; `xss-lock` idle-lock is deferred to optional Phase 9+. | Avoid dual lockers and an unavailable package. |
| D17 | Single-key `Super` for Rofi is tested in Phase 2; fallback is `Super+Space`; do not add `xcape` unless the fallback proves unacceptable. | Avoid fragile key remapping. |
| D18 | Discord uses the official `.deb`; URL TBD-verify-in-phase-2; accept the APT repository added by its postinst; document it; verify idempotency with no duplicate entries on rerun. | Discord is not in Debian. |
| D19 | Adopt the dependency-based phase order: Documentation reconciliation → Test environment → Core framework → Package management primitives → Services → Base applications → Appearance assets → XFCE configuration → Application dotfiles → Development tools → System configuration → Full installation testing → Finalization. | Install dependencies before configuration and cleanup after installation. |
| D20 | LICENSE copyright holder "Small Brain" is intentional; do not change it. | Confirmed copyright holder. |
| D21 | `.gitignore` includes at minimum `.DS_Store`, `*.swp`, `*~`, `.vscode/`, `.idea/`, `**/logs/`, `**/backups/`, `.local-state/`, `*.qcow2`, `*.vdi`, `*.iso`, and `*.log`. | Keep local artifacts out of Git. |
