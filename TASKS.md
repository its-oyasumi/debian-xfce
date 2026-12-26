# Project Development Roadmap

## Current Status

- **Project:** Debian Stable + XFCE Setup
- **Current phase:** Phase 1 — Project Foundation
- **Current task:** Create GitHub repository
- **Status:** Not started
- **Blockers:** None

---

# Phase 1 — Project Foundation

- [ ] Create public GitHub repository.
- [ ] Select MIT License.
- [ ] Create initial repository structure.
- [ ] Add `.gitignore`.
- [ ] Add `AGENTS.md`.
- [ ] Add `TASKS.md`.
- [ ] Add `README.md`.
- [ ] Add `docs/DECISIONS.md`.
- [ ] Add `docs/ARCHITECTURE.md`.
- [ ] Add `docs/TESTING.md`.
- [ ] Review documentation for consistency.

**Completion criteria:** Repository exists, documentation is committed, and project requirements are clearly established.

# Phase 2 — Development Environment

- [ ] Establish a fresh Debian Stable testing environment.
- [ ] Install XFCE.
- [ ] Install Git.
- [ ] Install Bash development tools.
- [ ] Install ShellCheck.
- [ ] Establish Bash coding conventions.
- [ ] Establish testing workflow.
- [ ] Verify the clean testing environment.

**Completion criteria:** A clean Debian environment is ready for development and testing.

# Phase 3 — Core Installation Framework

- [ ] Design installation architecture.
- [ ] Implement main installer.
- [ ] Implement environment detection.
- [ ] Implement Debian version detection.
- [ ] Implement user detection.
- [ ] Implement privilege management.
- [ ] Implement configuration loading.
- [ ] Implement module execution.
- [ ] Implement confirmation system.
- [ ] Implement minimal logging.
- [ ] Implement strict failure handling.
- [ ] Implement local configuration backups.
- [ ] Test repeated execution.

**Completion criteria:** The main installer can safely coordinate independent modules.

# Phase 4 — Package Management

- [ ] Implement APT update handling.
- [ ] Implement package installation functions.
- [ ] Implement package availability checks.
- [ ] Implement official repository management.
- [ ] Implement official `.deb` installation support.
- [ ] Implement Flatpak installation.
- [ ] Configure Flathub.
- [ ] Verify that no applications are installed through Flatpak.

**Completion criteria:** Package management is reliable and reproducible.

# Phase 5 — System Configuration

- [ ] Implement controlled system cleanup.
- [ ] Configure power management.
- [ ] Configure GRUB.
- [ ] Configure UFW.
- [ ] Configure automatic security updates.
- [ ] Configure system-level fonts and themes where necessary.
- [ ] Verify system-level changes.

**Completion criteria:** Essential system configuration is complete without breaking Debian.

# Phase 6 — XFCE Configuration

- [ ] Configure desktop appearance.
- [ ] Remove desktop icons.
- [ ] Configure manually selected wallpaper support.
- [ ] Configure one bottom panel.
- [ ] Configure one workspace.
- [ ] Configure window decorations.
- [ ] Configure keyboard shortcuts.
- [ ] Configure window management.
- [ ] Configure monitor handling.
- [ ] Configure mouse and touchpad.
- [ ] Configure XFCE power management.
- [ ] Configure notifications.
- [ ] Configure clipboard manager.

**Completion criteria:** XFCE matches the selected desktop layout and behavior.

# Phase 7 — Appearance and Dotfiles

- [ ] Install Adwaita Dark.
- [ ] Install Papirus Dark.
- [ ] Install selected fonts.
- [ ] Verify Arabic font rendering.
- [ ] Configure Alacritty.
- [ ] Configure Fish.
- [ ] Configure Starship.
- [ ] Configure Rofi.
- [ ] Configure btop.
- [ ] Configure Fastfetch.
- [ ] Configure Zed appearance.
- [ ] Verify consistent dark appearance.

**Completion criteria:** All managed appearance settings are applied consistently.

# Phase 8 — Applications

- [ ] Install and configure Firefox.
- [ ] Install and configure Thunar.
- [ ] Install and configure Rofi.
- [ ] Install and configure Zed.
- [ ] Install and configure mpv.
- [ ] Install and configure Celluloid.
- [ ] Install and configure Xarchiver.
- [ ] Install and configure Atril.
- [ ] Install LibreOffice Writer.
- [ ] Install LibreOffice Calc.
- [ ] Install official Discord.
- [ ] Configure screenshot utility.
- [ ] Configure i3lock-color.
- [ ] Verify application launch and functionality.

**Completion criteria:** All selected applications are installed and usable.

# Phase 9 — Hardware and Desktop Services

- [ ] Install PipeWire.
- [ ] Configure WirePlumber.
- [ ] Configure pipewire-pulse.
- [ ] Configure XFCE volume control.
- [ ] Install and configure NetworkManager.
- [ ] Configure XFCE network applet.
- [ ] Install and configure BlueZ.
- [ ] Install and configure Blueman.
- [ ] Configure Bluetooth audio integration.
- [ ] Verify service configuration.
- [ ] Implement hardware-aware diagnostics.

**Completion criteria:** Required services are configured and hardware-dependent checks work correctly.

# Phase 10 — Development Environment

- [ ] Install Git.
- [ ] Install Node.js and npm.
- [ ] Install pnpm.
- [ ] Install Python 3.
- [ ] Install pip.
- [ ] Install Python virtual environment support.
- [ ] Install build-essential.
- [ ] Install curl and wget.
- [ ] Install OpenSSH client.
- [ ] Verify development tools.

**Completion criteria:** The selected development environment is ready.

# Phase 11 — Testing and Reliability

- [ ] Test each module independently.
- [ ] Test installation from a fresh Debian environment.
- [ ] Test installation failure handling.
- [ ] Test missing dependency handling.
- [ ] Test missing hardware handling.
- [ ] Test AUTO_CONFIRM=false.
- [ ] Test AUTO_CONFIRM=true.
- [ ] Test repeated installation.
- [ ] Verify configuration backups.
- [ ] Verify package installations.
- [ ] Verify system services.
- [ ] Verify XFCE configuration.
- [ ] Verify security configuration.
- [ ] Fix all discovered failures.

**Completion criteria:** The complete setup works on a clean Debian installation and is safe to rerun.

# Phase 12 — Finalization

- [ ] Review all scripts.
- [ ] Run ShellCheck.
- [ ] Review security and permissions.
- [ ] Check repository for secrets.
- [ ] Verify MIT License.
- [ ] Finalize README.
- [ ] Test one-line installer.
- [ ] Test final verification report.
- [ ] Perform final clean installation.
- [ ] Create initial stable release.

**Completion criteria:** The repository is ready for public use.

---

## Development Rules

1. Never mark a task complete without testing it.
2. Work incrementally.
3. Do not skip unresolved failures.
4. Update this file after completing tasks.
5. Record blockers and discovered issues.
6. Add newly discovered tasks to the appropriate phase.
7. Keep the Current Status section updated.
8. Do not mark an entire phase complete while required tasks remain unfinished.

## Status Definitions

- `Not started`: Work has not begun.
- `In progress`: Currently being implemented.
- `Blocked`: Waiting for a fix or external requirement.
- `Completed`: Implemented and tested successfully.
