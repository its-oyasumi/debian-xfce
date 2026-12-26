#!/usr/bin/env bash
set -euo pipefail

_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly _REPO_ROOT

# shellcheck source=scripts/core/logging.sh
source "$_REPO_ROOT/scripts/core/logging.sh"
# shellcheck source=scripts/core/errors.sh
source "$_REPO_ROOT/scripts/core/errors.sh"
# shellcheck source=scripts/core/environment.sh
source "$_REPO_ROOT/scripts/core/environment.sh"
# shellcheck source=scripts/core/confirm.sh
source "$_REPO_ROOT/scripts/core/confirm.sh"

require_file "$_REPO_ROOT/config/settings.sh"
# shellcheck source=config/settings.sh
source "$_REPO_ROOT/config/settings.sh"

export AUTO_CONFIRM LOG_FILE

print_help() {
    printf '%s\n' \
        'Usage: bash install.sh [OPTIONS]' \
        '' \
        'Options:' \
        '  -h, --help       Show this help message and exit' \
        '  --version        Show installer version and exit' \
        '  --auto-confirm   Enable unattended mode (AUTO_CONFIRM=true)' \
        '  --dry-run        Not implemented yet' \
        '' \
        'Environment variables:' \
        '  AUTO_CONFIRM     true or false (default: false)' \
        '  LOG_FILE         Log file path (default: state directory)' \
        '' \
        'Target: Debian 13 (trixie) + XFCE'
}

while (( $# > 0 )); do
    case "$1" in
        -h|--help)
            print_help
            exit 0
            ;;
        --version)
            echo "debian-xfce install.sh $VERSION"
            exit 0
            ;;
        --auto-confirm)
            AUTO_CONFIRM=true
            export AUTO_CONFIRM
            shift
            ;;
        --dry-run)
            die "--dry-run is not implemented yet"
            ;;
        --)
            shift
            if (( $# > 0 )); then
                die "no positional arguments accepted"
            fi
            break
            ;;
        *)
            die "unknown argument: $1"
            ;;
    esac
done

if [[ -n "$LOG_FILE" ]]; then
    log_init "$LOG_FILE"
else
    log_init
fi
log_info "log file: $_LOG_FILE"

require_non_root
resolve_target_user
log_info "target user: $_TARGET_USER"

require_debian
log_info "target distribution: Debian $DEBIAN_CODENAME"

require_xfce
log_info "XFCE detected"

require_network
log_info "network: OK"

if (( ${#MODULES[@]} == 0 )); then
    log_warn "no modules configured in config/settings.sh — nothing to execute"
else
    for module in "${MODULES[@]}"; do
        module_path="$_REPO_ROOT/$module"
        if [[ ! -f "$module_path" ]]; then
            die "module not found: $module_path"
        fi
        log_info "running module: $module"
        if ! bash "$module_path"; then
            die "module failed: $module"
        fi
        log_success "module completed: $module"
    done
fi

log_success "debian-xfce installer finished"
