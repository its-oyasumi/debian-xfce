# Testing and Verification

## 1. Purpose

This document defines how the Debian XFCE setup project must be tested.

The goal is to ensure that the installation is reliable, reproducible, and safe on a fresh Debian 13 (`trixie`) installation.

## 2. Testing Environment

Testing happens on a fresh Debian 13 (`trixie`) install on real hardware, or is deferred until a test machine is available.

Do not assume virtualization exists. Do not test on your main OS.

If available, use a disposable machine or a snapshotted/backup-capable environment. Otherwise, defer testing until one is available.

The test environment must not depend on software or configurations from another Debian installation.

## 3. Testing Principles

- Test each module independently.
- Test the complete installation.
- Test on a clean environment.
- Test repeated execution.
- Test expected failures.
- Verify actual system state.
- Never assume success based only on command exit codes.

## 4. Individual Module Testing

Before integrating a module into the main installer:

1. Review its code.
2. Check dependencies.
3. Run ShellCheck.
4. Execute it in the testing environment.
5. Inspect the resulting system state.
6. Run it again.
7. Verify idempotence.
8. Document discovered problems.

Do not mark a module complete until its tests pass.

## 5. Full Installation Testing

Perform the following procedure:

1. Start from a fresh Debian 13 (`trixie`) environment.
2. Install the required base desktop environment.
3. Clone or download the repository.
4. Run the installer.
5. Observe module execution.
6. Inspect the logs.
7. Verify installed applications.
8. Verify configuration files.
9. Verify services.
10. Verify security settings.
11. Reboot manually.
12. Inspect the resulting desktop.

## 6. Idempotence Testing

Run the installation more than once.

Verify that repeated execution does not:

- Duplicate repositories.
- Duplicate configuration entries.
- Duplicate autostart entries.
- Create duplicate keyboard shortcuts.
- Corrupt configuration files.
- Break services.
- Create unnecessary backups repeatedly.

The second execution should leave the system in the intended state.

## 7. Failure Testing

Intentionally introduce controlled failures.

Examples:

- Invalid package name.
- Unavailable download.
- Missing dependency.
- Invalid configuration file.
- Failed service operation.
- Insufficient privileges.
- Missing required source file.

Verify that:

1. The installer detects the failure.
2. Execution stops.
3. The failed module is identified.
4. The failure is logged.
5. Subsequent modules do not execute.
6. The error is not silently suppressed.

Use a disposable machine or a snapshotted/backup-capable environment for destructive tests. If none is available, defer destructive tests.

## 8. Confirmation Testing

Test both modes.

### Development mode

`AUTO_CONFIRM=false`

Verify that destructive operations request confirmation, including cleanup removal and UFW enable.

### Unattended mode

`AUTO_CONFIRM=true`

Verify that installation proceeds without interactive confirmation except for cleanup removal and UFW enable, which require explicit confirmation in both modes, while retaining validation and safety checks.

## 9. Hardware-Aware Testing

Some test machines may lack physical hardware.

Use these statuses:

| Status | Meaning |
|---|---|
| PASS | Expected software or configuration is present. |
| FAIL | Required installation or configuration failed. |
| SKIPPED | Physical hardware or an external capability is unavailable. |

Examples:

- Missing Bluetooth adapter: skip physical adapter verification.
- Missing Wi-Fi hardware: skip physical Wi-Fi adapter verification.
- Missing required Bluetooth packages: fail.
- Missing NetworkManager configuration: fail.

Do not confuse missing hardware with missing software.

## 10. Final Verification

Check:

- Package installation.
- Configuration deployment.
- File permissions.
- System services.
- XFCE appearance.
- Keyboard shortcuts, including the `Super`/`Super+Space` Rofi fallback and `Super+L` screen lock.
- Screen locker (`i3lock-color`; `light-locker` disabled).
- Screenshot utility (`xfce4-screenshooter` only).
- Clipboard.
- Notifications.
- Power management.
- Audio components.
- NetworkManager.
- Bluetooth software.
- Monitor and touchpad behavior.
- Fonts and Arabic rendering (`fc-match "Noto Sans Arabic"` returns the expected family).
- Wallpaper remains untouched.
- UFW.
- Automatic security updates (`unattended-upgrade --dry-run -v` shows only security origin).
- GRUB.
- Cleanup.
- Flatpak and Flathub.
- Development tools.
- Discord.
- Zed.

Required failed checks must prevent successful completion.

## 11. Test Completion Criteria

A module is complete only when:

- Implementation is finished.
- Dependencies are verified.
- ShellCheck reports no unresolved issues.
- Installation succeeds.
- Expected configuration is present.
- Repeated execution is safe.
- Failure behavior is tested where applicable.

The entire project is complete only after a successful fresh-environment installation and final verification.
