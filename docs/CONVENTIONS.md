# Bash Coding Conventions

## 1. Scope

These conventions apply to all future Bash scripts in this repository, including `install.sh`, `bootstrap.sh`, core helpers in `scripts/core/`, modules under `scripts/`, and test scripts.

They implement the confirmed decisions, especially D5 (standalone subprocess modules) and D6 (backups and logging).

## 2. Script Header and Strict Mode

Every script starts with:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

- Use `#!/usr/bin/env bash`; do not use `/bin/sh`.
- Do not remove, weaken, or conditionally disable strict mode.
- Do not assume the caller has already enabled strict mode.

## 3. Quoting

Always quote variables and expansions:

```bash
"$variable"
"${array[@]}"
"$@"
"$(command)"
```

Never rely on unquoted word splitting or pathname expansion.

## 4. Naming

- Use `UPPERCASE` for constants and global variables, such as `REPO_ROOT` and `DEBIAN_CODENAME`.
- Use lowercase names declared with `local` for function-scoped variables:

```bash
local destination="$1"
```

- Use `snake_case` for function names, such as `log_info` and `run_system`.
- Function names must describe one clear action.

## 5. Module Interface and `$REPO_ROOT`

Modules are standalone subprocess scripts (D5).

- Each module under `scripts/` performs one primary task, runs independently, and exits `0` on success or non-zero on failure.
- `install.sh` invokes each module with `bash "$module"`; it must not source modules into the installer process.
- Each module sources the required `scripts/core/*.sh` helpers through `$REPO_ROOT`.
- Modules must be runnable standalone, for example `bash scripts/system/apt.sh`.
- Derive `$REPO_ROOT` from `BASH_SOURCE[0]`, never from `$PWD` or the caller's current working directory.

For a module at `scripts/<area>/<module>.sh`:

```bash
REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
```

For a root-level script such as `install.sh` or `bootstrap.sh`:

```bash
REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
```

Source core helpers using the resolved path:

```bash
# shellcheck source=scripts/core/logging.sh
source "$REPO_ROOT/scripts/core/logging.sh"
```

Load only the core helpers the script needs. A module must not depend on the caller's working directory or on state from a previous module.

Modules should compute their own repo root from `$0` before sourcing anything, and source core libs via absolute paths (`$_REPO_ROOT/scripts/core/*.sh`). `resolve_repo_root` works when sourced via absolute path or when cwd is the repo root; it is a fallback, not a general-purpose resolver.

## 6. Error Handling

- Use `die` for fatal errors. `die` logs through `log_error` and exits non-zero.
- When a fatal condition is handled inline, call `log_error` and then exit non-zero.
- Check critical command results explicitly; strict mode alone is not sufficient.
- Never use `|| true` to hide a failure.
- Never use `2>/dev/null` to hide a failure.
- Do not silently skip failed installation operations. If an operation is genuinely optional, make it explicitly configurable instead of suppressing its failure.

`scripts/core/errors.sh` provides `die`, `run`, `require_command`, `require_file`, and `require_dir`. To capture a failing command under `set -e`, use `run` or the `local rc=0; "$@" || rc=$?` pattern; do not replace it with `|| true`.

## 7. Logging

- Use `log_info`, `log_warn`, and `log_error` from `scripts/core/logging.sh`.
- Do not use `echo` for status messages.
- Do not write log files directly; logging helpers own log paths and permissions (D6).
- Interactive confirmation prompts belong to `scripts/core/confirm.sh`.

## 8. Privilege Discipline

- Use the `run_system` helper from `scripts/core/privileges.sh` for system operations that require root.
- Modules must not call `sudo` directly outside the privilege helper.
- Never use `sudo` for user dotfiles, `xfconf-query`, or other user-session configuration.
- Request sudo only for operations that require it.
- Never run the entire installer as root.

## 9. Idempotency and Change Safety

Use a check-before-change pattern:

- Inspect current state before modifying it.
- Back up an existing destination only when it differs from the source. Use `cmp -s` and skip the backup when it succeeds.
- Use the backup and deployment helpers from `scripts/core/backup.sh` and `scripts/core/dotfiles.sh` rather than reimplementing them.
- Do not create duplicate configuration entries, APT repositories, autostart entries, or keyboard shortcuts.
- Update or replace existing entries instead of appending duplicates.
- Copy files instead of creating symlinks.
- Re-running a module must converge on the same system state without corrupting existing configuration.

## 10. ShellCheck

- Every script must pass ShellCheck clean.
- Run ShellCheck for each module before marking its task complete.
- Use `shellcheck disable=` only for a genuine false positive, and include an inline reason comment:

```bash
# shellcheck disable=SC2034 # Variable is read by the caller after sourcing
```

Do not add file-wide or unexplained ShellCheck disables.

## 11. File Layout and State

Files in `scripts/core/` are sourced libraries. They must NOT contain `set -euo pipefail` — strict mode is set by the calling module. They must be side-effect-free at source time.

- Give each script one primary responsibility.
- Keep shared helpers in `scripts/core/*.sh` and avoid duplicating them across modules.
- Do not share mutable global state across modules; each module runs in its own subprocess.
- Treat loaded configuration values as read-only unless a helper explicitly owns that state.
- Avoid circular dependencies between modules. Follow the execution order in `docs/ARCHITECTURE.md`.

## 12. Packages and Sources

- Do not invent package names, repository URLs, download URLs, or checksums.
- Any script that installs a package must use a package name verified for Debian 13 (`trixie`).
- The package availability table is TBD in Phase 2. Until a package is verified against Trixie (for example with `apt-cache policy <pkg>`), do not add unverified package names to scripts.
- Use only approved external sources and builds from `docs/DECISIONS.md`.
