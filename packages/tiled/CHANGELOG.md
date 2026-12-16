# Changelog

All notable changes to this project are documented here. Entries are grouped by type; repetitive documentation, CI, and dependency-only maintenance is summarized.

## Unreleased

### Changed

- Raised the minimum Dart SDK constraint to `>=3.14.0 <4.0.0` for the current runtime dependency line.
- Updated runtime dependency constraints to the maximum resolvable line: `collection` `^1.19.1`, `meta` `^1.19.0`.
- Updated development dependency constraints: `dartdoc` `^10.0.0`, `flame_lint` `^1.4.4`.

## 1.0.0

### Breaking

- Raised the SDK constraint to Dart 3 for APIs in use.

### Changed

- Advanced the package to the 1.x stabilization baseline as part of the fleet-wide major version reset.

### Fixed

- Fixed TMX/JSON parsing for tilesets, finite layer data, objects, images, text attributes, terrain, Wang data, groups, and generated atlas rectangles.

### Docs

- Materialized the package README so published archives are self-contained.

## 0.11.7

### Added

- `<object />` tags are parsed for their `type` attribute.

## 0.11.5

### Added

- Added gzip compression support.

## 0.10.2

### Added

- Added a method to get any object in a map by unique ID ([#75](https://github.com/flame-engine/tiled.dart/issues/75), [4faf43b4](https://github.com/flame-engine/tiled.dart/commit/4faf43b45002e19c8fdbf2af8dd09969bcf4781c)).
- Added a convenience method for getting images in each layer ([#66](https://github.com/flame-engine/tiled.dart/issues/66), [1d3043f7](https://github.com/flame-engine/tiled.dart/commit/1d3043f75dc59449e98c9f2f637141b8ac127508)).

### Changed

- Omit `TiledImage` values without a source from `TiledMap.tiledImages` ([#68](https://github.com/flame-engine/tiled.dart/issues/68), [41c9439f](https://github.com/flame-engine/tiled.dart/commit/41c9439f9c0f1345b8b803b9b33d3a507e45bf1a)).

### Fixed

- Fixed `ObjectAlignment` enum names ([#74](https://github.com/flame-engine/tiled.dart/issues/74), [628f1f6c](https://github.com/flame-engine/tiled.dart/commit/628f1f6cc89f6dd9b0a9cadcdd619549cf180e35)).

## 0.10.1

### Added

- Added `imageRect` for `Tile` ([#64](https://github.com/flame-engine/tiled.dart/issues/64), [33d99b70](https://github.com/flame-engine/tiled.dart/commit/33d99b70e9c0c9b11483d9a25abfc1375869c87f)).

## 0.10.0

### Breaking

- Turned `List<Property>` into `CustomProperties` ([#55](https://github.com/flame-engine/tiled.dart/issues/55), [51d59ec5](https://github.com/flame-engine/tiled.dart/commit/51d59ec585e2913decabfc48c333cba4a20df9c4)).

### Fixed

- Support parsing empty tile terrain values ([#61](https://github.com/flame-engine/tiled.dart/issues/61), [3c75b03a](https://github.com/flame-engine/tiled.dart/commit/3c75b03a2d122e7ab5fe22bdf102755b18a26130)).

## 0.9.0

### CI/Infra

- Introduced Melos and bumped package versions ([#53](https://github.com/flame-engine/tiled.dart/issues/53), [9222d018](https://github.com/flame-engine/tiled.dart/commit/9222d018258fffbff54c4ab3d2c441019d48d234)).

## 0.8.4

### Added

- Added the Tiled 1.9 unified `class` attribute on tiles, layers, and objects while preserving compatibility with `type` where applicable.
- Added `repeatX` and `repeatY` support on image layers.

### Fixed

- Fixed XML maps being parsed with layers in the wrong order.

## 0.8.3

### CI/Infra

- Downgraded the meta dependency for compatibility.

## 0.8.2

### Added

- Added support for `class`, which replaces `type` in Tiled 1.9.

## 0.8.1

### Added

- Added parsing of string tilemap content in `TiledMap`.

## 0.8.0

### Added

- Added support for multiple external tilesets.
- Added CSV-formatted tilemap support in `parseTmx`.

## 0.7.3

### Fixed

- Fixed tileset parsing for `ObjectGroup`.

## 0.7.2

### Fixed

- Fixed the local GID calculation.

## 0.7.1

### Added

- Exposed the parser.

## 0.7.0

### Added

- Added JSON support and null-safety support.

### Changed

- Improved and refactored the codebase.

## 0.6.0

### Fixed

- Fixed object points incorrectly using integers instead of doubles.

## 0.5.0

### Breaking

- Changed tile indexing so `tiles[x]` returns a row, making access `tiles[y][x]`.

### Fixed

- Fixed inconsistent index crashes for rectangular maps.

## 0.4.0

### Added

- Added typed properties support and properties for `TileMap` and `Layer`.
- Added support for rotated tiles.
- Added lint, formatting, and test automation.

### Changed

- Made small breaking API improvements.

## 0.3.0

### Added

- Stored layer tiles in a two-dimensional list for coordinate access.
- Added pixel and tile coordinates plus `width` and `height` to `TileMap`.

## Historical unversioned upstream notes

### Added

- Group layer children can be found through `map.layerByName`.
- Tiled hex colors can be parsed as `ui.Color`.

### Breaking

- Hexadecimal string fields were renamed to `colorHex` and paired with typed `color` fields.
