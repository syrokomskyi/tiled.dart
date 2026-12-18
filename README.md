# Tiled Dart

> **Portfolio status:** this checkout is the `syrokomskyi` fork of upstream [`flame-engine/tiled.dart`](https://github.com/flame-engine/tiled.dart). It remains an experimental upstream-contribution workspace, not the fleet's controlled Tiled parser. The controlled pure-Dart parser product in this fleet is [`dart_tiledmap`](https://github.com/syrokomskyi/dart_tiledmap); upstream `tiled` is active and Dart-only in current releases, so new investment here must be justified as narrow upstream contribution rather than silent parallel product development.

[![Pub](https://img.shields.io/pub/v/tiled.svg?style=popout)](https://pub.dartlang.org/packages/tiled) ![cicd](https://github.com/flame-engine/tiled.dart/workflows/cicd/badge.svg?branch=main&event=push) [![Discord](https://img.shields.io/discord/509714518008528896.svg)](https://discord.gg/pxrBmy4)

A Dart library for parsing maps produced by the Tiled map editor.

## Install from Dart Pub Repository

To include the package as a dependency in your `pubspec.yaml`, run the following (or add it manually):

```sh
dart pub add tiled
```

## Usage

Import the package like this:

```dart
import 'package:tiled/tiled.dart';
```

### Load TMX files

Load a TMX file into a string by any means, and then pass the string to `TileMapParser.parseTmx`:

```dart
final String tmxBody = /* ... */;
final TiledMap mapTmx = TileMapParser.parseTmx(tmxBody);
```

If your TMX file includes external TSX tileset references, provide a `TsxProvider` for each referenced file:

```dart
import 'dart:io';

import 'package:tiled/tiled.dart';
import 'package:xml/xml.dart';

class FileTsxProvider extends TsxProvider {
  FileTsxProvider(this.filename);

  @override
  final String filename;

  Parser? _cachedSource;

  @override
  Parser getSource(String fileName) {
    final xml = File(fileName).readAsStringSync();
    final node = XmlDocument.parse(xml).rootElement;
    return _cachedSource ??= XmlParser(node);
  }

  @override
  Parser? getCachedSource() => _cachedSource;
}

final String tmxBody = /* ... */;
final TiledMap mapTmx = TileMapParser.parseTmx(
  tmxBody,
  tsxList: [FileTsxProvider('tileset.tsx')],
);
```

The provider `filename` must match the `source` attribute used by the map.

### Load JSON files

Tiled JSON maps can be loaded with `TileMapParser.parseJson`:

```dart
final String jsonBody = /* ... */;
final TiledMap mapJson = TileMapParser.parseJson(jsonBody);
```

### Implementation

For further information and more usage examples, please take a look at the examples in [flame_tiled](https://github.com/flame-engine/flame_tiled).
