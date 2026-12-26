# shellcheck shell=bash
# errors.sh — fatal error and validation helpers for Debian XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time apart from loading logging helpers.
#
# API:
#   die "message" [exit_code]
#       Log the message with log_error and exit non-zero. The optional exit
#       code defaults to 1 and must be an integer between 1 and 255.
#   run command [args...]
#       Execute a command and capture its exit status without set -e aborting
#       first. On failure, call die with the quoted command and exit code.
#   require_command name
#       Fail unless name resolves to an available command.
#   require_file path
#       Fail unless path is an existing regular file.
#   require_dir path
#       Fail unless path is an existing directory.

_errors_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=logging.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_errors_dir/logging.sh"
unset _errors_dir

die() {
    if (( $# < 1 || $# > 2 )); then
        log_error 'die requires a message and an optional exit code'
        exit 2
    fi

    local message="$1"
    local exit_code="${2:-1}"

    if [[ ! "$exit_code" =~ ^[1-9][0-9]*$ ]] || (( exit_code > 255 )); then
        log_error 'die exit code must be an integer between 1 and 255'
        exit 2
    fi

    log_error "$message"
    exit "$exit_code"
}

# shellcheck disable=SC2120 # Public API: callers invoke run with arguments.
run() {
    if (( $# < 1 )); then
        die 'run requires a command'
    fi

    local quoted_command=''
    local arg
    for arg in "$@"; do
        quoted_command+="$(printf '%q ' "$arg")"
    done
    quoted_command="${quoted_command% }"

    local rc=0
    "$@" || rc=$?

    if (( rc != 0 )); then
        die "run: $quoted_command exited with code $rc"
    fi

    return 0
}

# shellcheck disable=SC2120 # Public API: callers invoke require_command with an argument.
require_command() {
    if (( $# != 1 )); then
        die 'require_command requires exactly one argument'
    fi

    if ! command -v "$1" >/dev/null 2>&1; then
        die "required command not found: $1"
    fi
}

# shellcheck disable=SC2120 # Public API: callers invoke require_file with an argument.
require_file() {
    if (( $# != 1 )); then
        die 'require_file requires exactly one argument'
    fi

    if [[ ! -f "$1" ]]; then
        die "required file not found: $1"
    fi
}

# shellcheck disable=SC2120 # Public API: callers invoke require_dir with an argument.
require_dir() {
    if (( $# != 1 )); then
        die 'require_dir requires exactly one argument'
    fi

    if [[ ! -d "$1" ]]; then
        die "required directory not found: $1"
    fi
}
