#!/usr/bin/env bash
# Behavioral tests for changed-formulae.sh against real local git branches.
set -euo pipefail
repo_root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git init -q -b main "$tmp/repo"
cd "$tmp/repo"
git config user.name test
git config user.email test@example.com
mkdir -p Formula scripts .github/workflows
cp "$repo_root/scripts/changed-formulae.sh" "$repo_root/scripts/validate-formulae.sh" scripts/
touch Formula/foundry-cli.rb Formula/tabex.rb .github/workflows/validate.yml README.md
git add .
git commit -qm base

run_case() {
  local name="$1" expected="$2" change="$3"
  git checkout -q -B "$name" main
  eval "$change"
  git add -A
  git commit -qm "$name"
  local actual
  actual="$(./scripts/changed-formulae.sh main | paste -sd ' ' -)"
  if [[ "$actual" != "$expected" ]]; then
    echo "Failed: $name printed '$actual', expected '$expected'" >&2
    exit 1
  fi
  echo "Passed: $name"
}

# A foundry-cli release bump rewrites the formula and the validator's pinned values.
run_case foundry-cli-bump 'foundry-cli' \
  "echo bump >> Formula/foundry-cli.rb; sed -i 's/^  expected_foundry_version=.*/  expected_foundry_version=\"9.9.9\"/' scripts/validate-formulae.sh"
run_case tabex-bump 'tabex' 'echo bump >> Formula/tabex.rb'
run_case both-formulae 'foundry-cli tabex' 'echo bump >> Formula/foundry-cli.rb; echo bump >> Formula/tabex.rb'
run_case validator-logic '' 'echo "# changed" >> scripts/validate-formulae.sh'
run_case pins-and-logic '' \
  "sed -i 's/^  expected_foundry_version=.*/  expected_foundry_version=\"9.9.9\"/' scripts/validate-formulae.sh; echo '# changed' >> scripts/validate-formulae.sh"
run_case workflow-and-formula '' 'echo bump >> Formula/foundry-cli.rb; echo "# changed" >> .github/workflows/validate.yml'
run_case other-script '' 'echo "# changed" >> scripts/changed-formulae.sh'
run_case docs-only '' 'echo docs >> README.md'
