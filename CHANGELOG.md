# Changelog

## [1.0.0](https://github.com/abdullah-ezzat/007-first-light-polaris/releases/tag/v1.0.0)

First public installer for **007 First Light 1.1.1** and the matching RX580 community package.

- Isolate the local translation DLLs and use the game's optional AMD extension fallback.
- Let the engine use the detected logical processor count for its worker pool.
- Allow independent shader and pipeline creation tasks to overlap in parallel mode.
- Provide a serial fallback with separate files and cache.
- Verify source and generated files with SHA-256 before launch.
- Leave the original game directory, drivers, and Windows settings intact.

**Tested milestone** — 38,306 graphics pipelines completed and the settings screen appeared on an RX 590 8 GB. See [test conditions](docs/compatibility.md#test-boundary).
