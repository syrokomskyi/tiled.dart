# Changelog

All notable changes to this project are documented here. Entries are grouped by type; repetitive documentation, CI, and dependency-only maintenance is summarized.

## Unreleased

### Changed

- Raised the minimum Dart SDK constraint to `>=3.14.0 <4.0.0` for the current runtime dependency line.
- Updated runtime dependency constraints to the maximum resolvable line: `collection` `^1.19.1`, `meta` `^1.19.0`.
- Updated development dependency constraints: `dartdoc` `^10.0.0`, `flame_lint` `^1.4.4`.

## 1.0.0

### Changed

- Advanced the workspace artifact to the 1.x stabilization baseline as part of the fleet-wide major version reset.
- Added an explicit workspace version; the workspace previously had no `version` field.
- The publishable `tiled` package also advanced to 1.0.0. See [packages/tiled/CHANGELOG.md](packages/tiled/CHANGELOG.md) for package-specific details.

## 2023-12-10 workspace release

### Changed

- Released `tiled` 0.10.2 through the workspace release process.

## 2022-11-26 workspace release

### Changed

- Released `tiled` 0.10.1 through the workspace release process.

## 2022-10-31 workspace release

### Breaking

- Released `tiled` 0.10.0 with breaking custom-property and empty-terrain parsing changes.

## 2022-09-29 workspace release

### CI/Infra

- Introduced Melos and released `tiled` 0.9.0.
