# SHPIT Homebrew Tap

Install Tabex on an Apple silicon Mac. The formula downloads a [public release](https://github.com/shpitdev/pkgbuilds/releases) without GitHub credentials.

```bash
brew tap shpitdev/tap
brew install shpitdev/tap/tabex
tabex setup
```

Follow the setup prompts to connect Chrome.

## Maintaining the formula

The scheduled workflow checks for new public releases and opens or updates a pull request. The Tabex release workflow can also trigger this check. Merging the formula change makes it available through Homebrew.

To regenerate the formula and verify its checksum locally, sign in to the GitHub CLI and run these commands from the repository root.

```bash
./scripts/update-tabex.sh
./scripts/validate-formulae.sh
```

See [workflow setup](docs/setup.md) for permissions and manual updates.
