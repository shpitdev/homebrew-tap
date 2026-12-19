#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

if (($# == 0)); then
  set -- auto
fi

if [[ "$1" == "auto" ]]; then
  formulae=(tabex)
elif [[ "$1" == "all" ]]; then
  formulae=(
    foundry-cli
    tabex
  )
else
  formulae=("$@")
fi

for formula in "${formulae[@]}"; do
  case "${formula}" in
    foundry-cli)
      if [[ "$1" == "auto" ]]; then
        "${repo_root}/scripts/update-foundry-cli.sh" --optional
      else
        "${repo_root}/scripts/update-foundry-cli.sh"
      fi
      ;;
    tabex)
      if [[ "$1" == "auto" ]]; then
        "${repo_root}/scripts/update-tabex.sh" --optional
      else
        "${repo_root}/scripts/update-tabex.sh"
      fi
      ;;
    *)
      echo "unknown formula: ${formula}" >&2
      exit 1
      ;;
  esac
done
