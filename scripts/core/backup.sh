# shellcheck shell=bash
# backup.sh — timestamped local backup helpers for Debian XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time apart from loading dependency helpers.
#
# Globals lazily set by *_init:
#   _BACKUP_ROOT_USER    ${XDG_STATE_HOME:-$HOME/.local/state}/debian-xfce/
#                        backups/<UTC-timestamp>
#   _BACKUP_ROOT_SYSTEM  /var/backups/debian-xfce/<UTC-timestamp>
#
# API:
#   backup_user_init
#       Compute and cache _BACKUP_ROOT_USER, then create the directory.
#       Idempotent; one timestamp is reused for the entire run.
#   backup_system_init
#       Compute and cache _BACKUP_ROOT_SYSTEM, then create the directory via
#       run_system. Requires sudo. Idempotent.
#   backup_file path user|system
#       Back up an existing file or symlink under the selected backup root,
#       preserving its absolute path. No-op when path does not exist. Symlinks
#       are backed up as symlinks with cp -P, never followed.
#   backup_if_differs src dst user|system
#       Back up dst only when it exists, is not a symlink, and differs from
#       src (D6 idempotency gate). Missing or identical destinations are left
#       untouched.

_backup_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=errors.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_backup_dir/errors.sh"
# shellcheck source=environment.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_backup_dir/environment.sh"
# shellcheck source=privileges.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_backup_dir/privileges.sh"
unset _backup_dir

backup_user_init() {
    if [[ -n "${_BACKUP_ROOT_USER:-}" ]]; then
        return 0
    fi

    if [[ -z "${XDG_STATE_HOME:-}" && -z "${HOME:-}" ]]; then
        die 'cannot determine user backup directory: XDG_STATE_HOME and HOME are unset'
    fi

    local state_home="${XDG_STATE_HOME:-${HOME:-}/.local/state}"
    local timestamp
    if ! timestamp="$(date -u +%Y%m%dT%H%M%SZ)"; then
        die 'failed to compute UTC backup timestamp'
    fi

    local candidate="$state_home/debian-xfce/backups/$timestamp"
    run mkdir -p -- "$candidate"

    if [[ ! -d "$candidate" ]]; then
        die "failed to create user backup directory: $candidate"
    fi

    if ! candidate="$(cd -- "$candidate" && pwd -P)"; then
        die "failed to resolve user backup directory: $candidate"
    fi

    _BACKUP_ROOT_USER="$candidate"
}

backup_system_init() {
    if [[ -n "${_BACKUP_ROOT_SYSTEM:-}" ]]; then
        return 0
    fi

    local timestamp
    if ! timestamp="$(date -u +%Y%m%dT%H%M%SZ)"; then
        die 'failed to compute UTC backup timestamp'
    fi

    local candidate="/var/backups/debian-xfce/$timestamp"
    run_system install -d -m 0755 -- "$candidate"
    _BACKUP_ROOT_SYSTEM="$candidate"
}

backup_file() {
    if (( $# != 2 )); then
        die 'backup_file requires exactly two arguments: path and mode'
    fi

    local destination="$1"
    local mode="$2"
    case "$mode" in
        user|system)
            ;;
        *)
            die "invalid backup mode: $mode (expected user or system)"
            ;;
    esac

    if [[ ! -e "$destination" && ! -L "$destination" ]]; then
        return 0
    fi

    local backup_root
    if [[ "$mode" == "user" ]]; then
        if [[ -z "${_BACKUP_ROOT_USER:-}" ]]; then
            backup_user_init
        fi
        backup_root="$_BACKUP_ROOT_USER"
    else
        if [[ -z "${_BACKUP_ROOT_SYSTEM:-}" ]]; then
            backup_system_init
        fi
        backup_root="$_BACKUP_ROOT_SYSTEM"
    fi

    local absolute_destination="$destination"
    if [[ "$absolute_destination" != /* ]]; then
        absolute_destination="$PWD/$absolute_destination"
    fi

    local destination_parent
    local destination_base
    destination_parent="$(dirname -- "$absolute_destination")"
    destination_base="$(basename -- "$absolute_destination")"

    if [[ -d "$destination_parent" ]]; then
        if ! destination_parent="$(cd -- "$destination_parent" && pwd -P)"; then
            die "failed to resolve backup destination parent: $destination_parent"
        fi
    fi

    if [[ "$destination_parent" == "/" ]]; then
        absolute_destination="/$destination_base"
    else
        absolute_destination="${destination_parent%/}/$destination_base"
    fi

    local backup_path="$backup_root/${absolute_destination#/}"
    local backup_parent
    backup_parent="$(dirname -- "$backup_path")"

    if [[ "$mode" == "system" ]]; then
        run_system install -d -m 0755 -- "$backup_parent"
    else
        run mkdir -p -- "$backup_parent"
    fi

    if [[ -L "$destination" ]]; then
        log_warn "backup destination is a symlink; backing up the symlink itself: $absolute_destination"
    fi

    if [[ "$mode" == "system" ]]; then
        run_system cp -aP -- "$absolute_destination" "$backup_path"
    else
        run cp -aP -- "$absolute_destination" "$backup_path"
    fi
}

backup_if_differs() {
    if (( $# != 3 )); then
        die 'backup_if_differs requires exactly three arguments: src, dst, and mode'
    fi

    local source="$1"
    local destination="$2"
    local mode="$3"
    case "$mode" in
        user|system)
            ;;
        *)
            die "invalid backup mode: $mode (expected user or system)"
            ;;
    esac

    if [[ ! -e "$destination" && ! -L "$destination" ]]; then
        return 0
    fi

    if [[ ! -L "$destination" ]] && cmp -s -- "$source" "$destination"; then
        return 0
    fi

    backup_file "$destination" "$mode"
}
