#!/bin/sh
set -eu
if [ "$#" -ne 2 ]; then
  echo "usage: $0 <new-system-target> <previous-generation-number>" >&2
  exit 2
fi
new_target="$1"
prev_generation="$2"
export PATH="/run/current-system/sw/bin:/run/wrappers/bin:/nix/var/nix/profiles/default/bin:$PATH"
cur="$(readlink -f /nix/var/nix/profiles/system)"
if [ "$cur" != "$new_target" ]; then
  exit 0
fi
nix-env -p /nix/var/nix/profiles/system --switch-generation "$prev_generation"
prev_target="$(readlink -f /nix/var/nix/profiles/system)"
"$prev_target/bin/switch-to-configuration" switch
"$prev_target/bin/switch-to-configuration" boot || true
systemctl start NetworkManager wpa_supplicant 2>/dev/null || true
