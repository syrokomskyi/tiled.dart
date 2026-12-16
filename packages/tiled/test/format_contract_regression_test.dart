import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tiled/tiled.dart';
import 'package:xml/xml.dart';

void main() {
  group('JSON tilesets and objects', () {
    test('parses tilesets and image metadata from a real JSON fixture', () {
      final json = File('./test/fixtures/testcsv.json').readAsStringSync();
      final map = TileMapParser.parseJson(json);

      expect(map.tilesets, hasLength(1));
      final tileset = map.tilesets.single;
      expect(tileset.name, 'basketball');
      expect(tileset.image?.source, 'icons.png');
      expect(tileset.image?.width, 32);
      expect(tileset.image?.height, 32);
      expect(tileset.tiles, hasLength(2));
      expect(
        tileset.tiles.first.properties.getValue<String>('tile_0_property_name'),
        'tile_0_property_value',
      );

      final layer = map.layerByName('Tile Layer 1') as TileLayer;
      expect(layer.data, hasLength(100));
      expect(layer.data?[0], 1);
      expect(layer.data?[11], 1);
      expect(layer.data?[99], 1);
    });

    test('parses optional object shapes from a real JSON fixture', () {
      final json = File('./test/fixtures/objectgroup.json').readAsStringSync();
      final map = TileMapParser.parseJson(json);
      final objects =
          (map.layerByName('Test Object Layer 1') as ObjectGroup).objects;

      expect(objects, hasLength(5));
      expect(objects[0].isEllipse, isTrue);
      expect(objects[1].isRectangle, isTrue);
      expect(objects[2].isPolygon, isTrue);
      expect(objects[3].isPolyline, isTrue);
      expect(objects[4].text?.text, 'Hello World');
      expect(objects[4].text?.wrap, isTrue);
    });

    test('parses unified modern JSON wang colors and wangids', () {
      final map = TileMapParser.parseJson('''
{
  "height": 1,
  "width": 1,
  "tileheight": 16,
  "tilewidth": 16,
  "layers": [],
  "tilesets": [
    {
      "firstgid": 1,
      "columns": 1,
      "tilecount": 1,
      "tileheight": 16,
      "tilewidth": 16,
      "name": "modern",
      "wangsets": [
        {
          "name": "modern wang",
          "type": "mixed",
          "tile": 0,
          "colors": [
            {"name": "Rails", "color": "#d31313", "probability": 1, "tile": 0}
          ],
          "wangtiles": [
            {"tileid": 0, "wangid": [2, 0, 1, 0, 1, 0, 2, 0]}
          ]
        }
      ]
    }
  ]
}
''');

      final wangSet = map.tilesets.single.wangSets.single;
      expect((wangSet as dynamic).colors, hasLength(1));
      expect(wangSet.wangTiles.single.wangId, [2, 0, 1, 0, 1, 0, 2, 0]);
    });

    test('parses singleton grid, tileoffset, collision, and text objects', () {
      final map = TileMapParser.parseJson('''
{
  "height": 1,
  "width": 1,
  "tileheight": 16,
  "tilewidth": 16,
  "layers": [
    {
      "type": "objectgroup",
      "name": "text objects",
      "objects": [
        {
          "id": 2,
          "x": 0,
          "y": 0,
          "width": 100,
          "height": 20,
          "text": {
            "fontfamily": "serif",
            "pixelsize": 24,
            "halign": "center",
            "valign": "bottom",
            "wrap": true,
            "text": "JSON text"
          }
        }
      ]
    }
  ],
  "tilesets": [
    {
      "firstgid": 1,
      "columns": 0,
      "tilecount": 1,
      "tileheight": 16,
      "tilewidth": 16,
      "name": "singletons",
      "grid": {"orientation": "isometric", "width": 32, "height": 16},
      "tileoffset": {"x": 4, "y": 2},
      "tiles": [
        {
          "id": 0,
          "objectgroup": {
            "type": "objectgroup",
            "name": "collision",
            "objects": [
              {"id": 1, "x": 1, "y": 2, "width": 3, "height": 4, "ellipse": true}
            ]
          }
        }
      ]
    }
  ]
}
''');

      final tileset = map.tilesets.single;
      expect(tileset.grid?.orientation, GridOrientation.isometric);
      expect(tileset.tileOffset?.x, 4);
      expect(tileset.tileOffset?.y, 2);

      final collision = tileset.tiles.single.objectGroup! as ObjectGroup;
      expect(collision.objects.single.isEllipse, isTrue);
      expect(collision.objects.single.width, 3);

      final textObject =
          (map.layerByName('text objects') as ObjectGroup).objects.single;
      expect(textObject.text?.fontFamily, 'serif');
      expect(textObject.text?.pixelSize, 24);
      expect(textObject.text?.hAlign, HAlign.center);
      expect(textObject.text?.vAlign, VAlign.bottom);
      expect(textObject.text?.text, 'JSON text');
    });
  });

  group('TMX text, terrain, and wang data', () {
    test('preserves lowercase text attributes', () {
      final map = TileMapParser.parseTmx('''
<map version="1.2" orientation="orthogonal" width="1" height="1" tilewidth="32" tileheight="32">
  <objectgroup id="1" name="objects">
    <object id="1" x="0" y="0" width="100" height="20">
      <text fontfamily="serif" pixelsize="24" color="#ff0000" bold="1" italic="1" underline="1" strikeout="1" kerning="0" wrap="1" halign="center" valign="bottom">Hello</text>
    </object>
  </objectgroup>
</map>
''');
      final object = (map.layerByName('objects') as ObjectGroup).objects.single;
      final text = object.text!;

      expect(text.fontFamily, 'serif');
      expect(text.pixelSize, 24);
      expect(text.color, '#ff0000');
      expect(text.bold, isTrue);
      expect(text.italic, isTrue);
      expect(text.underline, isTrue);
      expect(text.strikeout, isTrue);
      expect(text.kerning, isFalse);
      expect(text.wrap, isTrue);
      expect(text.hAlign, HAlign.center);
      expect(text.vAlign, VAlign.bottom);
      expect(text.text, 'Hello');
    });

    test('parses terraintypes from the existing fixture', () {
      final xml = File('./test/fixtures/map_with_empty_terrains.tmx')
          .readAsStringSync();
      final tileset = TileMapParser.parseTmx(xml).tilesets.single;

      expect(tileset.terrains, hasLength(3));
      expect(tileset.terrains[0].name, 'test bright');
      expect(tileset.terrains[0].tile, 2);
      expect(tileset.terrains[1].name, 'test normal');
      expect(tileset.terrains[1].tile, 50);
      expect(tileset.terrains[2].name, 'test dark');
      expect(tileset.terrains[2].tile, 98);
    });

    test('parses direct wangtile children and preserves wangid indexes', () {
      final xml = File('./test/fixtures/isometric_grass_and_water.tmx')
          .readAsStringSync();
      final wangSet = TileMapParser.parseTmx(xml)
          .tilesets
          .single
          .wangSets
          .single;

      expect(wangSet.wangTiles, hasLength(24));
      expect(wangSet.wangTiles.first.tileId, 0);
      expect(wangSet.wangTiles.first.wangId, [0, 1, 0, 1, 0, 1, 0, 1]);
      expect(wangSet.wangTiles.last.tileId, 23);
      expect(wangSet.wangTiles.last.wangId, [0, 2, 0, 2, 0, 2, 0, 2]);
    });

    test('decodes legacy hexadecimal wangids in wang index order', () {
      final wangTile = WangTile.parse(
        XmlParser(
          XmlDocument.parse(
            '<wangtile tileid="0" wangid="0x12345678"/>',
          ).rootElement,
        ),
      );

      expect(wangTile.wangId, [8, 7, 6, 5, 4, 3, 2, 1]);
    });
  });

  group('group semantics', () {
    test('Group reports the group layer type', () {
      final group = Group(name: 'group', layers: const []);

      expect(group.type, LayerType.group);
    });

    test('objectById finds objects in nested groups', () {
      final nested = TiledObject(id: 7, name: 'nested object');
      final map = TiledMap(
        width: 1,
        height: 1,
        tileWidth: 16,
        tileHeight: 16,
        layers: [
          Group(
            name: 'outer',
            layers: [
              ObjectGroup(name: 'objects', objects: [nested]),
            ],
          ),
        ],
      );

      expect(map.objectById(7), same(nested));
    });
  });

  group('tile image rectangles', () {
    test('property-bearing atlas tiles keep their generated rectangle', () {
      final xml = File('./test/fixtures/tileid_over_tilecount.tsx')
          .readAsStringSync();
      final tileset = Tileset.parse(
        XmlParser(XmlDocument.parse(xml).rootElement),
      );
      final first = tileset.tiles.firstWhere((tile) => tile.localId == 0);

      expect(first.type, 'first_tile');
      expect(first.imageRect, const Rect.fromLTWH(0, 0, 16, 16));
    });

    test('generated atlas rectangles include margin and spacing', () {
      final tileset = Tileset(
        name: 'spaced',
        firstGid: 1,
        columns: 17,
        tileCount: 34,
        tileWidth: 16,
        tileHeight: 16,
        margin: 2,
        spacing: 1,
      );

      expect(
        tileset.tiles[1].imageRect,
        const Rect.fromLTWH(19, 2, 16, 16),
      );
      expect(
        tileset.tiles[18].imageRect,
        const Rect.fromLTWH(19, 19, 16, 16),
      );
    });
  });

  group('valid TMX forms', () {
    test('accepts an image layer without an image child', () {
      final map = TileMapParser.parseTmx('''
<map version="1.2" orientation="orthogonal" width="1" height="1" tilewidth="32" tileheight="32">
  <imagelayer id="1" name="empty image"/>
</map>
''');
      final layer = map.layerByName('empty image') as ImageLayer;

      expect(layer.image.source, isNull);
    });

    test('decodes unencoded tile-child layer data', () {
      final map = TileMapParser.parseTmx('''
<map version="1.2" orientation="orthogonal" width="2" height="2" tilewidth="32" tileheight="32">
  <layer id="1" name="ground" width="2" height="2">
    <data>
      <tile gid="1"/>
      <tile gid="0"/>
      <tile gid="2"/>
      <tile gid="3"/>
    </data>
  </layer>
</map>
''');
      final layer = map.layerByName('ground') as TileLayer;

      expect(layer.data, [1, 0, 2, 3]);
      expect(layer.tileData![0].map((gid) => gid.tile), [1, 0]);
      expect(layer.tileData![1].map((gid) => gid.tile), [2, 3]);
    });

    test('decodes unencoded tile-child chunk data', () {
      final map = TileMapParser.parseTmx('''
<map version="1.2" orientation="orthogonal" width="0" height="0" tilewidth="32" tileheight="32" infinite="1">
  <layer id="1" name="infinite" width="0" height="0">
    <data>
      <chunk x="0" y="0" width="2" height="2">
        <tile gid="1"/>
        <tile gid="0"/>
        <tile gid="2"/>
        <tile gid="3"/>
      </chunk>
    </data>
  </layer>
</map>
''');
      final layer = map.layerByName('infinite') as TileLayer;

      expect(layer.chunks, hasLength(1));
      expect(layer.chunks!.single.data, [1, 0, 2, 3]);
    });

    test('defaults grid orientation to orthogonal', () {
      final tileset = Tileset.parse(
        XmlParser(
          XmlDocument.parse('''
<tileset name="grid" tilewidth="16" tileheight="16" tilecount="1" columns="1">
  <grid width="16" height="16"/>
</tileset>
''').rootElement,
        ),
      );

      expect(tileset.grid?.orientation, GridOrientation.orthogonal);
    });
  });

  group('deliberate API contracts', () {
    test('object group default color hex is valid', () {
      final group = ObjectGroup(name: 'objects', objects: const []);

      expect(ObjectGroup.defaultColorHex, '#a0a0a4');
      expect(group.colorHex, '#a0a0a4');
      expect(group.color, ObjectGroup.defaultColor);
    });

    test('non-TMX XML throws a typed parsing exception', () {
      expect(
        () => TileMapParser.parseTmx('<xml></xml>'),
        throwsA(isA<ParsingException>()),
      );
    });
  });
}
