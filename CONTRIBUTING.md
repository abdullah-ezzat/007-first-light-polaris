# Contributing

Reports from other Polaris cards are especially useful. Use the [compatibility form](https://github.com/abdullah-ezzat/007-first-light-polaris/issues/new/choose) and mention whether you reached the menu or completed actual gameplay. Include the game build, driver version, hardware, cache state and launch mode. Remove personal paths before posting.

For code changes, test in a separate game folder. Keep the version checks and ensure unknown inputs stop installation. Please submit only your own source code and documentation. Never commit game files, upstream binaries, generated launch folders, credentials, caches or crash dumps.

## Checklist for changes

- Test the upstream ZIP and preinstalled input paths on Windows PowerShell 5.1.
- Compare all four output hashes with the [reference build](docs/compatibility.md#file-verification).
- Confirm the original Retail files are unchanged and repeated installs preserve the new cache.
- Verify a damaged file is rejected before launching. Check both launch modes.
- State which tests were run and whether a shader cache was already present.
