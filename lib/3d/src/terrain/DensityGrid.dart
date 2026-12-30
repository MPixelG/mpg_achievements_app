import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';

class DensityGrid{
  final int cells; //cells per side, 16 = 17 samples
  final int size; //samples per side
  final Float32List values; //all size*size*size in one list
  final voxelSize = 1.0;




  //creates a DensityGrid of size cells+1*cells+1*cells+1
  DensityGrid(this.cells):
        size = cells +1,
        values = Float32List((cells+1)*(cells+1)*(cells+1));


  //calculates the index of a corner and its respective location in the grid
  int  indexOf(int x, int y, int z) => x + y * size + z * size * size;
  //returns the value as a double at the respective location in the grid
  double valueAt(int x, int y, int z) => values[indexOf(x,y,z)];



 static DensityGrid sampleGrid(int cells, Vector3 origin, double voxelSize,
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
