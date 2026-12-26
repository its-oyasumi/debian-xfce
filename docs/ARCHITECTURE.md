## 1. Overview

The project uses modular Bash scripts to configure a fresh Debian Stable installation with XFCE.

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

## 2. Proposed Repository Structure

```text
debian-xfce/
│
├── install.sh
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
│   │   └── backup.sh
│   │
│   ├── system/
│   │   ├── apt.sh
│   │   ├── cleanup.sh
│   │   ├── power.sh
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
│   │   └── input.sh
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
│   │   └── utilities.sh
│   │
│   ├── appearance/
│   │   ├── themes.sh
│   │   ├── icons.sh
│   │   ├── fonts.sh
│   │   └── wallpaper.sh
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
└── docs/
    ├── ARCHITECTURE.md
    ├── DECISIONS.md
    └── TESTING.md
```

This is a proposed structure. Refine it during implementation if there is a clear technical reason, but obtain approval before major architectural changes.

## 3. Main Installer

`install.sh` is the entry point.

Its responsibilities:

1. Initialize the environment.
2. Validate Debian compatibility.
3. Load configuration.
4. Initialize logging and error handling.
5. Check dependencies.
6. Request privileges when necessary.
7. Execute installation modules in order.
8. Perform final verification.
9. Display the completion message.

The main installer must not contain all application-specific configuration logic.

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
- Shared installation helpers.

Avoid duplicating these functions throughout the project.

## 5. System Modules

System modules perform operations requiring elevated privileges.

Examples:

- APT configuration.
- Package installation.
- System cleanup.
- Firewall configuration.
- Boot configuration.
- Automatic security updates.
- Power management.

Use sudo only for operations that require it.

## 6. User Modules

User modules configure the current user's environment.

Examples:

- XFCE settings.
- Keyboard shortcuts.
- Application preferences.
- Wallpapers.
- Shell configuration.
- Terminal configuration.
- User dotfiles.

Do not run ordinary user configuration commands as root.

## 7. Dotfiles

The `dotfiles/` directory contains managed application configuration files.

Deployment uses file copying.

Each application module should:

1. Identify the correct destination.
2. Back up an existing file if necessary.
3. Copy the repository version.
4. Set appropriate permissions.
5. Verify the deployed configuration.

## 8. Configuration

`config/settings.sh` contains project-level settings, such as:

- Confirmation mode.
- Logging preferences.
- Installation options.
- Application selections.
- Other configurable behavior.

`config/packages.sh` contains explicit package selections and related package configuration.

Do not mix secrets into configuration files.

## 9. Module Execution

Modules should be executed in dependency order.

For example:

1. Core initialization.
2. System package management.
3. System services.
4. Desktop environment.
5. Applications.
6. Appearance.
7. Development tools.
8. Verification.

Avoid circular dependencies between modules.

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

## 11. Design Principles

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
