#!/usr/bin/env bash
# Prints the formulae changed since a base ref, one per line. Prints nothing when the
# change touches anything else, which tells validate-formulae.sh to check every formula.
set -euo pipefail
cd "$(dirname "$0")/.."
base="$(git merge-base "${1:?usage: $0 <base-ref>}" HEAD)"
validator=scripts/validate-formulae.sh

# Drops the pinned foundry-cli release values that update-foundry-cli.sh rewrites.
without_pins() { grep -Ev '^  expected_foundry_[a-z0-9_]+='; }

formulae=()
while IFS= read -r path; do
  case "${path}" in
    Formula/*.rb)
      name="${path#Formula/}"
      formulae+=("${name%.rb}")
      ;;
    "${validator}")
      cmp -s <(git show "${base}:${validator}" | without_pins) <(git show "HEAD:${validator}" | without_pins) || exit 0
      formulae+=(foundry-cli)
      ;;
    *)
      exit 0
      ;;
  esac
done < <(git diff --name-only "${base}" HEAD)

if ((${#formulae[@]})); then
  printf '%s\n' "${formulae[@]}" | sort -u
fi
