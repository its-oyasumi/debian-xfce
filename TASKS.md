# Project Development Roadmap

## Notes

- Phase 3 core framework complete: install.sh, bootstrap.sh, config/settings.sh, scripts/core/*.sh. No module scripts (scripts/system/*, scripts/xfce/*, etc.) yet. No dotfiles content yet.
- Empty directories on disk are not tracked by Git; `.gitkeep` placeholders make the intended structure visible in a fresh clone.
- The pinned target is Debian 13 (`trixie`).

## Current Status

- **Project:** Debian Stable + XFCE Setup
- **Current phase:** Phase 4 — Package management primitives
- **Current task:** Implement APT update handling
- **Status:** Not started
- **Blockers:** None

---

# Phase 1 — Documentation reconciliation

- [x] Create public GitHub repository. (verified via git remote)
- [x] Select MIT License.
- [x] Create initial repository structure.
- [x] Add `.gitignore`.
- [x] Add `AGENTS.md`.
- [x] Add `TASKS.md`.
- [x] Add `README.md`.
- [x] Add `docs/DECISIONS.md`.
- [x] Add `docs/ARCHITECTURE.md`.
- [x] Add `docs/TESTING.md`.
- [x] Review documentation for consistency.

**Completion criteria:** Repository exists, documentation is committed, and project requirements are clearly established.

# Phase 2 — Test environment

- [ ] Install ShellCheck. *(Pending.)*
- [ ] Install Git. *(Pending.)*
- [ ] Install Bash development tools. *(Pending.)*
- [ ] Verify package availability against Trixie, including the Trixie-vs-external source table (use `apt-cache policy <pkg>` on any Trixie system; no VM required). *(Pending; deferred until Trixie hardware is available.)*
- [ ] Establish testing workflow. *(Pending.)*
- [ ] Establish a fresh Debian 13 (`trixie`) testing environment. *(Deferred; status: Blocked — awaiting test hardware.)*
- [ ] Verify the clean testing environment. *(Deferred; status: Blocked — awaiting test hardware.)*
- [ ] Test single-key `Super` for Rofi; fallback is `Super+Space`. *(Deferred; status: Blocked — awaiting test hardware.)*

**Completion criteria:** Development tools are installed, testing workflow is established, and package availability is verified. Establishing a fresh Debian 13 (`trixie`) testing environment remains deferred and blocked awaiting test hardware.

# Phase 3 — Core framework

- [x] Bash coding conventions
- [x] Implement `logging.sh`
- [x] Implement `errors.sh`
- [x] Implement `environment.sh`
- [x] Implement `privileges.sh`
- [x] Implement `backup.sh`
- [x] Implement `confirm.sh`
- [x] Implement `dotfiles.sh`
- [x] Implement `install.sh`
- [x] Implement `bootstrap.sh`
- [x] ShellCheck per module (all Phase 3 scripts pass; re-run in Phase 13)
- [x] Design installation architecture.
- [x] Implement Debian version detection.
- [x] Implement user detection.
- [x] Implement configuration loading.
- [x] Implement module execution.
- [x] Test repeated execution. (idempotency smoke tests on core libs passed in Task 3.3; full end-to-end repeated-execution testing deferred to Phase 12)

**Completion criteria:** The main installer and bootstrap can safely coordinate independent modules; the one-line installer is defined here.

# Phase 4 — Package management primitives

- [ ] Implement APT update handling.
- [ ] Implement package installation functions.
- [ ] Implement package availability checks.
- [ ] Implement official repository management.
- [ ] Implement `sources.sh` for approved external sources and signing keys.
- [ ] Implement official `.deb` installation support.
- [ ] Implement Flatpak installation.
- [ ] Configure Flathub.
- [ ] Verify that no applications are installed through Flatpak.

**Completion criteria:** Package management is reliable and reproducible.

# Phase 5 — Services

- [ ] Perform PipeWire swap: remove `pulseaudio` and `pulseaudio-module-bluetooth`, install `pipewire-audio`, enable user-session units as the user.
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

# Phase 6 — Base applications installation

- [ ] Install and configure Firefox.
- [ ] Install and configure Thunar.
- [ ] Install Rofi.
- [ ] Install Zed editor.
- [ ] Install and configure mpv.
- [ ] Install and configure Celluloid.
- [ ] Install and configure Xarchiver.
- [ ] Install and configure Atril.
- [ ] Install LibreOffice Writer.
- [ ] Install LibreOffice Calc.
- [ ] Install official Discord.
- [ ] Install `xfce4-screenshooter` (sole screenshot tool).
- [ ] Install/build `i3lock-color` from source; disable `light-locker`.
- [ ] Install Alacritty.
- [ ] Install Fish.
- [ ] Install btop.
- [ ] Install Fastfetch.
- [ ] Install Starship.
- [ ] Verify application launch and functionality.

**Completion criteria:** All selected applications are installed and usable.

# Phase 7 — Appearance assets

- [ ] Install Adwaita Dark.
- [ ] Install Papirus Dark.
- [ ] Install selected fonts.
- [ ] Verify Arabic font rendering.

**Completion criteria:** Appearance assets are installed and verified before XFCE configuration.

# Phase 8 — XFCE configuration

- [ ] Configure desktop appearance.
- [ ] Remove desktop icons.
- [ ] Verify XFCE native wallpaper picker remains user-controlled; do not write wallpaper keys.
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
- [ ] Verify XFCE default screenshot shortcuts for `xfce4-screenshooter`.
- [ ] Configure `Super+L` to trigger `i3lock-color`.

**Completion criteria:** XFCE matches the selected desktop layout and behavior; wallpaper remains untouched; settings are applied via `xfconf-query`.

# Phase 9 — Application dotfiles deployment

- [ ] Configure Alacritty.
- [ ] Configure Fish.
- [ ] Configure Starship.
- [ ] Configure Rofi.
- [ ] Configure btop.
- [ ] Configure Fastfetch.
- [ ] Configure Zed appearance.
- [ ] Verify consistent dark appearance.

**Completion criteria:** All managed application dotfiles are deployed via file copying and verified.

# Phase 10 — Development tools

- [ ] Install Git.
- [ ] Install Node.js and npm from Debian Trixie.
- [ ] Install pnpm via corepack (`node-corepack`), not `npm install -g pnpm`.
- [ ] Install Python 3, `python3-pip`, and `python3-venv` from Debian; do not bypass PEP 668.
- [ ] Install build-essential.
- [ ] Install curl and wget.
- [ ] Install OpenSSH client.
- [ ] Verify development tools.

**Completion criteria:** The selected development environment is ready and respects Debian's PEP 668 Python packaging rules.

# Phase 11 — System configuration

- [ ] Implement controlled system cleanup with explicit `REMOVE_PACKAGES` and `PROTECTED_PACKAGES`; run `apt-get remove --simulate` preflight; require interactive confirmation in both modes; abort on any protected package.
- [ ] Configure GRUB: `GRUB_TIMEOUT=3`, `GRUB_TIMEOUT_STYLE=menu`; no Plymouth; do not add `quiet` or `splash` if Debian default omitted them; back up `/etc/default/grub`; run `update-grub`; verify `/boot/grub/grub.cfg` is non-empty and mentions Debian.
- [ ] Configure UFW: default deny incoming / allow outgoing; no SSH rule; confirm before `ufw enable` in both modes; detect listening services via `ss -tln` and refuse to enable if any would be blocked without a rule.
- [ ] Configure automatic security updates: security origin only; `Unattended-Upgrade::Automatic-Reboot "false"`; no regular upgrades; verify via `unattended-upgrade --dry-run -v`.
- [ ] Verify system-level changes.

**Completion criteria:** Essential system configuration is complete without breaking Debian; cleanup happens after installation.

# Phase 12 — Full installation testing, failure injection, rerun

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

# Phase 13 — Finalization

- [ ] Review all scripts.
- [ ] Run ShellCheck.
- [ ] Review security and permissions.
- [ ] Check repository for secrets.
- [ ] Verify MIT License.
- [ ] Finalize README.
- [ ] Test one-line installer end-to-end.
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
