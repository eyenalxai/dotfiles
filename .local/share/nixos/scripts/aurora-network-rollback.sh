#!/bin/sh
set -u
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
if ! nix-env -p /nix/var/nix/profiles/system --switch-generation "$prev_generation"; then
  echo "aurora-network-rollback: failed to switch profile to generation $prev_generation" >&2
  exit 1
fi
prev_target="$(readlink -f /nix/var/nix/profiles/system)"
if [ ! -x "$prev_target/bin/switch-to-configuration" ]; then
  echo "aurora-network-rollback: missing switch-to-configuration in $prev_target" >&2
  exit 1
fi
status=0
"$prev_target/bin/switch-to-configuration" switch || status=1
"$prev_target/bin/switch-to-configuration" boot || status=1
systemctl start NetworkManager wpa_supplicant 2>/dev/null || true
exit "$status"
