//todo debug hitbox capabilities
// concrete instance of a tile in the world with coordinates
class TileInstance {
  final int x; // Absolute X coordinate  can also be negative
  final int y; // Absolute Y coordinate
  final int gid; // tile id without the flip flags

  // rotating a tile in Tiled is stored as a combination of these flips
  final bool flippedHorizontally;
  final bool flippedVertically;
  final bool flippedDiagonally;

  /*be aware

Tiled.X -> 3D.X

Tiled.Y -> 3D.Z

Layer Index -> 3D.Y*/

  TileInstance(
      this.x,
      this.y,
      this.gid, {
      this.flippedHorizontally = false,
      this.flippedVertically = false,
      this.flippedDiagonally = false,
  });

  // Tiled stores the flips in the highest bits of the gid, they have to be
  // removed before the gid can be looked up in the tilesets
  TileInstance.fromRawGid(int x, int y, int rawGid)
      : this(
          x,
          y,
          rawGid & 0x0FFFFFFF,
          flippedHorizontally: rawGid & 0x80000000 != 0,
          flippedVertically: rawGid & 0x40000000 != 0,
          flippedDiagonally: rawGid & 0x20000000 != 0,
        );
}

class LevelTile {
  final int id;
  final String? modelPath;
  final Map<String, dynamic> properties;

  LevelTile({
    required this.id,
    this.modelPath,
    required this.properties});
}
