## 1. Project Overview

This repository contains an automated setup system for configuring a fresh Debian Stable installation with a customized, lightweight XFCE desktop environment.

The project is designed to be:
- Reliable.
- Reproducible.
- Modular.
- Lightweight.
- Maintainable.
- Easy to customize.
- Safe to execute repeatedly.

The repository is public and uses the MIT License.

## 2. Mandatory Instructions

Before making any changes:

1. Read this file.
2. Read `TASKS.md`.
3. Read `docs/DECISIONS.md`.
4. Read `docs/ARCHITECTURE.md`.
5. Read `docs/TESTING.md` when working on implementation or tests.
6. Inspect the existing repository before modifying anything.

Never assume that the repository is empty or that previous implementations are correct.

## 3. Development Workflow

Work incrementally.

For every task:

1. Explain the objective.
2. Inspect existing files and dependencies.
3. Propose the implementation.
4. Explain important technical decisions.
5. Implement the change.
6. Test the implementation.
7. Fix discovered problems.
8. Update `TASKS.md` after successful completion.

Do not implement several unrelated modules simultaneously.

Do not move to the next major task while the current task has unresolved failures.

Wait for the user's approval when a decision changes the established architecture or confirmed requirements.

## 4. Technical Standards

- Use Bash for automation scripts.
- Use POSIX-compatible tools where practical.
- Follow Debian Stable compatibility.
- Prefer native Debian packages.
- Use official application sources when Debian packages are unavailable or unsuitable.
- Avoid unnecessary dependencies.
- Avoid unnecessary abstractions.
- Keep scripts readable and maintainable.
- Quote shell variables appropriately.
- Validate user input.
- Use explicit error handling.
- Avoid silently ignoring command failures.

Use ShellCheck to check Bash scripts.

## 5. Reliability Requirements

All installation modules must be idempotent wherever reasonably possible.

Repeated execution must not:
- Duplicate APT repositories.
- Duplicate configuration entries.
- Create duplicate autostart entries.
- Corrupt existing configurations.
- Duplicate keyboard shortcuts.
- Break existing services.
- Repeatedly append identical settings.

Before overwriting existing configuration files:

1. Check whether the destination exists.
2. Create a local timestamped backup.
3. Apply the repository configuration.
4. Verify the result.

Use file copying, not symlinks.

## 6. Error Handling

The project uses strict failure handling.

If any enabled installation operation fails:
- Stop the installation.
- Identify the failed module.
- Display the failed operation.
- Record the failure.
- Provide useful diagnostic information.

Never silently skip failed installation operations.

Do not use `|| true` or similar error suppression to conceal failures.

If an operation is genuinely optional, make it explicitly configurable rather than silently ignoring its failure.

Use appropriate Bash error-handling techniques, but understand their limitations. Check critical command results explicitly.

## 7. Privilege Management

Never execute the entire installer as root.

Separate:
- System-level operations requiring sudo.
- User-level operations executed as the current user.

Request sudo only when necessary.

Never assume that the current user is root.

Do not use sudo for user dotfiles or ordinary user-level XFCE configuration.

## 8. Configuration Management

The GitHub repository is the source of truth.

Use ordinary file copying to deploy configuration files.

Do not use symlinks.

Back up existing files before overwriting them.

Do not implement automatic backup synchronization, Timeshift, or unnecessary recovery frameworks.

Never commit:
- Passwords.
- API keys.
- Access tokens.
- SSH private keys.
- Personal credentials.
- Sensitive logs.

## 9. Package Management

Before installing software:

1. Verify the package name.
2. Verify availability in the target Debian Stable release.
3. Check package dependencies.
4. Prefer Debian repositories.
5. Use official application sources when necessary.
6. Document any external repository or download source.

Never invent package names or download URLs.

Do not install applications through Flatpak.

Flatpak and Flathub must be configured for future manual use only.

## 10. System Cleanup

System cleanup must use explicit, reviewed removal lists.

Never perform unrestricted package removal.

Before removing software or disabling services:
- Check dependencies.
- Check whether the component is essential.
- Check whether another selected application depends on it.
- Request confirmation in development mode.

Preserve essential Debian, XFCE, hardware, networking, audio, and Bluetooth components.

## 11. Confirmed Restrictions

The following restrictions must always be respected:

- No Pywal.
- No Flutter.
- No Android Studio.
- No Android SDK.
- No Flatpak application installations.
- No unnecessary desktop widgets.
- No unnecessary background services.
- No symlink-based dotfile management.
- No automatic system reboot.
- No unnecessary additional utilities.
- No unapproved application substitutions.

Consult `docs/DECISIONS.md` for the complete selection list.

## 12. Installation Modes

The installation must support:

`AUTO_CONFIRM=false`

Development mode:
- Automatic installation.
- Confirmation before destructive operations.
- Confirmation before risky system changes.

`AUTO_CONFIRM=true`

Unattended mode:
- No interactive confirmation, except cleanup removal and UFW enable, which require explicit confirmation in both modes (D7, D9).
- All safety and validation checks remain active.

Changing this variable must not disable error handling or dependency checks.

## 13. Testing Requirements

Every module must be tested before being considered complete.

Use the testing methodology in `docs/TESTING.md`.

A successful command execution alone does not prove that a configuration works.

Test:
- Package installation.
- Configuration deployment.
- Permissions.
- Service behavior.
- Repeated execution.
- Failure handling.

Hardware-dependent checks must distinguish between PASS, FAIL, and SKIPPED.

## 14. Task Management

`TASKS.md` is the authoritative project roadmap.

Rules:
- Read it before starting work.
- Work on the current phase.
- Mark tasks complete only after testing.
- Record blockers.
- Add newly discovered work to the appropriate phase.
- Never mark failed work complete.
- Keep the current status accurate.

Do not arbitrarily skip phases.

## 15. Documentation

Keep documentation concise and useful.

Update relevant documentation whenever an architectural or behavioral change is introduced.

Do not duplicate the same information across multiple files.

`DECISIONS.md` contains confirmed decisions.

`ARCHITECTURE.md` describes implementation structure.

`TESTING.md` describes verification procedures.

`docs/CONVENTIONS.md` defines Bash coding standards for all scripts.

`TASKS.md` tracks progress.

`README.md` is intended for repository visitors.

## 16. Final Rule

Reliability is more important than speed.

Never claim something is implemented, tested, or working without evidence.

If a requirement cannot be implemented safely or is incompatible with Debian Stable, explain the problem and propose alternatives before changing the design.
