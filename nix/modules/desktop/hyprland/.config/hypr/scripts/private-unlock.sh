#!/usr/bin/env nix
#! nix shell nixpkgs#bash nixpkgs#coreutils nixpkgs#openssl nixpkgs#zenity nixpkgs#util-linux --command bash
set -euo pipefail

# only one prompt at a time
exec 9>"$XDG_RUNTIME_DIR/private-unlock.lock"
flock -n 9 || exit 0

hash=$(<"$HOME/.config/hypr/scripts/private.hash")
salt=$(cut -d'$' -f3 <<<"$hash")
pw=$(zenity --password --title="Private workspace") || exit 1

if [[ $(printf '%s' "$pw" | openssl passwd -6 -salt "$salt" -stdin) == "$hash" ]]; then
  hyprctl eval 'private_open()'
fi
