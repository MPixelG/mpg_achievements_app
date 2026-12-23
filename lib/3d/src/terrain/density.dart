
import 'package:mpg_achievements_app/3d/src/terrain/DensityGrid.dart';
import 'package:mpg_achievements_app/3d/src/terrain/marching_cubes_tables.dart';
import 'package:thermion_dart/thermion_dart.dart';
import 'package:vector_math/vector_math_64.dart';

//density does not tell anything about physical density, but it properties (air, solid, surface)
//calculates the distance to the center of the sphere 0=surface, -1 or negative is outside, +1 or positive is inside
double sphereDensity(Vector3 v){
  final Vector3 center = Vector3(10,10,10);
  const double radius = 5;
  return radius - v.distanceTo(center);
}

//A cell is named after the lowest corner, other corners can be found by cornerOffsets from a tbale file.e.g.
//cell(5,2,7): the cornerValue for corner 2 is (5+1,0+0,7+1) if corner 2 offset is [1,0,1]
List<double> cornerValues(DensityGrid grid, int x, int y, int z) => [
  for (final List<int> o in cornerOffsets)
    grid.valueAt(x + o[0], y + o[1], z + o[2]),
];

int cubeIndexOf(List<double> d) {
  int cubeIndex = 0;
  for (int i = 0; i < 8; i++) {
    if (d[i] > 0) {
      cubeIndex |= 1 << i; // corner i is solid: switch on bit i
    }
  }
  return cubeIndex;
}