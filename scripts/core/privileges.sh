# shellcheck shell=bash
# privileges.sh — sudo privilege helpers for Debian XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time apart from loading error helpers.
#
# Never use run_system for user dotfiles, xfconf-query, or other user-session
# configuration. It is only for privileged system operations.
#
# API:
#   require_sudo
#       Prompt for sudo credentials and cache them.
#   run_system command [args...]
#       Ensure sudo is cached and execute the command through sudo via run.

_privileges_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=errors.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_privileges_dir/errors.sh"
unset _privileges_dir

require_sudo() {
    if ! sudo -v; then
        die "sudo authentication failed; cannot continue"
    fi
}

# shellcheck disable=SC2120 # Public API: callers invoke run_system with a command.
run_system() {
    if (( $# < 1 )); then
        die 'run_system requires a command'
    fi

    if ! sudo -n true 2>/dev/null; then
        local sudo_v_rc=0
        sudo -v || sudo_v_rc=$?
        if (( sudo_v_rc != 0 )) || ! sudo -n true 2>/dev/null; then
            die "sudo privileges are required"
        fi
    fi

    run sudo "$@"
}
