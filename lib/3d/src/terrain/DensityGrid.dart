import 'dart:typed_data';

import 'package:vector_math/vector_math_64.dart';

class DensityGrid{
  final int cells; //cells per side, 17 = 16 samples
  final int size; //samples per side
  final Float32List values; //all size*size*size in one list

  DensityGrid(this.cells):
        size = cells +1,
        values = Float32List((cells+1)*(cells+1)*(cells+1));

  int  indexOf(int x, int y, int z) => x + y * size + z * size * size;
  double valueAt(int x, int y, int z) => values[indexOf(x,y,z)];



  DensityGrid sampleGrid(int cells, Vector3 origin, double voxelSize,
      double Function(Vector3 p) density) {
    final DensityGrid grid = DensityGrid(cells);
    for (int z = 0; z < grid.size; z++) {
      for (int y = 0; y < grid.size; y++) {
        for (int x = 0; x < grid.size; x++) {
          final Vector3 world =
              origin + Vector3(x.toDouble(), y.toDouble(), z.toDouble()) * voxelSize;
          grid.values[grid.indexOf(x, y, z)] = density(world);
        }
      }
    }
    return grid;
  } }
