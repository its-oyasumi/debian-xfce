# shellcheck shell=bash
# dotfiles.sh — file-copy dotfile deployment helpers for Debian XFCE setup
# scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time apart from loading dependency helpers.
#
# Deployment copies files; it never creates symlinks. Existing destinations
# are backed up through backup_if_differs before an overwrite.
#
# API:
#   deploy_dotfile src dst [user|system]
#       Deploy one regular file. Mode defaults to "user". Creates missing
#       parent directories. If dst is a symlink, backs up the symlink, warns,
#       removes it, and deploys a regular file copy. Verifies with cmp -s.
#   deploy_dir src_dir dst_dir [user|system]
#       Recursively deploy regular files from src_dir into dst_dir using
#       deploy_dotfile. Mode defaults to "user". Creates missing destination
#       directories. Does not delete files present in dst_dir but absent from
#       src_dir (no sync or rsync-style deletion).

_dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=errors.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_dotfiles_dir/errors.sh"
# shellcheck source=environment.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_dotfiles_dir/environment.sh"
# shellcheck source=backup.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_dotfiles_dir/backup.sh"
unset _dotfiles_dir

_dotfiles_validate_mode() {
    local mode="$1"
    case "$mode" in
        user|system)
            ;;
        *)
            die "invalid deployment mode: $mode (expected user or system)"
            ;;
    esac
}

_dotfiles_ensure_dir() {
    local directory="$1"
    local mode="$2"

    if [[ -L "$directory" ]]; then
        die "dotfile destination directory is a symlink: $directory"
    fi

    if [[ -d "$directory" ]]; then
        return 0
    fi

    if [[ -e "$directory" ]]; then
        die "dotfile destination parent is not a directory: $directory"
    fi

    if [[ "$mode" == "system" ]]; then
        run_system install -d -m 0755 -- "$directory"
    else
        run mkdir -p -- "$directory"
    fi

    if [[ ! -d "$directory" || -L "$directory" ]]; then
        die "failed to create dotfile destination directory: $directory"
    fi
}

deploy_dotfile() {
    if (( $# < 2 || $# > 3 )); then
        die 'deploy_dotfile requires src, dst, and an optional mode'
    fi

    local source="$1"
    local destination="$2"
    local mode="${3:-user}"
    _dotfiles_validate_mode "$mode"

    require_file "$source"

    local destination_parent
    destination_parent="$(dirname -- "$destination")"
    _dotfiles_ensure_dir "$destination_parent" "$mode"

    if [[ -d "$destination" && ! -L "$destination" ]]; then
        die "dotfile destination is a directory: $destination"
    fi

    backup_if_differs "$source" "$destination" "$mode"

    if [[ -L "$destination" ]]; then
        log_warn "dotfile destination is a symlink; replacing it with a regular file copy: $destination"
        if [[ "$mode" == "system" ]]; then
            run_system rm -- "$destination"
        else
            run rm -- "$destination"
        fi
    fi

    if [[ "$mode" == "system" ]]; then
        run_system cp -a -- "$source" "$destination"
    else
        run cp -a -- "$source" "$destination"
    fi

    if ! cmp -s -- "$source" "$destination"; then
        die "deployment verification failed: $destination"
    fi
}

_dotfiles_deploy_contents() {
    local source_dir="$1"
    local destination_dir="$2"
    local mode="$3"

    local had_nullglob=false
    local had_dotglob=false
    if shopt -q nullglob; then
        had_nullglob=true
    fi
    if shopt -q dotglob; then
        had_dotglob=true
    fi

    shopt -s nullglob dotglob
    local -a entries=("$source_dir"/*)
    if [[ "$had_nullglob" == "false" ]]; then
        shopt -u nullglob
    fi
    if [[ "$had_dotglob" == "false" ]]; then
        shopt -u dotglob
    fi

    local entry
    local name
    local target
    for entry in "${entries[@]}"; do
        name="$(basename -- "$entry")"
        target="$destination_dir/$name"

        if [[ -L "$entry" ]]; then
            die "symlinks are not supported in dotfile sources: $entry"
        elif [[ -d "$entry" ]]; then
            _dotfiles_ensure_dir "$target" "$mode"
            _dotfiles_deploy_contents "$entry" "$target" "$mode"
        elif [[ -f "$entry" ]]; then
            deploy_dotfile "$entry" "$target" "$mode"
        else
            die "unsupported file type in dotfile source: $entry"
        fi
    done
}

deploy_dir() {
    if (( $# < 2 || $# > 3 )); then
        die 'deploy_dir requires src_dir, dst_dir, and an optional mode'
    fi

    local source_dir="$1"
    local destination_dir="$2"
    local mode="${3:-user}"
    _dotfiles_validate_mode "$mode"

    require_dir "$source_dir"
    _dotfiles_ensure_dir "$destination_dir" "$mode"
    _dotfiles_deploy_contents "$source_dir" "$destination_dir" "$mode"
}
