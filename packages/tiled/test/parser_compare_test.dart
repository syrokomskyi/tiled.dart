import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tiled/tiled.dart';

TiledMap parseTmxFixture(String name) {
  return TileMapParser.parseTmx(
    File('./test/fixtures/$name').readAsStringSync(),
  );
}

TiledMap parseJsonFixture(String name) {
  return TileMapParser.parseJson(
    File('./test/fixtures/$name').readAsStringSync(),
  );
}

void expectPropertiesEquivalent(
  CustomProperties actual,
  CustomProperties expected,
) {
  expect(actual.byName.keys, unorderedEquals(expected.byName.keys));
  for (final name in expected.byName.keys) {
    final actualProperty = actual.byName[name]!;
    final expectedProperty = expected.byName[name]!;
    expect(actualProperty.type, expectedProperty.type, reason: name);
    expect(actualProperty.value, expectedProperty.value, reason: name);
  }
}

void expectImageEquivalent(TiledImage? actual, TiledImage? expected) {
  if (expected == null) {
    expect(actual, isNull);
    return;
  }
  expect(actual, isNotNull);
  expect(actual!.source, expected.source);
  expect(actual.width, expected.width);
  expect(actual.height, expected.height);
  expect(actual.trans, expected.trans);
}

void expectTextEquivalent(Text? actual, Text? expected) {
  if (expected == null) {
    expect(actual, isNull);
    return;
  }
  expect(actual, isNotNull);
  expect(actual!.text, expected.text);
  expect(actual.fontFamily, expected.fontFamily);
  expect(actual.pixelSize, expected.pixelSize);
  expect(actual.color, expected.color);
  expect(actual.bold, expected.bold);
  expect(actual.italic, expected.italic);
  expect(actual.underline, expected.underline);
  expect(actual.strikeout, expected.strikeout);
  expect(actual.kerning, expected.kerning);
  expect(actual.wrap, expected.wrap);
  expect(actual.hAlign, expected.hAlign);
  expect(actual.vAlign, expected.vAlign);
}

void expectPointsEquivalent(List<Point> actual, List<Point> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; ++i) {
    expect(actual[i].x, expected[i].x);
    expect(actual[i].y, expected[i].y);
  }
}

void expectObjectsEquivalent(TiledObject actual, TiledObject expected) {
  expect(actual.id, expected.id);
  expect(actual.name, expected.name);
  expect(actual.type, expected.type);
  expect(actual.gid, expected.gid);
  expect(actual.x, expected.x);
  expect(actual.y, expected.y);
  expect(actual.width, expected.width);
  expect(actual.height, expected.height);
  expect(actual.rotation, expected.rotation);
  expect(actual.visible, expected.visible);
  expect(actual.ellipse, expected.ellipse);
  expect(actual.point, expected.point);
  expect(actual.rectangle, expected.rectangle);
  expectPropertiesEquivalent(actual.properties, expected.properties);
  expectPointsEquivalent(actual.polygon, expected.polygon);
  expectPointsEquivalent(actual.polyline, expected.polyline);
  expectTextEquivalent(actual.text, expected.text);
}

void expectLayersEquivalent(List<Layer> actual, List<Layer> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; ++i) {
    final actualLayer = actual[i];
    final expectedLayer = expected[i];
    expect(actualLayer.type, expectedLayer.type, reason: expectedLayer.name);
    expect(actualLayer.name, expectedLayer.name);
    expect(actualLayer.id, expectedLayer.id);
    expect(actualLayer.x, expectedLayer.x);
    expect(actualLayer.y, expectedLayer.y);
    expect(actualLayer.opacity, expectedLayer.opacity);
    expect(actualLayer.visible, expectedLayer.visible);
    expectPropertiesEquivalent(
      actualLayer.properties,
      expectedLayer.properties,
    );

    if (expectedLayer is TileLayer) {
      expect(actualLayer, isA<TileLayer>());
      actualLayer as TileLayer;
      expect(actualLayer.width, expectedLayer.width);
      expect(actualLayer.height, expectedLayer.height);
      expect(actualLayer.data, expectedLayer.data);
    } else if (expectedLayer is ObjectGroup) {
      expect(actualLayer, isA<ObjectGroup>());
      actualLayer as ObjectGroup;
      expect(actualLayer.drawOrder, expectedLayer.drawOrder);
      expect(actualLayer.colorHex, expectedLayer.colorHex);
      expect(actualLayer.objects, hasLength(expectedLayer.objects.length));
      for (
        var objectIndex = 0;
        objectIndex < expectedLayer.objects.length;
        ++objectIndex
      ) {
        expectObjectsEquivalent(
          actualLayer.objects[objectIndex],
          expectedLayer.objects[objectIndex],
        );
      }
    } else if (expectedLayer is ImageLayer) {
      expect(actualLayer, isA<ImageLayer>());
      actualLayer as ImageLayer;
      expectImageEquivalent(actualLayer.image, expectedLayer.image);
      expect(actualLayer.repeatX, expectedLayer.repeatX);
      expect(actualLayer.repeatY, expectedLayer.repeatY);
    } else if (expectedLayer is Group) {
      expect(actualLayer, isA<Group>());
      expectLayersEquivalent(
        (actualLayer as Group).layers,
        expectedLayer.layers,
      );
    }
  }
}

