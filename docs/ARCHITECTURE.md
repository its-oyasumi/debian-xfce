## 1. Overview

The project uses modular Bash scripts to configure a fresh Debian 13 (`trixie`) installation with XFCE.

The architecture separates:

- Installation orchestration.
- Package management.
- System configuration.
- User configuration.
- Application configuration.
- Appearance.
- Hardware and services.
- Verification.

The main installer coordinates all modules.

Modules should have clear responsibilities and should not duplicate functionality.

Coding standards for all scripts are defined in `docs/CONVENTIONS.md`.

## 2. Proposed Repository Structure

```text
debian-xfce/
│
├── install.sh
├── bootstrap.sh
├── README.md
├── AGENTS.md
├── TASKS.md
├── LICENSE
├── .gitignore
│
├── config/
│   ├── settings.sh
│   └── packages.sh
│
├── scripts/
│   ├── core/
│   │   ├── environment.sh
│   │   ├── logging.sh
│   │   ├── errors.sh
│   │   ├── privileges.sh
│   │   ├── backup.sh
│   │   ├── confirm.sh
│   │   └── dotfiles.sh
│   │
│   ├── system/
│   │   ├── apt.sh
│   │   ├── sources.sh
│   │   ├── flatpak.sh
│   │   ├── cleanup.sh
│   │   ├── boot.sh
│   │   ├── security.sh
│   │   └── updates.sh
│   │
│   ├── xfce/
│   │   ├── desktop.sh
│   │   ├── panel.sh
│   │   ├── windows.sh
│   │   ├── shortcuts.sh
│   │   ├── display.sh
│   │   ├── input.sh
│   │   ├── notifications.sh
│   │   ├── clipboard.sh
│   │   └── power.sh
│   │
│   ├── applications/
│   │   ├── terminal.sh
│   │   ├── shell.sh
│   │   ├── browser.sh
│   │   ├── file-manager.sh
│   │   ├── launcher.sh
│   │   ├── editor.sh
│   │   ├── media.sh
│   │   ├── office.sh
│   │   ├── communication.sh
│   │   └── utilities.sh
│   │
│   ├── appearance/
│   │   ├── themes.sh
│   │   ├── icons.sh
│   │   └── fonts.sh
│   │
│   ├── services/
│   │   ├── audio.sh
│   │   ├── network.sh
│   │   └── bluetooth.sh
│   │
│   ├── development/
│   │   └── tools.sh
│   │
│   └── verification/
│       ├── packages.sh
│       ├── services.sh
│       ├── configurations.sh
│       ├── security.sh
│       └── hardware.sh
│
├── dotfiles/
│   ├── alacritty/
│   ├── fish/
│   ├── starship/
│   ├── rofi/
│   ├── btop/
│   └── fastfetch/
│
├── tests/
│
└── docs/
    ├── ARCHITECTURE.md
    ├── CONVENTIONS.md
    ├── DECISIONS.md
    └── TESTING.md
```

This is a proposed structure. Refine it during implementation if there is a clear technical reason, but obtain approval before major architectural changes.

`tests/` contains test harnesses, fixtures, failure-injection scripts, and module test runners. It does not contain production installation code.

`dotfiles/zed/` is added when Phase 9 starts. XFCE and Firefox are not dotfile-deployed: XFCE settings are applied with `xfconf-query`, and Firefox policies are deployed to `/etc/firefox/policies/policies.json`. Do not add `dotfiles/xfce/` or `dotfiles/firefox/`.

Wallpaper is intentionally not managed by the installer. No module writes XFCE wallpaper keys; the XFCE native picker remains user-controlled.

## 3. Main Installer

`install.sh` is the entry point.

Its responsibilities:

1. Initialize the environment.
2. Validate Debian compatibility (`VERSION_CODENAME=trixie`) before any package operation.
3. Load configuration.
4. Initialize logging and error handling.
5. Check dependencies.
6. Request privileges when necessary.
7. Execute installation modules in order.
8. Perform final verification.
9. Display the completion message.

The main installer must not contain all application-specific configuration logic.

`bootstrap.sh` is the one-line entry point. It verifies that the host is Debian 13 (`trixie`) before cloning, clones the repository into a working directory, changes into it, and executes `install.sh`. `install.sh` itself is never piped directly. `git` is a documented prerequisite.

## 4. Core Module

Core functions should be reusable by other modules.

Responsibilities:

- Environment detection.
- User detection.
- Logging.
- Error handling.
- Privilege management.
- Local configuration backups.
- Confirmation handling.
- Dotfile deployment helpers.
- Shared installation helpers.

`confirm.sh` owns confirmation behavior, including the mandatory confirmations for cleanup removal and UFW enable in both modes.

