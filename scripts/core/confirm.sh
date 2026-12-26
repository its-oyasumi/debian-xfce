# shellcheck shell=bash
# confirm.sh — interactive and AUTO_CONFIRM confirmation helpers for Debian
# XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time apart from loading error helpers.
#
# AUTO_CONFIRM resolution: a non-empty AUTO_CONFIRM value (environment or
# caller-set global), otherwise "false". Only "true" and "false" are valid.
#
# API:
#   confirm "prompt" [--default-no]
#       Confirm before a normal operation. With AUTO_CONFIRM=true, log the
#       auto-confirmation and return 0. Otherwise prompt on stderr and read
#       from /dev/tty; return 0 only for y, Y, yes, or YES. Missing tty warns
#       and returns 1. NO is always the default; --default-no is accepted for
#       future extension.
#   confirm_or_die "prompt" [--default-no]
#       Call confirm and die if the user does not confirm.
#   confirm_always "prompt"
#       Always prompt on /dev/tty, ignoring AUTO_CONFIRM. Used for destructive
#       operations that require explicit confirmation in both modes (D7, D9).
#       Dies when no interactive terminal is available.

_confirm_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=errors.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_confirm_dir/errors.sh"
unset _confirm_dir

_confirm_auto_enabled() {
    local value="${AUTO_CONFIRM:-false}"
    case "$value" in
        true)
            return 0
            ;;
        false)
            return 1
            ;;
        *)
            die "invalid AUTO_CONFIRM value: $value (expected true or false)"
            ;;
    esac
}

# Return 0 for yes, 1 for no/EOF, and 2 when /dev/tty cannot be opened.
_confirm_prompt_tty() {
    local prompt="$1"
    local tty_fd

    if ! { exec {tty_fd}</dev/tty; } 2>/dev/null; then
        return 2
    fi

    printf '%s [y/N]: ' "$prompt" >&2

    local response=''
    local read_rc=0
    IFS= read -r -u "$tty_fd" response || read_rc=$?
    exec {tty_fd}<&-

    if (( read_rc != 0 )); then
        return 1
    fi

    case "$response" in
        y|Y|yes|YES)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

confirm() {
    if (( $# < 1 || $# > 2 )); then
        die 'confirm requires a prompt and an optional --default-no flag'
    fi

    local prompt="$1"
    if (( $# == 2 )) && [[ "$2" != "--default-no" ]]; then
        die "unsupported confirm option: $2"
    fi

    if _confirm_auto_enabled; then
        log_info "auto-confirmed: $prompt"
        return 0
    fi

    local prompt_rc=0
    _confirm_prompt_tty "$prompt" || prompt_rc=$?
    if (( prompt_rc == 0 )); then
        return 0
    fi
    if (( prompt_rc == 2 )); then
        log_warn "cannot prompt (no tty); assuming NO for: $prompt"
    fi
    return 1
}

confirm_or_die() {
    local prompt="${1:-}"
    local confirm_rc=0
    confirm "$@" || confirm_rc=$?
    if (( confirm_rc != 0 )); then
        die "aborted by user: $prompt"
    fi
}

confirm_always() {
    if (( $# != 1 )); then
        die 'confirm_always requires exactly one argument'
    fi

    local prompt_rc=0
    _confirm_prompt_tty "$1" || prompt_rc=$?
    if (( prompt_rc == 2 )); then
        die "cannot prompt: destructive operation requires interactive confirmation"
    fi
    return "$prompt_rc"
}
