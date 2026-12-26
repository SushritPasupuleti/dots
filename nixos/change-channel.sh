#!/usr/bin/env bash

set -Eeuo pipefail

usage() {
    cat <<'EOF'
Usage:
  sudo ./nixos/change-channel.sh <release>

Examples:
  sudo ./nixos/change-channel.sh 26.11
  sudo ./nixos/change-channel.sh nixos-26.11

This replaces the root user's nixos and stable channels with:
  https://channels.nixos.org/nixos-<release>
then updates the channels and runs nixos-rebuild switch.
EOF
}

if [[ $# -ne 1 || ${1:-} == "-h" || ${1:-} == "--help" ]]; then
    usage
    exit 0
fi

if [[ $EUID -ne 0 ]]; then
    echo "Error: this script must run as root (try: sudo $0 $1)" >&2
    exit 1
fi

if [[ ! -e /etc/NIXOS ]]; then
    echo "Error: /etc/NIXOS not found; this script is intended for NixOS." >&2
    exit 1
fi

release=${1#nixos-}
if [[ ! $release =~ ^[0-9]{2}\.[0-9]{2}$ ]]; then
    echo "Error: invalid release '$1'. Use a release such as 26.11." >&2
    exit 1
fi

channel_url="https://channels.nixos.org/nixos-$release"

for command in nix-channel nixos-rebuild; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Error: required command '$command' was not found." >&2
        exit 1
    fi
done

old_channels=$(nix-channel --list || true)
printf 'Current channels:\n%s\n' "${old_channels:-  (none)}"
printf '\nMoving nixos and stable to %s...\n' "$channel_url"

nix-channel --remove nixos || true
nix-channel --remove stable || true
nix-channel --add "$channel_url" nixos
nix-channel --add "$channel_url" stable
nix-channel --update

printf '\nUpdated channels:\n'
nix-channel --list

printf '\nRebuilding NixOS...\n'
if ! nixos-rebuild switch; then
    echo "Error: nixos-rebuild switch failed." >&2

    # Restore the previous nixos/stable channel definitions if possible.
    while read -r old_name old_url; do
        [[ -n ${old_name:-} ]] || continue
        case "$old_name" in
            nixos|stable)
                nix-channel --remove "$old_name" >/dev/null 2>&1 || true
                nix-channel --add "$old_url" "$old_name" >/dev/null 2>&1 || true
                ;;
        esac
    done <<< "$old_channels"

    if [[ -n $old_channels ]]; then
        nix-channel --update >/dev/null 2>&1 || true
        echo "Restored previous nixos/stable channel definitions." >&2
    fi
    exit 1
fi

printf '\nNixOS successfully rebuilt with channel %s.\n' "$channel_url"