`dotfiles.sh` owns file-copy deployment, backup-before-overwrite, permission handling, and post-copy verification.

Avoid duplicating these functions throughout the project.

## 5. System Modules

System modules perform operations requiring elevated privileges.

Examples:

- APT configuration.
- Package installation and removal.
- Repository and signing-key management.
- Flatpak and Flathub configuration.
- System cleanup.
- Firewall configuration.
- Boot configuration.
- Automatic security updates.

Use sudo only for operations that require it.

Module responsibilities:

- `apt.sh`: APT update handling, package installation/removal primitives, and package availability checks.
- `sources.sh`: approved APT repositories, signing keys, source files, and pins.
- `flatpak.sh`: Flatpak installation and Flathub remote configuration; no application installations.
- `cleanup.sh`: explicit removal lists, simulation preflight, and confirmation.
- `boot.sh`: GRUB configuration.
- `security.sh`: UFW configuration.
- `updates.sh`: `unattended-upgrades` configuration only; it does not perform package installation or regular upgrades.

## 6. User Modules

User modules configure the current user's environment.

Examples:

- XFCE settings.
- Keyboard shortcuts.
- Application preferences.
- Shell configuration.
- Terminal configuration.
- User dotfiles.

Do not run ordinary user configuration commands as root.

XFCE settings are applied with `xfconf-query`, not by copying XML configuration files. Copying XML races with the live XFCE session; `xfconf-query` is the authoritative interface.

## 7. Dotfiles

The `dotfiles/` directory contains managed application configuration files.

Deployment uses file copying.

Each application module should:

1. Identify the correct destination.
2. Back up an existing file if necessary.
3. Copy the repository version.
4. Set appropriate permissions.
5. Verify the deployed configuration.

`dotfiles/zed/` is added when Phase 9 starts. XFCE and Firefox are not dotfile-deployed.

## 8. Configuration

`config/settings.sh` contains project-level settings, such as:

- Confirmation mode.
- Logging preferences.
- Installation options.
- Application selections.
- Other configurable behavior.
- `DEBIAN_CODENAME="trixie"`.

`config/packages.sh` contains explicit package selections and related package configuration, including `REMOVE_PACKAGES` and `PROTECTED_PACKAGES`.

Do not mix secrets into configuration files.

## 9. Module Execution

Modules are standalone subprocess scripts. Each `scripts/.../foo.sh` is a `#!/usr/bin/env bash` script that sources `scripts/core/*.sh` via `$REPO_ROOT`, performs one task, and exits 0 or non-zero.

`install.sh` invokes each module with `bash "$module"`, aborts on a non-zero exit, and records the module name and command in the failure report. Modules must also be runnable standalone, for example `bash scripts/system/apt.sh` in a test shell.

Modules are executed in dependency order:

1. Core initialization.
2. Package management.
3. Services.
4. Base applications.
5. Appearance assets.
6. XFCE configuration.
7. Application dotfiles.
8. Development tools.
9. System configuration.
10. Verification.

This order matches the phase order in `TASKS.md`. Avoid circular dependencies between modules.

## 10. Verification

Verification is a separate responsibility from installation.

Installation modules configure the system.

Verification modules check whether the expected result exists.

Use three statuses:

- PASS.
- FAIL.
- SKIPPED.

A skipped hardware check must not be treated as a successful hardware detection.

Required failed checks must prevent the installer from reporting overall success.

`scripts/verification/security.sh` verifies security-related configuration, including UFW and `unattended-upgrades`.

## 11. Module Ownership

Previously unassigned items are owned as follows:

| Item | Owning module(s) |
|---|---|
| Discord | `scripts/applications/communication.sh` |
| Screenshot (`xfce4-screenshooter`) | `scripts/xfce/desktop.sh` (install), `scripts/xfce/shortcuts.sh` (binding) |
| Screen locker (`i3lock-color`) | `scripts/applications/utilities.sh` (install/build), `scripts/xfce/shortcuts.sh` (`Super+L`) |
| Notifications | `scripts/xfce/notifications.sh` |
| Clipboard | `scripts/xfce/clipboard.sh` |
| XFCE power management | `scripts/xfce/power.sh` |
| Monitor handling | `scripts/xfce/display.sh` |
| Firefox policies | `scripts/applications/browser.sh` (not dotfile-deployed) |
| Zed dotfiles | `dotfiles/zed/` added in Phase 9 |

## 12. Design Principles

- One module, one primary responsibility.
- Reusable shared functions.
- Minimal dependencies.
- Explicit package lists.
- Explicit service configuration.
- Idempotent operations.
- Clear separation of system and user configuration.
- No unnecessary frameworks.
- No hidden installation behavior.

Do not introduce a complex plugin system or configuration framework unless a real requirement justifies it.
