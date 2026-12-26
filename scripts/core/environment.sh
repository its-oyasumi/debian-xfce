# shellcheck shell=bash
# environment.sh — environment validation helpers for Debian XFCE setup scripts.
#
# Sourced library. Strict mode is set by the calling module.
# Side-effect-free at source time. Globals are populated lazily by the
# resolver functions.
#
# Globals:
#   _REPO_ROOT     Absolute path to the repository root (set by resolve_repo_root).
#   _TARGET_USER   Non-root user the installer runs as (set by resolve_target_user).
#
# API:
#   resolve_repo_root
#       Resolve and validate the repository root. Idempotent.
#   require_non_root
#       Die when running as root.
#   resolve_target_user
#       Resolve and validate the target non-root user. Idempotent.
#   require_debian
#       Require Debian 13 (trixie).
#   require_xfce
#       Require xfce4-session; warn about missing panel or xfconfd.
#   require_network
#       Verify internet connectivity, preferring ping and falling back to curl.

_environment_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=errors.sh
# shellcheck disable=SC1091 # Source path is resolved at runtime via BASH_SOURCE.
source "$_environment_dir/errors.sh"
unset _environment_dir

resolve_repo_root() {
    if [[ -n "${_REPO_ROOT:-}" ]]; then
        return 0
    fi

    local candidate
    candidate="$(dirname -- "$(dirname -- "$(dirname -- "${BASH_SOURCE[0]}")")")"

    if ! candidate="$(cd -- "$candidate" && pwd -P)"; then
        die "not inside the debian-xfce repository: cannot resolve repository root"
    fi

    if [[ ! -d "$candidate" ]]; then
        die "not inside the debian-xfce repository: $candidate"
    fi

    if [[ ! -f "$candidate/install.sh" && ! -f "$candidate/config/settings.sh" ]]; then
        die "not inside the debian-xfce repository: $candidate"
    fi

    _REPO_ROOT="$candidate"
}

require_non_root() {
    if (( EUID == 0 )); then
        die "do not run this installer as root; run as a normal user, sudo is invoked only for system operations"
    fi
}

resolve_target_user() {
    if [[ -n "${_TARGET_USER:-}" ]]; then
        return 0
    fi

    local candidate
    if [[ -n "${SUDO_USER:-}" ]]; then
        candidate="$SUDO_USER"
    elif (( EUID != 0 )); then
        if ! candidate="$(id -un)"; then
            die "cannot determine current user"
        fi
    else
        die "cannot determine target user (running as root without SUDO_USER)"
    fi

    if ! id "$candidate" >/dev/null 2>&1; then
        die "target user does not exist: $candidate"
    fi

    _TARGET_USER="$candidate"
}

require_debian() {
    local os_release_file="/etc/os-release"
    if [[ ! -f "$os_release_file" ]]; then
        die "cannot verify Debian: /etc/os-release missing"
    fi

    local distro_id=''
    local version_codename=''
    local key value
    while IFS='=' read -r key value; do
        case "$key" in
            ID) distro_id="$value" ;;
            VERSION_CODENAME) version_codename="$value" ;;
        esac
    done < "$os_release_file"

    distro_id="${distro_id#\"}"
    distro_id="${distro_id%\"}"
    distro_id="${distro_id#\'}"
    distro_id="${distro_id%\'}"
    version_codename="${version_codename#\"}"
    version_codename="${version_codename%\"}"
    version_codename="${version_codename#\'}"
    version_codename="${version_codename%\'}"

    if [[ "$distro_id" != "debian" ]]; then
        die "unsupported distribution: ID=$distro_id; this installer targets Debian only"
    fi

    if [[ "$version_codename" != "trixie" ]]; then
        die "unsupported Debian release: codename=$version_codename; this installer targets Debian 13 (trixie) only (D1)"
    fi
}

require_xfce() {
    if ! command -v xfce4-session >/dev/null 2>&1; then
        die "XFCE not detected; install XFCE before running this installer"
    fi

    if ! command -v xfce4-panel >/dev/null 2>&1; then
        log_warn "xfce4-panel not found; panel may be installed differently"
    fi

    if ! pgrep -x xfconfd >/dev/null 2>&1; then
        log_warn "xfconfd is not running; XFCE settings may not apply until you log into an XFCE session"
    fi
}

require_network() {
    local has_ping=false
    local has_curl=false

    if command -v ping >/dev/null 2>&1; then
        has_ping=true
        if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
            return 0
        fi
    fi

    if command -v curl >/dev/null 2>&1; then
        has_curl=true
        if curl -fsS --max-time 5 https://deb.debian.org >/dev/null 2>&1; then
            return 0
        fi
    fi

    if [[ "$has_ping" == "false" && "$has_curl" == "false" ]]; then
        log_warn "neither ping nor curl is available; cannot verify internet connectivity"
        return 0
    fi

    die "no internet connectivity detected"
}
