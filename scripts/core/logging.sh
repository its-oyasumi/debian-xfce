# shellcheck shell=bash
# logging.sh — logging helpers for Debian XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time.
#
# Globals set by log_init:
#   _LOG_FILE         Canonical path to the active log file.
#   _LOG_INITIALIZED  "true" once log_init has completed successfully.
#
# API:
#   log_init [path]
#       Initialize logging. With no path and an existing initialization, this
#       is a no-op. An explicit path re-points logging to that file. Otherwise
#       LOG_FILE from the environment is used, then the default state path.
#   log_info "message"
#       Write a timestamped [INFO] line to stdout and the log file.
#   log_warn "message"
#       Write a timestamped [WARN] line to stderr and the log file.
#   log_error "message"
#       Write a timestamped [ERROR] line to stderr and the log file.
#   log_success "message"
#       Write a timestamped [ OK ] line to stdout and the log file.

# shellcheck disable=SC2120 # Public API accepts an optional log path.
log_init() {
    if (( $# > 1 )); then
        printf 'logging: log_init accepts at most one path argument\n' >&2
        return 2
    fi

    if (( $# == 0 )) && [[ "${_LOG_INITIALIZED:-false}" == "true" ]]; then
        return 0
    fi

    local target_path
    if (( $# == 1 )); then
        if [[ -z "$1" ]]; then
            printf 'logging: log path must not be empty\n' >&2
            return 2
        fi
        target_path="$1"
    elif [[ -n "${LOG_FILE:-}" ]]; then
        target_path="$LOG_FILE"
    else
        local state_home="${XDG_STATE_HOME:-$HOME/.local/state}"
        local file_timestamp
        file_timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
        target_path="$state_home/debian-xfce/logs/install-$file_timestamp.log"
    fi

    local target_dir
    local target_base
    target_dir="$(dirname -- "$target_path")"
    target_base="$(basename -- "$target_path")"

    if [[ -d "$target_path" ]]; then
        printf 'logging: log path is a directory: %s\n' "$target_path" >&2
        return 1
    fi

    if ! mkdir -p -- "$target_dir"; then
        printf 'logging: failed to create log directory: %s\n' "$target_dir" >&2
        return 1
    fi

    if [[ ! -e "$target_path" ]]; then
        if ! touch -- "$target_path"; then
            printf 'logging: failed to create log file: %s\n' "$target_path" >&2
            return 1
        fi
    fi

    if [[ ! -f "$target_path" || ! -w "$target_path" ]]; then
        printf 'logging: log file is not writable: %s\n' "$target_path" >&2
        return 1
    fi

    local canonical_dir
    if ! canonical_dir="$(cd -- "$target_dir" && pwd -P)"; then
        printf 'logging: failed to resolve log directory: %s\n' "$target_dir" >&2
        return 1
    fi

    _LOG_FILE="$canonical_dir/$target_base"
    _LOG_INITIALIZED=true
}

_log_emit() {
    local label="$1"
    local message="$2"
    local stream="$3"

    if [[ "${_LOG_INITIALIZED:-false}" != "true" || -z "${_LOG_FILE:-}" ]]; then
        # shellcheck disable=SC2119 # Auto-initialization intentionally passes no path.
        log_init || return 1
    fi

    local timestamp
    timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    if [[ "$stream" == "stderr" ]]; then
        printf '%s %s %s\n' "$timestamp" "$label" "$message" >&2
    else
        printf '%s %s %s\n' "$timestamp" "$label" "$message"
    fi

    if ! printf '%s %s %s\n' "$timestamp" "$label" "$message" >> "$_LOG_FILE"; then
        printf 'logging: failed to write to log file: %s\n' "$_LOG_FILE" >&2
        return 1
    fi
}

log_info() {
    if (( $# != 1 )); then
        printf 'logging: log_info requires exactly one message argument\n' >&2
        return 2
    fi
    _log_emit '[INFO]' "$1" 'stdout'
}

log_warn() {
    if (( $# != 1 )); then
        printf 'logging: log_warn requires exactly one message argument\n' >&2
        return 2
    fi
    _log_emit '[WARN]' "$1" 'stderr'
}

log_error() {
    if (( $# != 1 )); then
        printf 'logging: log_error requires exactly one message argument\n' >&2
        return 2
    fi
    _log_emit '[ERROR]' "$1" 'stderr'
}

log_success() {
    if (( $# != 1 )); then
        printf 'logging: log_success requires exactly one message argument\n' >&2
        return 2
    fi
    _log_emit '[ OK ]' "$1" 'stdout'
}
