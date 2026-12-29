// the loop from "Putting the steps together":
import 'package:mpg_achievements_app/3d/src/terrain/DensityGrid.dart';
import 'package:mpg_achievements_app/3d/src/terrain/MeshData.dart';
import 'package:vector_math/vector_math_64.dart';
import 'marching_cubes_tables.dart';

MeshData marchGrid(DensityGrid grid, Vector3 chunkOrigin, double voxelSize) {
  final MeshData mesh = MeshData();
  for (int z = 0; z < grid.cells; z++) {
    for (int y = 0; y < grid.cells; y++) {
      for (int x = 0; x < grid.cells; x++) {
        final List<double> d = cornerValues(grid, x, y, z); //calculate the cornerValues
        final int cubeIndex = cubeIndexOf(d); //calculate the cube Index
        final int edgeMask = edgeTable[cubeIndex]; //
        if (edgeMask == 0) continue;   // all air or all solid: nothing to build
        final List<Vector3?> edgeVertices = edgeVerticesOf(d, edgeMask); //list alls edge vertices
        final List<List<Vector3>> triangles = trianglesOf(cubeIndex, edgeVertices);
        final Vector3 cellOrigin =
            chunkOrigin + Vector3(x.toDouble(), y.toDouble(), z.toDouble()) * voxelSize;
        addTriangles(mesh, triangles, cellOrigin, voxelSize);
      }
    }
  }



  return mesh;
}


//
List<List<Vector3>> trianglesOf(int cubeIndex, List<Vector3?> edgeVertices) {
  final List<List<Vector3>> triangles = [];
  final List<int> row = triTable[cubeIndex];


    // and add one triangle (a list of 3 Vector3) for every group of three.
    //calvulate the corner values of a cube, from those values, calculate a cube index, the cubeindex then determines specific triangle values, these are stired and returned as a list of Vector3 lists.
  for(int i = 0; i < 5;i++){
    if(row[i*3] == -1) break;
    final List<Vector3> threeTrianglePoints = [];
  for(int a = 0; a < 3; a++){

    final edgeNumber = row[i*3+a];
    final Vector3 edgeVertex = edgeVertices[edgeNumber]!;
    threeTrianglePoints.add(edgeVertex);

  }
    triangles.add(threeTrianglePoints);

  }
  return triangles;
}


//A cell is named after the lowest corner, other corners can be found by cornerOffsets from a tbale file.e.g.
//cell(5,2,7): the cornerValue for corner 2 is (5+1,0+0,7+1) if corner 2 offset is [1,0,1]
//A corner is a point in the world. Corner i of cell (x, y, z) is the sample at (x, y, z) + cornerOffsets[i]
//each cell is named after its lowest corner
List<double> cornerValues(DensityGrid grid, int x, int y, int z) => [
  for (final List<int> o in cornerOffsets)
    grid.valueAt(x + o[0], y + o[1], z + o[2]),
];

//Then add up the values of the solid corners. Each power of two appears only once, so every combination gives a different sum. It's exactly like a binary number where each corner is one digit.
//In code, 1 << i means "move 1 to the left by i places", which is 2 to the power of i (1, 2, 4, 8 …). Then |= switches that bit on:
//edgeTable[cubeIndexOf] later returns all crossed edges and all solid corners (edgeTable[cubeindex] = 0 means all air -> cell cube can be skipped
int cubeIndexOf(List<double> d) {
  int cubeIndex = 0;
  for (int i = 0; i < 8; i++) {
    if (d[i] > 0) {
      cubeIndex |= 1 << i; // corner i is solid: switch on bit i
    }
  }
  return cubeIndex;
}
/*Example

The example also computes cubeIndex for every cell in one layer of the sphere. A . is 0 (all air), # is 255 (all solid), and o is anything else:

corner 0: +0.80  solid -> bit 0 on, adds 1
corner 1: +0.30  solid -> bit 1 on, adds 2
corner 2: -0.20  air
corner 3: +0.60  solid -> bit 3 on, adds 8
corner 4: -0.50  air
...
cubeIndex = 11 = 0b00001011


................
.....oooooo.....
....oo####oo....
...oo######oo...
...o########o...
...o########o...

*/

/*Here are all 8 corners of the cell (12, 8, 8) on the sphere from the example. These are real numbers from running it (center (8, 8, 8), radius 5, density = 5 − distance):

Corner	Sample	Distance to center	Density
0	(12, 8, 8)	4.000	+1.000	solid, 1 unit inside
1	(13, 8, 8)	5.000	0.000	exactly on the surface (counts as air)
2	(13, 8, 9)	5.099	−0.099	air, just outside
3	(12, 8, 9)	4.123	+0.877	solid
4	(12, 9, 8)	4.123	+0.877	solid
5	(13, 9, 8)	5.099	−0.099	air
6	(13, 9, 9)	5.196	−0.196	air
7	(12, 9, 9)	4.243	+0.757	solid*/

/*
Edge 2 runs from corner 2 (−0.099) to corner 3 (+0.877). Corner 2 is much closer to 0, so the vertex should land close to corner 2:

edge 2 (corner 2 -> 3): t = 0.1015 -> x = 12.8985
real sphere surface at y = 8, z = 9: x = 12.8990*/

//crossed means that there is only one point on the surface //both edges solid means whole edge solid?
bool isEdgeCrossed(int edgeMask, int e) => ((edgeMask >> e) & 1) == 1;


//this calculates the position of the corner
Vector3 cornerPosition(int corner) => Vector3(
  cornerOffsets[corner][0].toDouble(),
  cornerOffsets[corner][1].toDouble(),
  cornerOffsets[corner][2].toDouble(),
);
//depending on the corner positions, the vertex point is crossing the edge nearer to the corner which is closer to the surface
Vector3 vertexOnEdge(int e, List<double> d) {
  final int a = edgeCorners[e][0];
  final int b = edgeCorners[e][1];
  final double t = (0 - d[a]) / (d[b] - d[a]); // 0 = at corner a, 1 = at b
  return cornerPosition(a) + (cornerPosition(b) - cornerPosition(a)) * t;
}

// 12 slots, one per edge: the vertex for crossed edges, null for the others, so if crossed the value is calculated and returns a Vector3 position for the point in the vertex, These posiotions are stored in a triTable
List<Vector3?> edgeVerticesOf(List<double> d, int edgeMask) => [
  for (int e = 0; e < 12; e++)
    isEdgeCrossed(edgeMask, e) ? vertexOnEdge(e, d) : null,
];
