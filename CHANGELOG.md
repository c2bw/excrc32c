# Changelog

## 0.2.1 - 2026-12-26

### Added

- Added `Excrc32c.crc32c/2` to continue a checksum from a previous one, for processing data in chunks.
- `Excrc32c.crc32c/1` now accepts any iodata, not only binaries.

### Changed

- Improved CRC32C performance by roughly 2x on inputs of 1 KB and larger.
- Included the changelog in the Hex package and documentation.

## 0.2.0 - 2026-07-05

### Changed

- Improved CRC32C performance by roughly 4x on benchmarked inputs.
- Updated package metadata and documentation links for the 0.2.0 release.

### Added

- Added broader CRC32C test coverage for published check vectors, binary data, NUL bytes, and larger inputs.

## 0.1.0

### Added

- Initial pure Elixir CRC32C implementation.
