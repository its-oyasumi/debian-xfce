# shellcheck shell=bash
# settings.sh — user-editable project settings for debian-xfce.
#
# Sourced by install.sh. Only variable assignments; safe to source with no
# side effects. Values may be overridden via the environment where sensible.

# shellcheck disable=SC2034 # Consumed by install.sh after sourcing.
VERSION="0.1.0"
# shellcheck disable=SC2034 # Consumed by install.sh after sourcing.
DEBIAN_CODENAME="trixie"                # D1
AUTO_CONFIRM="${AUTO_CONFIRM:-false}"   # D5; validated by confirm.sh
LOG_FILE="${LOG_FILE:-}"                # empty = default log path from logging.sh

# Ordered list of module scripts (relative to repo root); empty for now.
# Intended Phase 4+ population (exact module names TBD):
# MODULES=(
#     # Phase 4:
#     # scripts/system/apt.sh
#     # scripts/system/sources.sh
#     # scripts/system/flatpak.sh
#     # Phase 5:
#     # scripts/services/audio.sh
#     # scripts/services/network.sh
#     # scripts/services/bluetooth.sh
#     # Phase 6: applications
#     # Phase 7: appearance
#     # Phase 8: xfce
#     # Phase 9: dotfiles deployment
#     # Phase 10: development/tools.sh
#     # Phase 11: cleanup, boot, security, updates
#     # Phase 12: verification
# )
# shellcheck disable=SC2034 # Consumed by install.sh after sourcing.
MODULES=()
