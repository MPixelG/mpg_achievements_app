import 'package:mpg_achievements_app/3d/src/level/tile.dart';
import 'package:vector_math/vector_math_64.dart';

//Translates between the Tiled map and the 3D world. Tiles and objects both use
//tiledToWorld, so what is on top of each other in Tiled also is in the game
//
//Tiled.X -> 3D.X
//Tiled.Y -> 3D.Z (Depth)
//Floor   -> 3D.Y (Height)

// size of one tile in Tiled in pixels
const double tiledPixelSize = 128.0;
// size of one tile in the 3D world
const double gridScale = 2.0;

// Converts a point on the Tiled map (in pixels) into a world position.
// The tile models are centered on their position, that is why half a tile is subtracted
Vector3 tiledToWorld(double pixelX, double pixelY, double height) => Vector3(
  pixelX / tiledPixelSize * gridScale - gridScale / 2,
  height,
  pixelY / tiledPixelSize * gridScale - gridScale / 2,
);

// World position of a tile, which is the center of its cell in Tiled
Vector3 tileToWorld(TileInstance tile, double height) => tiledToWorld(
  (tile.x + 0.5) * tiledPixelSize,
  (tile.y + 0.5) * tiledPixelSize,
  height,
);

// Transform of a tile model including the rotation and flips set in Tiled.
// Tiled applies the diagonal flip (swaps both axes) first, then the other two
Matrix4 tileTransform(TileInstance tile, double height) {
  final double signX = tile.flippedHorizontally ? -1 : 1;
  final double signZ = tile.flippedVertically ? -1 : 1;
  final Vector4 xAxis = Vector4(signX, 0, 0, 0);
  final Vector4 zAxis = Vector4(0, 0, signZ, 0);
  final Vector3 position = tileToWorld(tile, height);

  return Matrix4.columns(
    tile.flippedDiagonally ? zAxis : xAxis,
    Vector4(0, 1, 0, 0),
    tile.flippedDiagonally ? xAxis : zAxis,
    Vector4(position.x, position.y, position.z, 1),
  );
}
