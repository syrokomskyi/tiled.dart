part of '../../../tiled.dart';

/// Below is Tiled's documentation about how this structure is represented
/// on XML files:
///
/// `<wangset>`
///
/// Defines a list of corner colors and a list of edge colors, and any number
/// of Wang tiles using these colors.
///
/// name: The name of the Wang set.
/// tile: The tile ID of the tile representing this Wang set.
/// Can contain at most one: `<properties>`
///
/// Can contain up to 255: `<wangcolor>` (since Tiled 1.5)
///
/// Can contain any number: `<wangtile>`
class WangSet {
  String name;
  int tile;
  List<WangColor> colors;
  List<WangColor> cornerColors;
  List<WangColor> edgeColors;
  List<WangTile> wangTiles;
  CustomProperties properties;

  WangSet({
    required this.name,
    required this.tile,
    this.colors = const [],
    this.cornerColors = const [],
    this.edgeColors = const [],
    this.wangTiles = const [],
    this.properties = CustomProperties.empty,
  });

  factory WangSet.parse(Parser parser) {
    final parsedColors = parser.formatSpecificParsing(
      (json) {
        final modernColors = json.getChildrenAs('colors', WangColor.parse);
        final cornerColors = json.getChildrenAs(
          'cornercolors',
          WangColor.parse,
        );
        final edgeColors = json.getChildrenAs('edgecolors', WangColor.parse);
        return _WangSetColors(
          colors: [...modernColors, ...cornerColors, ...edgeColors],
          cornerColors: cornerColors,
          edgeColors: edgeColors,
        );
      },
      (xml) {
        final modernColors = xml.getChildrenAs('wangcolor', WangColor.parse);
        final legacyCornerColors = xml.getChildrenAs(
          'wangcornercolor',
          WangColor.parse,
        );
        final legacyEdgeColors = xml.getChildrenAs(
          'wangedgecolor',
          WangColor.parse,
        );
        final type = xml.getStringOrNull('type');
        final isCorner = type == 'corner';
        final isEdge = type == 'edge';

        return _WangSetColors(
          colors: [
            ...modernColors,
            ...legacyCornerColors,
            ...legacyEdgeColors,
          ],
          cornerColors: [
            if (isCorner) ...modernColors,
            ...legacyCornerColors,
          ],
          edgeColors: [
            if (isEdge) ...modernColors,
            ...legacyEdgeColors,
          ],
        );
      },
    );
    return WangSet(
      name: parser.getString('name'),
      tile: parser.getInt('tile'),
      colors: parsedColors.colors,
      cornerColors: parsedColors.cornerColors,
      edgeColors: parsedColors.edgeColors,
      wangTiles: parser.formatSpecificParsing(
        (json) => json.getChildrenAs('wangtiles', WangTile.parse),
        (xml) => xml.getChildrenAs('wangtile', WangTile.parse),
      ),
      properties: parser.getProperties(),
    );
  }
}

class _WangSetColors {
  final List<WangColor> colors;
  final List<WangColor> cornerColors;
  final List<WangColor> edgeColors;

  const _WangSetColors({
    required this.colors,
    required this.cornerColors,
    required this.edgeColors,
  });
}
