# Debian XFCE Setup

A modular Bash-based automation project for configuring a fresh Debian 13 (`trixie`) installation with a customized, lightweight XFCE desktop environment.

## Supported Debian release

This project targets Debian 13 (`trixie`). The installer will refuse to run on other releases.

## Features

- Minimal XFCE desktop.
- Custom dark appearance.
- Automated application installation.
- Fish shell and Alacritty terminal.
- Rofi application launcher.
- Zed code editor.
- PipeWire audio.
- NetworkManager and Bluetooth.
- Automated system configuration.
- Reproducible application dotfiles.
- Comprehensive installation verification.

## Requirements

- Fresh Debian 13 (`trixie`) installation.
- XFCE desktop environment.
- Internet connection.
- Git (required for the planned bootstrap).
- curl (for the planned one-line bootstrap).
- Sudo privileges when required.

## Installation

The installation command will be published after the repository is ready.

`bootstrap.sh` will be the entry point (coming in Phase 3). It will clone the repository, change into it, and run `install.sh`; `install.sh` itself will not be piped.

The installer will configure system-wide components and the current user's desktop environment.

## Development tools

The planned development setup uses Debian's Node.js and npm and enables pnpm through corepack:

```bash
corepack enable
corepack prepare pnpm@latest --activate
```

Python packages must be installed in virtual environments; Debian Trixie enforces PEP 668.

## Configuration

Application configurations are maintained in this repository.

You can modify the files and rerun the relevant installation module to apply changes.

## License

This project is licensed under the MIT License.