void expectTilesEquivalent(List<Tile> actual, List<Tile> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; ++i) {
    expect(actual[i].localId, expected[i].localId);
    expect(actual[i].type, expected[i].type);
    expect(actual[i].probability, expected[i].probability);
    expect(actual[i].terrain, expected[i].terrain);
    expectImageEquivalent(actual[i].image, expected[i].image);
    expect(actual[i].imageRect, expected[i].imageRect);
    expectPropertiesEquivalent(actual[i].properties, expected[i].properties);
  }
}

void expectTilesetsEquivalent(List<Tileset> actual, List<Tileset> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; ++i) {
    final actualTileset = actual[i];
    final expectedTileset = expected[i];
    expect(actualTileset.name, expectedTileset.name);
    expect(actualTileset.firstGid, expectedTileset.firstGid);
    expect(actualTileset.tileWidth, expectedTileset.tileWidth);
    expect(actualTileset.tileHeight, expectedTileset.tileHeight);
    expect(actualTileset.tileCount, expectedTileset.tileCount);
    expect(actualTileset.columns, expectedTileset.columns);
    expect(actualTileset.margin, expectedTileset.margin);
    expect(actualTileset.spacing, expectedTileset.spacing);
    expectImageEquivalent(actualTileset.image, expectedTileset.image);
    expectPropertiesEquivalent(
      actualTileset.properties,
      expectedTileset.properties,
    );
    expectTilesEquivalent(actualTileset.tiles, expectedTileset.tiles);
  }
}

void expectMapSemantics(TiledMap actual, TiledMap expected) {
  expect(actual.type, expected.type);
  expect(actual.width, expected.width);
  expect(actual.height, expected.height);
  expect(actual.tileWidth, expected.tileWidth);
  expect(actual.tileHeight, expected.tileHeight);
  expect(actual.infinite, expected.infinite);
  expect(actual.orientation, expected.orientation);
  expect(actual.renderOrder, expected.renderOrder);
  expectTilesetsEquivalent(actual.tilesets, expected.tilesets);
  expectLayersEquivalent(actual.layers, expected.layers);
}

void main() {
  group('Parser compare', () {
    test('csv JSON is semantically equivalent to csv TMX', () {
      expectMapSemantics(
        parseJsonFixture('testcsv.json'),
        parseTmxFixture('test_csv.tmx'),
      );
    });

    for (final fixture in [
      'testzlib.json',
      'testgzip.json',
      'testbase64only.json',
    ]) {
      test('$fixture decodes to the same map as csv TMX', () {
        expectMapSemantics(
          parseJsonFixture(fixture),
          parseTmxFixture('test_csv.tmx'),
        );
      });
    }

    test('complex JSON is semantically equivalent to complex TMX', () {
      expectMapSemantics(
        parseJsonFixture('complexmap.json'),
        parseTmxFixture('complexmap.tmx'),
      );
    });

    test('objectgroup JSON is semantically equivalent to objectgroup TMX', () {
      expectMapSemantics(
        parseJsonFixture('objectgroup.json'),
        parseTmxFixture('objectgroup.tmx'),
      );
    });

    test('terrain definitions survive TMX parsing', () {
      final tileset = parseTmxFixture('map_with_empty_terrains.tmx')
          .tilesets
          .single;

      expect(tileset.terrains.map((terrain) => terrain.name), [
        'test bright',
        'test normal',
        'test dark',
      ]);
      expect(tileset.terrains.map((terrain) => terrain.tile), [2, 50, 98]);
      expect(tileset.tiles[50].terrain, [1, 1, null, null]);
    });

    test('wang tiles and colors survive TMX parsing', () {
      final wangSet = parseTmxFixture('isometric_grass_and_water.tmx')
          .tilesets
          .single
          .wangSets
          .single;

      expect(wangSet.colors, hasLength(2));
      expect(wangSet.wangTiles, hasLength(24));
      expect(wangSet.wangTiles.first.wangId, [0, 1, 0, 1, 0, 1, 0, 1]);
      expect(wangSet.wangTiles.last.wangId, [0, 2, 0, 2, 0, 2, 0, 2]);
    });
  });
}
