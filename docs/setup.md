# Tabex formula updates

In the tap repository’s GitHub Actions settings, allow workflows to create pull requests. The version update workflow uses the built-in `GITHUB_TOKEN` to push the update branch and open a pull request. Validation reads the public release metadata and checks the downloaded archive against its SHA-256 digest.

The Tabex release workflow uses `SHPIT_WORKFLOW_DISPATCH_TOKEN` in the source repository to trigger workflows in `shpitdev/pkgbuilds` and `shpitdev/homebrew-tap`. Keep that credential in the producer’s CI environment. The tap needs no private release credentials.

If the tap missed a release, confirm that the macOS arm64 archive is available in [the public mirror](https://github.com/shpitdev/pkgbuilds/releases), then run the update manually.

```bash
gh workflow run version-bumps.yml --repo shpitdev/homebrew-tap --ref main
```

Review the version, archive URL and checksum in the pull request. Once validation passes, merge it to publish the formula.
