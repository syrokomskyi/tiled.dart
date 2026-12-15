part of '../../../tiled.dart';

/// Below is Tiled's documentation about how this structure is represented
/// on XML files:
///
/// `<wangtile>`
///
/// Defines a Wang tile, by referring to a tile in the tileset and associating
/// it with a certain Wang ID.
///
/// * tileid: The tile ID.
/// * wangid: The Wang ID, given by a comma-separated list of indexes
///   (starting from 1, because 0 means _unset_) referring to the Wang colors
///   in the Wang set in the following order: top, top right, right, bottom
///   right, bottom, bottom left, left, top left (since Tiled 1.5).
///   Before Tiled 1.5, the Wang ID was saved as a 32-bit unsigned integer
///   stored in the format 0xCECECECE (where each C is a corner color and
///   each E is an edge color, in reverse order).
/// * hflip: Whether the tile is flipped horizontally (removed in Tiled 1.5).
/// * vflip: Whether the tile is flipped vertically (removed in Tiled 1.5).
/// * dflip: Whether the tile is flipped on its diagonal (removed in Tiled 1.5).
class WangTile {
  int tileId;
  List<int> wangId;
  bool hFlip;
  bool vFlip;
  bool dFlip;

  WangTile({
    required this.tileId,
    required this.wangId,
    this.hFlip = false,
    this.vFlip = false,
    this.dFlip = false,
  });

  WangTile.parse(Parser parser)
      : this(
          tileId: parser.getInt('tileid'),
          wangId: parseWangIds(
            parser.formatSpecificParsing(
              (json) => json.getIntList('wangid'),
              (xml) => xml
                  .getString('wangid')
                  .split(',')
                  .map(_parseWangIdPart)
                  .toList(),
            ),
          ),
          hFlip: parser.getBool('hflip', defaults: false),
          vFlip: parser.getBool('vflip', defaults: false),
          dFlip: parser.getBool('dflip', defaults: false),
        );

  static List<int> parseWangIds(List<int> value) {
    if (value.length != 1) {
      return List.of(value);
    }

    final legacyId = value.single;
    return List.generate(8, (index) => (legacyId >> (index * 4)) & 0xF);
  }

  static int _parseWangIdPart(String part) {
    final value = part.trim();
    if (value.startsWith('0x') || value.startsWith('0X')) {
      return int.parse(value.substring(2), radix: 16);
    }
    return int.parse(value);
  }
}
