#!/usr/bin/env bash
set -euo pipefail

program="@program@"
fallback_path="@fallbackPath@"
default_git="@git@"
default_cc="@defaultCC@"
libexec="@libexec@"

args=("$@")
position=0

seek_word() {
  while ((position < ${#args[@]})); do
    case "${args[position]}" in
      --db | --store-branch | --color | --format | --self-profile-trace)
        position=$((position + 2))
        ;;
      --db=* | --store-branch=* | --color=* | --format=* | --self-profile-trace=* | --json | --no-color | --frozen | --self-profile | --self-profile-json | --all-errors)
        position=$((position + 1))
        ;;
      *)
        return
        ;;
    esac
  done
}

refuse() {
  printf '%s %s is disabled in Nix-managed installs; update the local Blood package in the NixOS configuration.\n' "$program" "$1" >&2
  exit 2
}

refuse_self_update() {
  seek_word
  case "${args[position]:-}" in
    update)
      refuse update
      ;;
    toolchain)
      position=$((position + 1))
      seek_word
      if [[ "${args[position]:-}" == -- ]]; then
        position=$((position + 1))
      fi
      case "${args[position]:-}" in
        install | default)
          refuse "toolchain ${args[position]}"
          ;;
      esac
      ;;
  esac
}

targets=()
collect_targets() {
  local arg expect_target=0
  for arg in "$@"; do
    if ((expect_target)); then
      targets+=("$arg")
      expect_target=0
      continue
    fi
    case "$arg" in
      --)
        return
        ;;
      --target)
        expect_target=1
        ;;
      --target=*)
        targets+=("${arg#--target=}")
        ;;
    esac
  done
}

refuse_self_update

collect_targets "$@"
cc="$default_cc"
for target in "${targets[@]}"; do
  case "$target" in
    *android* | *ios* | *maccatalyst* | *tvos* | *visionos* | *xros* | *watchos*)
      cc=
      ;;
    wasm* | wasi*)
      export NIX_HARDENING_ENABLE=
      ;;
  esac
done
if [[ -n "$cc" ]]; then
  export BLOOD_CC="${BLOOD_CC:-$cc}"
fi
export PATH="${PATH:+$PATH:}$fallback_path"
export BLOOD_GIT="${BLOOD_GIT:-$default_git}"
export BLOOD_TOOLCHAIN="${BLOOD_TOOLCHAIN:-local}"
exec "$libexec/$program" "$@"
