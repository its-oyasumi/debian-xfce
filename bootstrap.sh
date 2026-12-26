#!/usr/bin/env bash
set -euo pipefail

BRANCH="main"
DEST="$HOME/debian-xfce"
FORWARDED_ARGS=()
REPO_URL="https://github.com/its-oyasumi/debian-xfce.git"

print_help() {
    printf '%s\n' \
        'Usage: bash bootstrap.sh [OPTIONS] [-- INSTALL_ARGS...]' \
        '' \
        'Clone or update debian-xfce, then run install.sh.' \
        '' \
        'Options:' \
        '  -h, --help       Show this help message and exit' \
        '  --branch NAME    Branch to clone (default: main)' \
        '  --dir PATH       Clone destination (default: ~/debian-xfce)' \
        '  --               Forward remaining arguments to install.sh' \
        '' \
        'Target: Debian 13 (trixie) + XFCE'
}

while (( $# > 0 )); do
    case "$1" in
        -h|--help)
            print_help
            exit 0
            ;;
        --branch)
            if (( $# < 2 )); then
                printf 'error: --branch requires a branch name\n' >&2
                exit 2
            fi
            BRANCH="$2"
            shift 2
            ;;
        --dir)
            if (( $# < 2 )); then
                printf 'error: --dir requires a directory path\n' >&2
                exit 2
            fi
            DEST="$2"
            shift 2
            ;;
        --)
            shift
            FORWARDED_ARGS=("$@")
            break
            ;;
        *)
            printf 'error: unknown argument: %s\n' "$1" >&2
            exit 2
            ;;
    esac
done

if ! command -v git >/dev/null 2>&1; then
    printf 'error: git is required to install; install git and try again\n' >&2
    exit 1
fi

os_release_file="/etc/os-release"
if [[ ! -f "$os_release_file" ]]; then
    printf 'error: /etc/os-release missing; cannot verify Debian\n' >&2
    exit 1
fi

distro_id=''
version_codename=''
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
    printf 'error: unsupported distribution: ID=%s; this installer targets Debian 13 (trixie) only\n' "$distro_id" >&2
    exit 1
fi

if [[ "$version_codename" != "trixie" ]]; then
    printf 'error: unsupported Debian release: %s; this installer targets Debian 13 (trixie) only\n' "$version_codename" >&2
    exit 1
fi

if [[ ! -e "$DEST" && ! -L "$DEST" ]]; then
    printf 'cloning debian-xfce into %s ...\n' "$DEST"
    if ! git clone --branch "$BRANCH" "$REPO_URL" "$DEST"; then
        printf 'error: git clone failed\n' >&2
        exit 1
    fi
elif [[ -d "$DEST/.git" ]]; then
    if ! current_branch="$(git -C "$DEST" rev-parse --abbrev-ref HEAD)"; then
        printf 'error: cannot determine current branch of existing clone at %s\n' "$DEST" >&2
        exit 1
    fi
    if [[ "$current_branch" != "$BRANCH" ]]; then
        printf 'error: existing clone at %s is on a different branch; remove it or use --dir\n' "$DEST" >&2
        exit 1
    fi
    printf 'updating existing clone at %s ...\n' "$DEST"
    if ! git -C "$DEST" fetch --all --prune; then
        printf 'error: git fetch failed for existing clone at %s\n' "$DEST" >&2
        exit 1
    fi
    if ! git -C "$DEST" pull --ff-only; then
        printf 'error: cannot update existing clone at %s (diverged or dirty); fix manually\n' "$DEST" >&2
        exit 1
    fi
else
    printf 'error: destination exists and is not a git repository: %s\n' "$DEST" >&2
    exit 1
fi

if [[ ! -f "$DEST/install.sh" ]]; then
    printf 'error: clone is missing install.sh\n' >&2
    exit 1
fi

if [[ ! -f "$DEST/config/settings.sh" ]]; then
    printf 'error: clone is missing config/settings.sh\n' >&2
    exit 1
fi

if ! cd "$DEST"; then
    printf 'error: cannot change directory to %s\n' "$DEST" >&2
    exit 1
fi

exec bash ./install.sh "${FORWARDED_ARGS[@]+"${FORWARDED_ARGS[@]}"}"
